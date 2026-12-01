import type { Env } from "./env.js";
import { Firestore } from "./firestore.js";
import { accessToken, projectId } from "./google.js";
import {
  fullPictureDays,
  localDay,
  offsetsAt,
  parseVoice,
  weeklyMessage,
  winbackMessage,
  winbackStage,
  WEEKLY_HOUR,
  WINBACK_HOUR,
  type PushMessage,
  type Voice,
  parseLang,
  type Lang,
} from "./pushPlan.js";

/**
 * The hourly push job: the weekly report and the two win-back messages.
 * Which person gets which, and what it says, is `pushPlan.ts`; this is the
 * reading, sending and record-keeping around it.
 *
 * **Devices.** The app writes `users/{uid}/devices/{fcmToken}` on every open
 * while notifications are permitted — the token, the platform, the device's
 * UTC offset in minutes and the local date it was last opened — and deletes
 * it on sign-out. The offset is what lets one hourly run find only the devices
 * whose local time is right *now*: a collection-group query on `offsetMinutes
 * IN [...]` reads about a twenty-fourth of the devices each hour rather than
 * all of them, which matters against Firestore's free 50k reads a day. It is
 * refreshed on every open, so a daylight-saving change is at most an hour out
 * for someone who has not opened the app since.
 *
 * **Once each.** `users/{uid}/private/push` records what was last sent —
 * `weeklyFor` the local date, `winbackFor` the stage and the last-seen date
 * it was for — so a retried or overlapping run cannot send twice. The path is
 * server-only (no rules match `private/**`), like the other counters there.
 *
 * **Preferences.** The weekly report follows the app's Progress Summary
 * switch and win-back its Meal Reminders switch, both on unless someone turned
 * them off — and a device is only ever registered after its owner granted
 * notification permission, so nobody who said no is reached.
 *
 * **Stale tokens** are deleted when FCM says the app is gone from that
 * device (`UNREGISTERED`, or 404), so a reinstall does not leave a dead
 * device being queried every day.
 */
export async function runPush(
  env: Env,
  nowMs = Date.now(),
): Promise<{ weekly: number; winback: number; removed: number }> {
  const fs = new Firestore(env);
  const result = { weekly: 0, winback: 0, removed: 0 };

  // Sunday evening, local: the weekly report.
  const weeklyOffsets = offsetsAt(nowMs, WEEKLY_HOUR, 0);
  if (weeklyOffsets.length > 0) {
    for (const [uid, devices] of await dueDevices(fs, weeklyOffsets)) {
      try {
        const sent = await weekly(fs, env, uid, devices, nowMs);
        result.weekly += sent.sent;
        result.removed += sent.removed;
      } catch (error) {
        console.error("weekly push failed", uid, error);
      }
    }
  }

  // Every evening, local: win-back for whoever is three or ten days away.
  const winbackOffsets = offsetsAt(nowMs, WINBACK_HOUR);
  for (const [uid, devices] of await dueDevices(fs, winbackOffsets)) {
    try {
      const sent = await winback(fs, env, uid, devices, nowMs);
      result.winback += sent.sent;
      result.removed += sent.removed;
    } catch (error) {
      console.error("win-back push failed", uid, error);
    }
  }

  console.log("push run", JSON.stringify(result));
  return result;
}

interface Device {
  path: string;
  token: string;
  offset: number;
  lastSeenDay: string;
  voice: Voice;
  lang: Lang;
}

/** The devices in [offsets], grouped by their owner's uid. */
async function dueDevices(
  fs: Firestore,
  offsets: number[],
): Promise<Map<string, Device[]>> {
  const rows = await fs.query(
    "devices",
    [{ field: "offsetMinutes", op: "IN", value: offsets }],
    { allDescendants: true },
  );
  return group(rows);
}

function group(
  rows: Array<{ path: string; data: Record<string, unknown> }>,
): Map<string, Device[]> {
  const byUser = new Map<string, Device[]>();
  for (const { path, data } of rows) {
    // users/{uid}/devices/{token}
    const parts = path.split("/");
    if (parts.length !== 4 || parts[0] !== "users") continue;
    const token = typeof data.token === "string" ? data.token : parts[3];
    const device: Device = {
      path,
      token,
      offset: typeof data.offsetMinutes === "number" ? data.offsetMinutes : 0,
      lastSeenDay: typeof data.lastSeenDay === "string" ? data.lastSeenDay : "",
      voice: parseVoice(data.voice),
      lang: parseLang(data.language),
    };
    const list = byUser.get(parts[1]) ?? [];
    list.push(device);
    byUser.set(parts[1], list);
  }
  return byUser;
}

async function preference(fs: Firestore, uid: string, key: string): Promise<boolean> {
  const prefs = await fs.get(`users/${uid}/prefs/notifications`);
  // Unset means the app's default, which is on for both switches used here.
  return prefs?.[key] !== false;
}

async function weekly(
  fs: Firestore,
  env: Env,
  uid: string,
  devices: Device[],
  nowMs: number,
): Promise<{ sent: number; removed: number }> {
  const offset = devices[0].offset;
  const today = localDay(nowMs, offset);
  const state = await fs.get(`users/${uid}/private/push`);
  if (state?.weeklyFor === today) return { sent: 0, removed: 0 };
  if (!(await preference(fs, uid, "goalProgress"))) return { sent: 0, removed: 0 };

  const since = new Date(nowMs - 8 * 86_400_000);
  const meals = await fs.query(
    "meals",
    [{ field: "eatenAtTs", op: "GREATER_THAN_OR_EQUAL", value: since }],
    { parent: `users/${uid}` },
  );
  const times = meals
    .map((m) => m.data.eatenAtTs)
    .filter((t): t is Date => t instanceof Date)
    .map((t) => t.getTime());

  // Recorded whether or not anything is sent, so a week with nothing to say
  // is decided once rather than re-read every run until Monday.
  await fs.set(`users/${uid}/private/push`, { weeklyFor: today });
  const message = weeklyMessage(
    fullPictureDays(times, offset, today),
    devices[0].voice,
    devices[0].lang,
  );
  if (!message) return { sent: 0, removed: 0 };
  return sendAll(fs, env, devices, message, "passive");
}

async function winback(
  fs: Firestore,
  env: Env,
  uid: string,
  due: Device[],
  nowMs: number,
): Promise<{ sent: number; removed: number }> {
  // Last seen on *any* of their devices: someone who moved to a new phone has
  // not gone anywhere, and the old phone must not be told they have.
  const all = group(
    await fs.query("devices", [], { parent: `users/${uid}` }),
  ).get(uid) ?? due;
  const lastSeen = all
    .map((d) => d.lastSeenDay)
    .filter(Boolean)
    .sort()
    .at(-1);
  if (!lastSeen) return { sent: 0, removed: 0 };

  const today = localDay(nowMs, due[0].offset);
  const stage = winbackStage(lastSeen, today);
  if (stage === null) return { sent: 0, removed: 0 };

  const key = `${stage}:${lastSeen}`;
  const state = await fs.get(`users/${uid}/private/push`);
  if (state?.winbackFor === key) return { sent: 0, removed: 0 };
  if (!(await preference(fs, uid, "mealReminders"))) return { sent: 0, removed: 0 };

  await fs.set(`users/${uid}/private/push`, { winbackFor: key });
  return sendAll(fs, env, all, winbackMessage(stage, due[0].voice, due[0].lang), "active");
}

async function sendAll(
  fs: Firestore,
  env: Env,
  devices: Device[],
  message: PushMessage,
  level: "passive" | "active",
): Promise<{ sent: number; removed: number }> {
  let sent = 0;
  let removed = 0;
  for (const device of devices) {
    const outcome = await send(env, device.token, message, level);
    if (outcome === "sent") sent++;
    if (outcome === "gone") {
      await fs.delete(device.path);
      removed++;
    }
  }
  return { sent, removed };
}

/**
 * One message to one device, over FCM's HTTP v1 API with the service
 * account's token — the same token every other Google call here uses, which
 * already carries the `firebase.messaging` scope.
 *
 * iOS: the weekly report is **passive** (it lands in Notification Centre and
 * the summary without lighting the screen — a report is not urgent), win-back
 * **active**. Never time-sensitive: Apple reserves that for something that
 * matters within the hour. Android: the app's own channels and small icon.
 */
async function send(
  env: Env,
  token: string,
  message: PushMessage,
  level: "passive" | "active",
): Promise<"sent" | "gone" | "failed"> {
  const response = await fetch(
    `https://fcm.googleapis.com/v1/projects/${projectId(env)}/messages:send`,
    {
      method: "POST",
      headers: {
        authorization: `Bearer ${await accessToken(env)}`,
        "content-type": "application/json",
      },
      body: JSON.stringify({
        message: {
          token,
          notification: { title: message.title, body: message.body },
          android: {
            notification: {
              channel_id: message.channel,
              icon: "ic_stat_meal",
              color: "#FF5A16",
            },
          },
          apns: {
            payload: { aps: { "interruption-level": level, sound: "default" } },
          },
        },
      }),
    },
  );
  if (response.ok) return "sent";
  const detail = await response.text();
  // The token belongs to an install that no longer exists.
  if (response.status === 404 || detail.includes("UNREGISTERED")) return "gone";
  console.error("FCM send failed", response.status, detail.slice(0, 300));
  return "failed";
}
