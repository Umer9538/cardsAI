import type { Env } from "./env.js";
import { accessToken, projectId } from "./google.js";

/**
 * Firestore over its REST API.
 *
 * This is the largest single piece of the port, because the Admin SDK was
 * doing more than it looked like: value encoding, field transforms, and
 * read-write transactions. All three are load-bearing here —
 * `reserveQuota` is only safe because it is genuinely transactional, and the
 * OTP and reward counters have the same property.
 *
 * Authority comes from the service-account token, which bypasses security
 * rules exactly as the Admin SDK did. That is what keeps
 * `users/{uid}/private/**` reachable here and nowhere else.
 *
 * Only the operations this project actually uses are implemented. Most reads
 * are a document get by path; [Firestore.query] (`runQuery`) exists for the
 * push job, which has to find the devices due a message.
 */

const BASE = "https://firestore.googleapis.com/v1";

// ---------------------------------------------------------------------------
// Value encoding
// ---------------------------------------------------------------------------

type FirestoreValue = Record<string, unknown>;

/** A field transform, applied server-side rather than read-modify-written. */
export class Transform {
  constructor(
    readonly kind: "increment" | "serverTimestamp",
    readonly amount = 0,
  ) {}
}

export const increment = (by: number): Transform => new Transform("increment", by);
export const serverTimestamp = (): Transform => new Transform("serverTimestamp");

function encode(value: unknown): FirestoreValue {
  if (value === null || value === undefined) return { nullValue: null };
  if (value instanceof Date) return { timestampValue: value.toISOString() };
  switch (typeof value) {
    case "boolean":
      return { booleanValue: value };
    case "string":
      return { stringValue: value };
    case "number":
      // Firestore distinguishes the two, and `integerValue` travels as a
      // string because JSON numbers cannot hold int64.
      return Number.isInteger(value)
        ? { integerValue: String(value) }
        : { doubleValue: value };
  }
  if (Array.isArray(value)) {
    return { arrayValue: { values: value.map(encode) } };
  }
  return { mapValue: { fields: encodeFields(value as Record<string, unknown>) } };
}

function encodeFields(data: Record<string, unknown>): Record<string, FirestoreValue> {
  const fields: Record<string, FirestoreValue> = {};
  for (const [key, value] of Object.entries(data)) {
    if (value instanceof Transform) continue;
    fields[key] = encode(value);
  }
  return fields;
}

function decode(value: FirestoreValue): unknown {
  if ("nullValue" in value) return null;
  if ("booleanValue" in value) return value.booleanValue as boolean;
  if ("stringValue" in value) return value.stringValue as string;
  if ("integerValue" in value) return Number(value.integerValue);
  if ("doubleValue" in value) return value.doubleValue as number;
  // Timestamps come back as RFC3339 and are handed on as Date, so callers can
  // compare them without re-parsing at every use site.
  if ("timestampValue" in value) return new Date(value.timestampValue as string);
  if ("arrayValue" in value) {
    const values = (value.arrayValue as { values?: FirestoreValue[] }).values ?? [];
    return values.map(decode);
  }
  if ("mapValue" in value) {
    return decodeFields((value.mapValue as { fields?: Record<string, FirestoreValue> }).fields);
  }
  return null;
}

function decodeFields(
  fields: Record<string, FirestoreValue> | undefined,
): Record<string, unknown> {
  const data: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(fields ?? {})) data[key] = decode(value);
  return data;
}

function transformsOf(data: Record<string, unknown>, ): unknown[] {
  const transforms: unknown[] = [];
  for (const [fieldPath, value] of Object.entries(data)) {
    if (!(value instanceof Transform)) continue;
    transforms.push(
      value.kind === "increment"
        ? { fieldPath, increment: { integerValue: String(value.amount) } }
        : { fieldPath, setToServerValue: "REQUEST_TIME" },
    );
  }
  return transforms;
}

/**
 * A 20-character Firestore-style document id.
 *
 * The REST API can generate one, but only as a side effect of `createDocument`,
 * which is a second round trip and a different write shape. Minting it here
 * keeps every write a plain set, and the id is available before the call — the
 * scan handler returns it to the client.
 */
export function documentId(): string {
  const alphabet =
    "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
  const bytes = crypto.getRandomValues(new Uint8Array(20));
  return Array.from(bytes, (b) => alphabet[b % alphabet.length]).join("");
}

// ---------------------------------------------------------------------------
// Client
// ---------------------------------------------------------------------------

export interface Write {
  path: string;
  data: Record<string, unknown>;
  /** Merge (the default) leaves untouched fields alone, as `set(merge:true)`. */
  merge?: boolean;
}

/** The comparison operators [Firestore.query] uses. */
export type QueryOp =
  | "EQUAL"
  | "IN"
  | "GREATER_THAN"
  | "GREATER_THAN_OR_EQUAL"
  | "LESS_THAN"
  | "LESS_THAN_OR_EQUAL";

export class Firestore {
  constructor(private readonly env: Env) {}

  private get root(): string {
    return `projects/${projectId(this.env)}/databases/(default)/documents`;
  }

  private async call(
    path: string,
    init: { method: string; body?: unknown },
  ): Promise<Record<string, unknown>> {
    const response = await fetch(`${BASE}/${path}`, {
      method: init.method,
      headers: {
        authorization: `Bearer ${await accessToken(this.env)}`,
        "content-type": "application/json",
      },
      body: init.body === undefined ? undefined : JSON.stringify(init.body),
    });

    if (response.status === 404) return { __missing: true };
    if (!response.ok) {
      const detail = await response.text();
      throw new Error(`Firestore ${init.method} ${path} -> ${response.status}: ${detail}`);
    }
    return (await response.json()) as Record<string, unknown>;
  }

  /** The document at [path], or null when it does not exist. */
  async get(path: string): Promise<Record<string, unknown> | null> {
    const doc = await this.call(`${this.root}/${path}`, { method: "GET" });
    if (doc.__missing) return null;
    return decodeFields(doc.fields as Record<string, FirestoreValue> | undefined);
  }

  /**
   * Several documents in **one** round trip.
   *
   * `:batchGet` rather than N `get()` calls, because the one caller that needs
   * this — the sharded spend counter — sits on the critical path of every model
   * call, and ten sequential reads there would be ten times the latency for a
   * number that is read and immediately discarded.
   *
   * Missing documents are returned as nulls at their own index, so the result
   * lines up with [paths] and a shard that has never been written is a zero
   * rather than a hole.
   */
  async batchGet(
    paths: string[],
  ): Promise<Array<Record<string, unknown> | null>> {
    if (paths.length === 0) return [];

    const body = (await this.call(`${this.root}:batchGet`, {
      method: "POST",
      body: { documents: paths.map((p) => `${this.root}/${p}`) },
    })) as unknown as Array<{
      found?: { name: string; fields?: Record<string, FirestoreValue> };
      missing?: string;
    }>;

    // An unexpected shape throws rather than reading as an empty result. The
    // one caller is a spend fuse that fails closed on an exception, and
    // returning "nothing found" for a malformed response would instead read as
    // zero spent — opening the fuse at exactly the moment something is wrong.
    if (!Array.isArray(body)) {
      throw new Error("Firestore batchGet returned a non-array response");
    }

    // The response is in arbitrary order, so it is indexed by name rather than
    // by position. Reading it positionally would silently attribute one shard's
    // total to another — which for a spend fuse means a wrong number that still
    // looks plausible.
    const byName = new Map<string, Record<string, unknown>>();
    for (const entry of body) {
      if (entry.found) {
        byName.set(entry.found.name, decodeFields(entry.found.fields) ?? {});
      }
    }

    return paths.map((p) => byName.get(`${this.root}/${p}`) ?? null);
  }

  /**
   * Documents in [collectionId] matching every filter in [where].
   *
   * Under [parent] (a document path, or the database root when empty), and
   * across every collection of that name at any depth when [allDescendants]
   * is set — a collection-group query, which is how the push job finds the
   * devices due a message without reading every user. `IN` takes an array
   * of up to 30 values. Equality and `IN` filters on different fields are
   * served by Firestore's single-field indexes; a range filter beside them
   * needs a composite index in `firestore.indexes.json`.
   */
  async query(
    collectionId: string,
    where: Array<{ field: string; op: QueryOp; value: unknown }>,
    options: { parent?: string; allDescendants?: boolean; limit?: number } = {},
  ): Promise<Array<{ path: string; data: Record<string, unknown> }>> {
    const parent = options.parent ? `${this.root}/${options.parent}` : this.root;
    const filters = where.map((f) => ({
      fieldFilter: { field: { fieldPath: f.field }, op: f.op, value: encode(f.value) },
    }));
    const structuredQuery: Record<string, unknown> = {
      from: [{ collectionId, allDescendants: options.allDescendants ?? false }],
    };
    if (filters.length === 1) structuredQuery.where = filters[0];
    if (filters.length > 1) {
      structuredQuery.where = { compositeFilter: { op: "AND", filters } };
    }
    if (options.limit) structuredQuery.limit = options.limit;

    const body = (await this.call(`${parent}:runQuery`, {
      method: "POST",
      body: { structuredQuery },
    })) as unknown;
    // An empty result is one element with no `document`, not an empty array.
    if (!Array.isArray(body)) {
      throw new Error("Firestore runQuery returned a non-array response");
    }
    const prefix = `${this.root}/`;
    const out: Array<{ path: string; data: Record<string, unknown> }> = [];
    for (const row of body as Array<{
      document?: { name: string; fields?: Record<string, FirestoreValue> };
    }>) {
      if (!row.document) continue;
      out.push({
        path: row.document.name.startsWith(prefix)
          ? row.document.name.slice(prefix.length)
          : row.document.name,
        data: decodeFields(row.document.fields),
      });
    }
    return out;
  }

  /** Writes one document. Field transforms in [data] are applied server-side. */
  async set(path: string, data: Record<string, unknown>, merge = true): Promise<void> {
    await this.commit([{ path, data, merge }]);
  }

  async delete(path: string): Promise<void> {
    await this.call(`${this.root}/${path}`, { method: "DELETE" });
  }

  /**
   * The subcollections under [path], or under the database root when omitted.
   *
   * Firestore documents do not know their own subcollections, so a recursive
   * delete has to ask. Enumerating rather than hardcoding is the point: an
   * account deletion that misses a collection added later leaves the person's
   * data behind, and nothing would report it.
   */
  async collectionIds(path = ""): Promise<string[]> {
    const parent = path ? `${this.root}/${path}` : this.root;
    const ids: string[] = [];
    let pageToken: string | undefined;

    do {
      const body = (await this.call(`${parent}:listCollectionIds`, {
        method: "POST",
        body: { pageSize: 100, pageToken },
      })) as { collectionIds?: string[]; nextPageToken?: string };
      ids.push(...(body.collectionIds ?? []));
      pageToken = body.nextPageToken;
    } while (pageToken);

    return ids;
  }

  /**
   * Document ids in a collection.
   *
   * Only `__name__` is fetched: the caller is deleting these, so the field
   * values are wasted bytes on a diary that could run to thousands of meals.
   */
  async documentIds(collectionPath: string, pageSize = 300): Promise<string[]> {
    const ids: string[] = [];
    let pageToken: string | undefined;

    do {
      const query = new URLSearchParams({ pageSize: String(pageSize) });
      query.append("mask.fieldPaths", "__name__");
      if (pageToken) query.set("pageToken", pageToken);

      const body = (await this.call(
        `${this.root}/${collectionPath}?${query}`,
        { method: "GET" },
      )) as {
        documents?: Array<{ name?: string }>;
        nextPageToken?: string;
        __missing?: boolean;
      };
      if (body.__missing) break;

      for (const doc of body.documents ?? []) {
        const id = doc.name?.split("/").pop();
        if (id) ids.push(id);
      }
      pageToken = body.nextPageToken;
    } while (pageToken);

    return ids;
  }

  /**
   * Deletes many documents.
   *
   * Chunked at 400, under Firestore's 500-writes-per-commit limit with room to
   * spare, so a long diary does not fail the whole delete on its last page.
   */
  async deleteAll(paths: string[]): Promise<void> {
    for (let i = 0; i < paths.length; i += 400) {
      const chunk = paths.slice(i, i + 400);
      await this.call(`${this.root}:commit`, {
        method: "POST",
        body: {
          writes: chunk.map((path) => ({ delete: `${this.root}/${path}` })),
        },
      });
    }
  }

  /** Applies [writes] atomically. */
  async commit(writes: Write[], transaction?: string): Promise<void> {
    await this.call(`${this.root}:commit`, {
      method: "POST",
      body: { writes: writes.map((w) => this.encodeWrite(w)), transaction },
    });
  }

  private encodeWrite(write: Write): Record<string, unknown> {
    const plain = Object.entries(write.data).filter(
      ([, value]) => !(value instanceof Transform),
    );
    const transforms = transformsOf(write.data);

    const encoded: Record<string, unknown> = {
      update: {
        name: `${this.root}/${write.path}`,
        fields: encodeFields(write.data),
      },
    };
    // Without an updateMask the write replaces the document. With one listing
    // only the fields present, it merges — which is what every caller wants,
    // and what keeps a quota refund from erasing the bonus beside it.
    if (write.merge !== false) {
      encoded.updateMask = { fieldPaths: plain.map(([key]) => key) };
    }
    if (transforms.length > 0) encoded.updateTransforms = transforms;
    return encoded;
  }

  /**
   * A read-write transaction.
   *
   * [run] may read documents and stage writes; the writes are committed
   * against the transaction, so Firestore aborts if anything read has changed
   * underneath. Retried on abort, because that is contention rather than
   * failure — which is exactly the case the quota reserve is guarding.
   */
  async transaction<T>(
    run: (tx: TransactionContext) => Promise<T>,
    attempts = 5,
  ): Promise<T> {
    let lastError: unknown;

    for (let attempt = 0; attempt < attempts; attempt++) {
      const begun = await this.call(`${this.root}:beginTransaction`, {
        method: "POST",
        body: { options: { readWrite: {} } },
      });
      const id = begun.transaction as string;
      const writes: Write[] = [];

      try {
        const result = await run({
          get: (path) => this.getInTransaction(path, id),
          set: (path, data, merge = true) => {
            writes.push({ path, data, merge });
          },
        });
        await this.commit(writes, id);
        return result;
      } catch (error) {
        // Roll back so the lock is not held for the transaction's full lifetime
        // while the client waits on a retry.
        await this.call(`${this.root}:rollback`, {
          method: "POST",
          body: { transaction: id },
        }).catch(() => undefined);

        // Anything the handler threw deliberately — a quota rejection — must
        // propagate, not be retried into four more attempts.
        if (!isAborted(error)) throw error;
        lastError = error;
      }
    }
    throw lastError;
  }

  private async getInTransaction(
    path: string,
    transaction: string,
  ): Promise<Record<string, unknown> | null> {
    const response = await this.call(`${this.root}:batchGet`, {
      method: "POST",
      body: { documents: [`${this.root}/${path}`], transaction },
    });
    const results = response as unknown as Array<{
      found?: { fields?: Record<string, FirestoreValue> };
      missing?: string;
    }>;
    const first = Array.isArray(results) ? results[0] : undefined;
    if (!first?.found) return null;
    return decodeFields(first.found.fields);
  }
}

export interface TransactionContext {
  get(path: string): Promise<Record<string, unknown> | null>;
  set(path: string, data: Record<string, unknown>, merge?: boolean): void;
}

function isAborted(error: unknown): boolean {
  return error instanceof Error && /\b(409|ABORTED)\b/.test(error.message);
}
