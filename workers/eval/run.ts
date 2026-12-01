// Scan eval: run labelled meal photos through the app's own prompt and
// schema, and report how far the estimates are from the weighed truth.
//
//   OPENROUTER_API_KEY=... npm run eval -- [--model openai/gpt-5.6-luna]
//       [--effort low] [--repeat 1] [--base-url https://openrouter.ai/api/v1]
//
// Reads eval/meals.json (see README.md) and writes eval/results/<stamp>.json.
// It calls the provider directly rather than the Worker, so it spends no
// user's quota and needs no sign-in, and it imports SYSTEM_PROMPT,
// photoPrompt and MEAL_ANALYSIS_SCHEMA from src/ so what it measures is what
// the app ships. The model and effort default to scan.ts's DEFAULTS; the
// deployed app reads config/scan, so pass --model to match it if that moved.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { dirname, extname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { PROMPT_VERSION, SYSTEM_PROMPT, photoPrompt } from "../src/prompt.ts";
import { MEAL_ANALYSIS_SCHEMA, sanitize, type MealAnalysis } from "../src/schema.ts";
import { NUTRIENTS, spread, summarise, total, type Estimate, type Truth } from "./metrics.ts";

const here = dirname(fileURLToPath(import.meta.url));

function flag(name: string, fallback: string): string {
  const at = process.argv.indexOf(`--${name}`);
  return at > 0 && process.argv[at + 1] ? process.argv[at + 1] : fallback;
}

const baseUrl = flag("base-url", "https://openrouter.ai/api/v1");
const model = flag("model", "openai/gpt-5.6-luna");
const effort = flag("effort", "low");
const repeat = Math.max(1, Number(flag("repeat", "1")));
const key = process.env.OPENROUTER_API_KEY ?? process.env.OPENAI_API_KEY;
if (!key) {
  console.error("Set OPENROUTER_API_KEY (or OPENAI_API_KEY with --base-url).");
  process.exit(1);
}

const mealsPath = join(here, "meals.json");
if (!existsSync(mealsPath)) {
  console.error("No eval/meals.json yet. See eval/README.md for the format.");
  process.exit(1);
}
const meals = JSON.parse(readFileSync(mealsPath, "utf8")) as Truth[];

const mime: Record<string, string> = {
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".png": "image/png",
  ".webp": "image/webp",
  ".heic": "image/heic",
};

async function scan(meal: Truth): Promise<{ analysis: MealAnalysis; cost: number }> {
  const file = join(here, meal.photo);
  const image = readFileSync(file).toString("base64");
  const response = await fetch(`${baseUrl}/chat/completions`, {
    method: "POST",
    headers: { authorization: `Bearer ${key}`, "content-type": "application/json" },
    body: JSON.stringify({
      model,
      messages: [
        { role: "system", content: SYSTEM_PROMPT },
        {
          role: "user",
          content: [
            { type: "text", text: photoPrompt(meal.hint) },
            {
              type: "image_url",
              image_url: {
                url: `data:${mime[extname(file).toLowerCase()] ?? "image/jpeg"};base64,${image}`,
                detail: "high",
              },
            },
          ],
        },
      ],
      reasoning: { effort },
      max_tokens: 4000,
      response_format: {
        type: "json_schema",
        json_schema: { name: "meal_analysis", strict: true, schema: MEAL_ANALYSIS_SCHEMA },
      },
      provider: { require_parameters: true },
    }),
  });
  if (!response.ok) throw new Error(`${response.status} ${await response.text()}`);
  const body = (await response.json()) as {
    choices?: { message?: { content?: string } }[];
    usage?: { cost?: number };
  };
  const text = body.choices?.[0]?.message?.content ?? "";
  return { analysis: sanitize(JSON.parse(text) as MealAnalysis), cost: body.usage?.cost ?? 0 };
}

const rows: { truth: Truth; estimate: Estimate }[] = [];
const repeats: number[][] = [];
const detail: unknown[] = [];
let cost = 0;

for (const meal of meals) {
  const runs: Estimate[] = [];
  for (let i = 0; i < repeat; i++) {
    try {
      const { analysis, cost: c } = await scan(meal);
      cost += c;
      const estimate = total(analysis.items);
      runs.push(estimate);
      detail.push({ photo: meal.photo, run: i, estimate, observations: analysis.observations });
    } catch (error) {
      console.error(`${meal.photo}: ${error}`);
    }
  }
  if (!runs.length) continue;
  // The first run is the one a person would have seen; the rest measure spread.
  rows.push({ truth: meal, estimate: runs[0] });
  repeats.push(runs.map((r) => r.kcal));
  const e = runs[0];
  console.log(
    `${meal.photo.padEnd(32)} kcal ${String(Math.round(e.kcal)).padStart(5)} / ${meal.kcal}` +
      `   fat ${Math.round(e.fat)} / ${meal.fat}`,
  );
}

const overall = summarise(rows);
const byCuisine: Record<string, unknown> = {};
for (const cuisine of new Set(rows.map((r) => r.truth.cuisine ?? "unlabelled"))) {
  byCuisine[cuisine] = summarise(rows.filter((r) => (r.truth.cuisine ?? "unlabelled") === cuisine));
}

console.log(`\n${overall.meals} meals, ${model}, effort ${effort}, prompt ${PROMPT_VERSION}`);
for (const n of NUTRIENTS) {
  console.log(`  ${n.padEnd(8)} MAPE ${overall.mape[n]}%   bias ${overall.bias[n]}`);
}
if (repeat > 1) console.log(`  repeat spread (kcal) ${spread(repeats)}%`);
console.log(`  cost $${cost.toFixed(4)}`);

mkdirSync(join(here, "results"), { recursive: true });
const stamp = new Date().toISOString().replace(/[:.]/g, "-");
writeFileSync(
  join(here, "results", `${stamp}.json`),
  JSON.stringify(
    { model, effort, promptVersion: PROMPT_VERSION, repeat, overall, byCuisine,
      repeatSpreadPct: repeat > 1 ? spread(repeats) : null, cost, detail },
    null,
    2,
  ),
);
