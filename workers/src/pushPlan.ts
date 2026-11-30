/**
 * Who is due a server push this hour, and what it says. Pure — no I/O and
 * no imports — so every rule is stated exactly in `test/pushPlan.test.ts`
 * (`npm test`), the way the app's own reminder planner is.
 *
 * The phone schedules everything it can know about: meal reminders, the
 * evening nudge, water, the weigh-in — a week ahead, re-planned on every open,
 * so they stop by themselves when someone stops using the app. What it cannot
 * do is notice that they have stopped, or add up a week. Those two are here:
 *
 *  * **The weekly report**, Sunday 19:00 in the person's own time: how many
 *    days this week had a full picture (two or more meals logged — the
 *    measure the Analysis screen leads with). Built at send time, so the
 *    number is true when it arrives; a scheduled local notification can only
 *    carry a figure from whenever it was scheduled. Never sent for a week with
 *    none: that is a person who has drifted away, and a "0 of 7" is a
 *    telling-off.
 *  * **Win-back**, at 18:00 local, three days and then ten days after the
 *    last time the app was opened — and then nothing. Two messages and
 *    silence, rather than a daily nag: the research on prompts is that
 *    reminders which keep arriving after they have stopped working teach
 *    people to switch the whole channel off.
 *
 * Neither carries a weight, a calorie figure, or a word that scolds. A lock
 * screen is read over a shoulder.
 */

/** The hour, in the person's own time, each kind goes out. */
export const WEEKLY_HOUR = 19;
export const WINBACK_HOUR = 18;

/** Days after the last open that each win-back message goes out. */
export const WINBACK_DAYS = [3, 10] as const;

/** Meals logged in a day that make it a day with a full picture. */
export const FULL_PICTURE = 2;

/**
 * UTC offsets in minutes, in the 15-minute steps real time zones use
 * (Nepal is +5:45, the Chatham Islands +12:45), from -12:00 to +14:00.
 */
export const OFFSETS: number[] = (() => {
  const out: number[] = [];
  for (let m = -12 * 60; m <= 14 * 60; m += 15) out.push(m);
  return out;
})();

/** The wall-clock fields at [nowMs] for a zone [offset] minutes from UTC. */
export function localAt(nowMs: number, offset: number): Date {
  // A Date whose UTC fields read as that zone's local time.
  return new Date(nowMs + offset * 60_000);
}

/** `YYYY-MM-DD` of the local date at [nowMs], [offset] minutes from UTC. */
export function localDay(nowMs: number, offset: number): string {
  return localAt(nowMs, offset).toISOString().slice(0, 10);
}

/** Whole days from [from] to [to], both `YYYY-MM-DD`. */
export function daysBetween(from: string, to: string): number {
  return Math.round((Date.parse(`${to}T00:00:00Z`) - Date.parse(`${from}T00:00:00Z`)) / 86_400_000);
}

/**
 * The offsets whose local time at [nowMs] is within [hour]:00-[hour]:59,
 * optionally only on [weekday] (0 = Sunday). An hourly job therefore reaches
 * each zone exactly once a day — four offsets at most, which is what keeps the
 * device query inside Firestore's 30-value `IN`.
 */
export function offsetsAt(nowMs: number, hour: number, weekday?: number): number[] {
  return OFFSETS.filter((offset) => {
    const local = localAt(nowMs, offset);
    return (
      local.getUTCHours() === hour &&
      (weekday === undefined || local.getUTCDay() === weekday)
    );
  });
}

/**
 * Which win-back message, if any, someone last seen on [lastSeenDay] is due
 * on [today] — 3 or 10 — or null. Exact days, so each goes out once.
 */
export function winbackStage(lastSeenDay: string, today: string): number | null {
  const away = daysBetween(lastSeenDay, today);
  return (WINBACK_DAYS as readonly number[]).includes(away) ? away : null;
}

/**
 * Days among the seven ending [today] with at least [FULL_PICTURE] meals,
 * given each meal's time in ms and the person's offset.
 */
export function fullPictureDays(
  mealTimes: number[],
  offset: number,
  today: string,
): number {
  const perDay = new Map<string, number>();
  for (const t of mealTimes) {
    const day = localDay(t, offset);
    const back = daysBetween(day, today);
    if (back < 0 || back > 6) continue;
    perDay.set(day, (perDay.get(day) ?? 0) + 1);
  }
  let full = 0;
  for (const n of perDay.values()) if (n >= FULL_PICTURE) full++;
  return full;
}

export interface PushMessage {
  title: string;
  body: string;
  /** The Android channel, one of the app's own. */
  channel: "progress" | "meal_reminders";
}

/**
 * The voice the person chose for their notifications in the app
 * (`NotificationVoice`), carried on their device record. Anything unknown is
 * gentle — a voice added in a later app version must not stop the report.
 */
export type Voice = "gentle" | "deadpan" | "minimal";

export function parseVoice(value: unknown): Voice {
  return value === "deadpan" || value === "minimal" ? value : "gentle";
}

/** The weekly report, or null for a week that had no full days. */
export function weeklyMessage(fullDays: number, voice: Voice = "gentle"): PushMessage | null {
  if (fullDays <= 0) return null;
  const all = fullDays >= 7;
  const body = {
    gentle: all
      ? "Every day this week had a full picture. That is a week you can read."
      : `${fullDays} of 7 days this week had a full picture.`,
    deadpan: all
      ? "Seven full days. The avocado is trying to act casual about it."
      : `${fullDays} of 7 days had a full picture. The avocado is quietly impressed.`,
    minimal: all ? "A full week." : `${fullDays} of 7 full days this week.`,
  }[voice];
  return { title: "Your week", body, channel: "progress" };
}

/** The win-back message for [stage] days away. */
export function winbackMessage(stage: number, voice: Voice = "gentle"): PushMessage {
  const first = stage <= 3;
  const body = {
    gentle: first
      ? "It is where you left it. One photo of your next meal picks it back up."
      : "Whenever you are ready, a photo of one meal is all it takes to start again.",
    deadpan: first
      ? "Your diary is right where you left it. One photo, no questions asked."
      : "The avocado kept your seat warm. One photo, whenever.",
    minimal: first ? "Your diary is where you left it." : "One photo starts it again.",
  }[voice];
  return { title: "Your diary", body, channel: "meal_reminders" };
}
