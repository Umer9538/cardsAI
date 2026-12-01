import assert from "node:assert/strict";
import { test } from "node:test";
import { spread, summarise, total } from "../eval/metrics.ts";

const truth = (kcal: number, fat: number) => ({
  photo: "x.jpg", kcal, protein: 20, carbs: 50, fat,
});
const est = (kcal: number, fat: number) => ({ kcal, protein: 20, carbs: 50, fat });

test("MAPE and signed bias", () => {
  const s = summarise([
    { truth: truth(500, 20), estimate: est(400, 10) }, // 20% under, 50% under
    { truth: truth(400, 10), estimate: est(500, 10) }, // 25% over, exact
  ]);
  assert.equal(s.meals, 2);
  assert.equal(s.mape.kcal, 22.5);
  assert.equal(s.bias.kcal, 0);
  assert.equal(s.mape.fat, 25);
  assert.equal(s.bias.fat, -5);
  assert.equal(s.mape.protein, 0);
});

test("a zero truth counts towards bias, not MAPE", () => {
  const s = summarise([{ truth: truth(300, 0), estimate: est(300, 4) }]);
  assert.ok(Number.isNaN(s.mape.fat));
  assert.equal(s.bias.fat, 4);
});

test("repeat spread", () => {
  assert.equal(spread([[100, 100, 100]]), 0);
  assert.equal(spread([[90, 110]]), 20);
  assert.ok(Number.isNaN(spread([[100]])));
});

test("items sum into one estimate", () => {
  const e = total([
    { calories: 100, protein_g: 1, carbs_g: 2, fat_g: 3 },
    { calories: 50, protein_g: 4, carbs_g: 5, fat_g: 6 },
  ]);
  assert.deepEqual(e, { kcal: 150, protein: 5, carbs: 7, fat: 9 });
});
