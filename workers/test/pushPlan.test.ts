// Run with `npm test`: Node's own runner, with TypeScript types stripped.
import assert from "node:assert/strict";
import { test } from "node:test";
import {
  daysBetween,
  fullPictureDays,
  localDay,
  offsetsAt,
  parseVoice,
  OFFSETS,
  weeklyMessage,
  winbackMessage,
  winbackStage,
} from "../src/pushPlan.ts";

// Sunday 29 November 2026, 14:05 UTC. (Months are 0-based: 10 is November.)
const SUNDAY_1405 = Date.UTC(2026, 10, 29, 14, 5);

test("offsets span every real zone in 15-minute steps", () => {
  assert.equal(OFFSETS[0], -720);
  assert.equal(OFFSETS.at(-1), 840);
  assert.ok(OFFSETS.includes(345), "Nepal, +5:45");
  assert.ok(OFFSETS.includes(765), "Chatham Islands, +12:45");
});

test("an hourly run reaches each zone once, and at most four offsets", () => {
  // At 14:05 UTC, 19:xx local is +5:00 (Karachi), +5:15, +5:30 (India), +5:45.
  assert.deepEqual(offsetsAt(SUNDAY_1405, 19, 0), [300, 315, 330, 345]);
  // Every offset is hit by exactly one of the day's 24 runs.
  const seen = new Map<number, number>();
  for (let h = 0; h < 24; h++) {
    for (const o of offsetsAt(Date.UTC(2026, 10, 30, h, 5), 18)) {
      seen.set(o, (seen.get(o) ?? 0) + 1);
    }
  }
  assert.equal(seen.size, OFFSETS.length);
  for (const n of seen.values()) assert.equal(n, 1);
});

test("the weekly report only goes out on a Sunday evening, local time", () => {
  // Sunday 14:05 UTC is already Monday 03:05 in Auckland (+13:00).
  assert.ok(!offsetsAt(SUNDAY_1405, 19, 0).includes(780));
  assert.deepEqual(offsetsAt(SUNDAY_1405, 19, 1), []);
});

test("win-back goes out three days away and ten, and never otherwise", () => {
  const today = "2026-11-30";
  assert.equal(winbackStage("2026-11-27", today), 3);
  assert.equal(winbackStage("2026-11-20", today), 10);
  for (const day of ["2026-11-30", "2026-11-29", "2026-11-28", "2026-11-26", "2026-11-19", "2026-10-01"]) {
    assert.equal(winbackStage(day, today), null, day);
  }
});

test("days are counted in the person's own time", () => {
  // 21:30 UTC on the 29th is the 30th in Karachi.
  assert.equal(localDay(Date.UTC(2026, 10, 29, 21, 30), 300), "2026-11-30");
  assert.equal(daysBetween("2026-11-24", "2026-11-30"), 6);
});

test("a full-picture day needs two meals, within the week ending today", () => {
  const at = (d: number, h: number) => Date.UTC(2026, 10, d, h, 0);
  const meals = [
    at(30, 8), at(30, 13),          // today: full
    at(29, 8),                      // one meal: not full
    at(25, 8), at(25, 13), at(25, 19), // full
    at(23, 8), at(23, 13),          // eight days ago: outside the week
  ];
  assert.equal(fullPictureDays(meals, 0, "2026-11-30"), 2);
});

test("a week with no full days sends nothing", () => {
  assert.equal(weeklyMessage(0), null);
  assert.match(weeklyMessage(5)!.body, /^5 of 7 days/);
  assert.doesNotMatch(weeklyMessage(7)!.body, /\d/);
});

test("nothing scolds, shouts, or puts a body figure on a lock screen", () => {
  const all = (["gentle", "deadpan", "minimal"] as const).flatMap((v) => [
    weeklyMessage(1, v)!, weeklyMessage(7, v)!, winbackMessage(3, v), winbackMessage(10, v),
  ]);
  for (const m of all) {
    const text = `${m.title} ${m.body}`.toLowerCase();
    for (const word of ["streak", "missed", "forgot", "behind", "failed", "still not", "!", "kcal", "kg", "lb"]) {
      assert.ok(!text.includes(word), `"${text}" contains "${word}"`);
    }
  }
  assert.notEqual(winbackMessage(3).body, winbackMessage(10).body);
});

test("the voice chosen in the app is the voice of the push", () => {
  assert.equal(parseVoice("deadpan"), "deadpan");
  assert.equal(parseVoice("shouty"), "gentle", "unknown falls back");
  assert.equal(parseVoice(undefined), "gentle");
  const bodies = new Set((["gentle", "deadpan", "minimal"] as const).map((v) => weeklyMessage(3, v)!.body));
  assert.equal(bodies.size, 3);
  for (const v of ["gentle", "deadpan", "minimal"] as const) {
    assert.doesNotMatch(weeklyMessage(7, v)!.body, /\d/, `${v}: a full week needs no number`);
  }
});

test("pushes speak the app's language", async () => {
  const { parseLang } = await import("../src/pushPlan.ts");
  assert.equal(parseLang("ur"), "ur");
  assert.equal(parseLang("fr"), "en");
  assert.equal(parseLang(undefined), "en");
  assert.equal(weeklyMessage(5, "gentle", "ur")?.title, "آپ کا ہفتہ");
  assert.match(weeklyMessage(5, "gentle", "ar")!.body, /5 من 7/);
  assert.equal(winbackMessage(3, "minimal", "ar").title, "يومياتك");
  // English unchanged.
  assert.equal(weeklyMessage(7, "minimal")?.body, "A full week.");
  for (const lang of ["ur", "ar"] as const) {
    for (const voice of ["gentle", "deadpan", "minimal"] as const) {
      for (const body of [weeklyMessage(7, voice, lang)!.body, winbackMessage(10, voice, lang).body]) {
        assert.ok(!body.includes("!"), body);
        assert.ok(/[؀-ۿ]/.test(body), body);
      }
    }
  }
});
