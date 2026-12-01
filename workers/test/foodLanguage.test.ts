// Run with `npm test`. The scan names each food in the reader's language too.
import assert from "node:assert/strict";
import { test } from "node:test";
import { describePrompt, languageNote, photoPrompt, readerLanguage } from "../src/prompt.ts";
import { MEAL_ANALYSIS_SCHEMA, sanitize, type MealAnalysis } from "../src/schema.ts";

test("only the offered languages are passed to the model", () => {
  assert.equal(readerLanguage("ur"), "ur");
  assert.equal(readerLanguage("ar"), "ar");
  assert.equal(readerLanguage("en"), undefined);
  assert.equal(readerLanguage("fr"), undefined);
  assert.equal(readerLanguage({ toString: () => "ur" }), undefined);
});

test("the prompts say which language and keep name English", () => {
  assert.match(photoPrompt(undefined, "ur"), /Urdu script/);
  assert.match(photoPrompt("no rice", "ar"), /no rice[\s\S]*Arabic script/);
  assert.match(describePrompt("daal chawal", "ur"), /Keep name and portion_desc in English/);
  assert.match(languageNote(undefined), /set local_name and local_portion to null/);
});

test("the strict schema requires both translated fields, nullable", () => {
  const item = MEAL_ANALYSIS_SCHEMA.properties.items.items;
  for (const key of ["local_name", "local_portion"] as const) {
    assert.ok((item.required as readonly string[]).includes(key), key);
    assert.deepEqual(item.properties[key].type, ["string", "null"]);
  }
  // Every property is required, as strict mode demands.
  assert.deepEqual(
    [...item.required].sort(),
    Object.keys(item.properties).sort(),
  );
});

test("empty translations become null and long ones are clamped", () => {
  const analysis: MealAnalysis = {
    observations: "",
    overall_confidence: "high",
    clarifying_question: null,
    items: [
      {
        name: "Chicken karahi",
        local_name: "  ",
        portion_desc: "1 plate",
        local_portion: "ا".repeat(200),
        portion_grams: 300,
        calories: 450,
        protein_g: 35,
        carbs_g: 10,
        fat_g: 30,
        fiber_g: 2,
        sugar_g: 3,
        confidence: "high",
      },
    ],
  };
  const [item] = sanitize(analysis).items;
  assert.equal(item.local_name, null);
  assert.equal(item.local_portion?.length, 80);
  assert.equal(item.name, "Chicken karahi");
});
