import { deleteAccount } from "./account.js";
import { requireAppCheck } from "./appcheck.js";
import { requireAuth } from "./auth.js";
import { timingSafeEqual, utf8 } from "./bytes.js";
import { syncCatalogue } from "./catalogue.js";
import { HttpsError, callableData, json } from "./callable.js";
import type { Env } from "./env.js";
import { sendEmailOtp, verifyEmailOtp } from "./otp.js";
import { searchFoods } from "./foods.js";
import { deletePhoto, uploadPhoto } from "./photos.js";
import { generatePlan, type GeneratePlanRequest } from "./planner.js";
import { legalKind, legalResponse } from "./legalPage.js";
import { grantBonusScans } from "./rewards.js";
import { analyzeMeal, type ScanRequest } from "./scan.js";
import { handleStoreNotification } from "./storeNotify.js";
import { activateSubscription, cancelSubscription } from "./subscription.js";
import { runPush } from "./push.js";

/**
 * The Carbs AI backend.
 *
 * Replaces the Firebase Cloud Functions in `functions/`, so the Firebase
 * project can stay on Spark — Spark blocks outbound calls to any non-Google
 * host, which is what made the OpenAI call undeployable there.
 *
 * Firebase remains the system of record. Auth still issues the tokens, and
 * Firestore still holds every document; this Worker reaches both over REST with
 * a service-account token, which carries the same authority the Admin SDK did,
 * including bypassing security rules. The rules themselves are unchanged.
 *
 * The named routes speak the Firebase **callable** protocol, because the client
 * still calls them through `cloud_functions` with `httpsCallableFromUrl` — that
 * keeps the SDK attaching the ID token and keeps every error translation
 * already written in the Dart repositories. `/photos` is plain HTTP instead:
 * there is no callable shape for a binary body.
 */

type Callable = (env: Env, uid: string, data: unknown) => Promise<unknown>;

const CALLABLES: Record<string, Callable> = {
  analyzeMeal: (env, uid, data) => analyzeMeal(env, uid, data as ScanRequest),
  sendEmailOtp: (env, uid) => sendEmailOtp(env, uid),
  verifyEmailOtp: (env, uid, data) => verifyEmailOtp(env, uid, data as { code?: string }),
  activateSubscription: (env, uid, data) =>
    activateSubscription(env, uid, data as { planId?: string }),
  cancelSubscription: (env, uid) => cancelSubscription(env, uid),
  searchFoods: (env, uid, data) =>
    searchFoods(env, uid, data as { query?: string; limit?: number }),
  grantBonusScans: (env, uid) => grantBonusScans(env, uid),
  generatePlan: (env, uid, data) =>
    generatePlan(env, uid, data as GeneratePlanRequest),
  deleteAccount: (env, uid) => deleteAccount(env, uid),
};

const CORS: Record<string, string> = {
  "access-control-allow-origin": "*",
  "access-control-allow-headers":
    "authorization, content-type, x-meal-id, x-firebase-appcheck",
  "access-control-allow-methods": "POST, DELETE, OPTIONS",
  "access-control-max-age": "86400",
};

/** Hourly, five past: the weekly report and win-back. See `push.ts`. */
const PUSH_CRON = "5 * * * *";

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    // Preflight, for a web build. Mobile never sends one.
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS });
    }
    return withCors(await route(request, env));
  },

  // Module syntax looks for `scheduled` on the default export. Declared as a
  // separate named export it is simply never called, and the cron fires into
  // nothing — silently, which is the worst way to find out.
  async scheduled(
    controller: ScheduledController,
    env: Env,
    ctx: ExecutionContext,
  ): Promise<void> {
    // Two schedules in wrangler.toml, each with its own job. Matched on the
    // cron string so adding a third cannot quietly run the wrong one.
    if (controller.cron === PUSH_CRON) {
      ctx.waitUntil(
        runPush(env).catch((error) => console.error("push run failed", error)),
      );
      return;
    }
    await refreshCatalogue(env, ctx);
  },
};

/**
 * Every failure leaves here as a well-formed callable error.
 *
 * An unexpected throw must never reach the client as a stack trace or an
 * upstream provider's error string — both leak internals, and neither is
 * something to put in front of someone mid-meal.
 */
async function route(request: Request, env: Env): Promise<Response> {
  const path = new URL(request.url).pathname.replace(/^\/+|\/+$/g, "");

  try {
    if (path === "health") return json({ ok: true });

    // The privacy policy and terms, as pages. Public and unauthenticated on
    // purpose: a store reviewer, a regulator and a person who has not installed
    // the app all have to be able to read them, and Play will not accept a
    // listing without a policy URL it can fetch.
    const legal = legalKind(path);
    if (legal) return legalResponse(legal);

    // Rewrites the food catalogue. Gated by a shared key rather than a user
    // session: this is an operator action, and a signed-in user triggering tens
    // of thousands of Firestore writes is not a feature.
    if (path === "syncFoods") {
      const offered = utf8(request.headers.get("x-sync-key") ?? "");
      const expected = utf8(env.SYNC_KEY ?? "");
      if (expected.length === 0 || !timingSafeEqual(offered, expected)) {
        throw new HttpsError("permission-denied", "Not allowed.");
      }
      const params = new URL(request.url).searchParams;
      const budget = Number(params.get("budget")) || undefined;
      try {
        return json(await syncCatalogue(env, budget, params.get("reset") === "1"));
      } catch (error) {
        // Reported rather than swallowed into a generic 500. This route is
        // already behind SYNC_KEY, so the caller is an operator who needs to
        // know what broke — and a sync that fails silently mid-catalogue is
        // the hardest kind of failure to chase.
        if (error instanceof HttpsError) throw error;
        console.error("sync failed", error);
        return json(
          {
            error: {
              status: "INTERNAL",
              message: error instanceof Error ? error.message.slice(0, 800) : String(error),
            },
          },
          500,
        );
      }
    }

    // Store server notifications: a refund, a lapse, a renewal.
    //
    // Not a callable and not behind requireAuth — the caller is Apple or
    // Google's Pub/Sub, neither of which holds a Firebase token. The key in
    // the path is what gates it, and the body is treated as a hint rather than
    // as fact; see storeNotify.ts.
    const notify = path.match(/^storeNotify\/(google|apple)\/(.+)$/);
    if (notify) {
      if (request.method !== "POST") throw new HttpsError("not-found", "No such route.");
      return await handleStoreNotification(env, notify[1]!, notify[2]!, request);
    }

    if (path === "photos") {
      await requireAppCheck(request, env);
      const uid = await requireAuth(request, env);
      if (request.method === "POST") return await uploadPhoto(env, uid, request);
      if (request.method === "DELETE") return await deletePhoto(env, uid, request);
      throw new HttpsError("not-found", "No such route.");
    }

    // `CALLABLES[path]` is an own-property lookup, and that is not a style
    // choice. A plain object literal inherits from `Object.prototype`, so
    // `CALLABLES["constructor"]` returned the `Object` function itself, which
    // this line then called as `handler(env, uid, data)` — `Object(env)` is
    // `env` — and the next line serialised every Worker secret, the Firebase
    // service-account private key included, to any signed-in caller.
    // `"toString"`, `"valueOf"` and `"__proto__"` reached the same dispatch.
    const handler = Object.prototype.hasOwnProperty.call(CALLABLES, path)
      ? CALLABLES[path]
      : undefined;
    if (typeof handler !== "function" || request.method !== "POST") {
      throw new HttpsError("not-found", "No such route.");
    }

    // Attestation first, then identity. Both are cheap; doing attestation
    // first means an unattested flood never reaches the JWKS fetch.
    await requireAppCheck(request, env);
    const uid = await requireAuth(request, env);
    const data = await callableData<unknown>(request);
    return json({ result: await handler(env, uid, data) });
  } catch (error) {
    if (error instanceof HttpsError) return error.toResponse();
    console.error("unhandled", error instanceof Error ? error.stack : error);
    return new HttpsError("internal", "Something went wrong. Please try again.").toResponse();
  }
}

/**
 * Daily catalogue refresh.
 *
 * Daily, not faster: FDC publishes these datasets a few times a year, and the
 * key allows 1000 requests an hour that real searches also draw on. Each run
 * takes a slice and records where it stopped, so the catalogue is walked
 * continuously rather than rebuilt in one go.
 */
async function refreshCatalogue(env: Env, ctx: ExecutionContext): Promise<void> {
  ctx.waitUntil(
    syncCatalogue(env).catch((error) => console.error("scheduled sync failed", error)),
  );
}

function withCors(response: Response): Response {
  const headers = new Headers(response.headers);
  for (const [key, value] of Object.entries(CORS)) headers.set(key, value);
  return new Response(response.body, { status: response.status, headers });
}
