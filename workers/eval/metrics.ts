// The arithmetic of the scan eval, kept pure so `npm test` can pin it.

export type Nutrient = "kcal" | "protein" | "carbs" | "fat";
export const NUTRIENTS: Nutrient[] = ["kcal", "protein", "carbs", "fat"];

/** One labelled meal: what was actually on the plate, weighed. */
export interface Truth {
  photo: string;
  kcal: number;
  protein: number;
  carbs: number;
  fat: number;
  /** Free label for grouping, e.g. "south-asian", "gulf", "western". */
  cuisine?: string;
  /** Optional note the person would have typed on the capture screen. */
  hint?: string;
}

export type Estimate = Record<Nutrient, number>;

export interface Summary {
  meals: number;
  /** Mean absolute percentage error, as a percentage. */
  mape: Record<Nutrient, number>;
  /** Mean signed error (estimate - truth), in kcal or grams. Negative is under. */
  bias: Record<Nutrient, number>;
}

/**
 * MAPE and bias over every meal. A truth of zero has no percentage error, so
 * it is left out of that nutrient's MAPE (a plate of plain rice has ~0 fat)
 * but still counts towards its bias.
 */
export function summarise(rows: { truth: Truth; estimate: Estimate }[]): Summary {
  const mape = {} as Record<Nutrient, number>;
  const bias = {} as Record<Nutrient, number>;
  for (const n of NUTRIENTS) {
    const pct: number[] = [];
    let signed = 0;
    for (const { truth, estimate } of rows) {
      const diff = estimate[n] - truth[n];
      signed += diff;
      if (truth[n] > 0) pct.push(Math.abs(diff) / truth[n]);
    }
    mape[n] = pct.length ? round((100 * sum(pct)) / pct.length) : NaN;
    bias[n] = rows.length ? round(signed / rows.length) : NaN;
  }
  return { meals: rows.length, mape, bias };
}

/**
 * How far repeat scans of one photo disagree: the mean, over photos, of
 * (max - min) / mean of the calorie estimates. 0 means every repeat agreed.
 * The app caches a photo's answer so a person never sees this, but a model
 * that varies 30% run to run is one whose single answer is a coin toss.
 */
export function spread(repeats: number[][]): number {
  const per = repeats
    .filter((runs) => runs.length > 1)
    .map((runs) => {
      const mean = sum(runs) / runs.length;
      return mean > 0 ? (Math.max(...runs) - Math.min(...runs)) / mean : 0;
    });
  return per.length ? round((100 * sum(per)) / per.length) : NaN;
}

/** An analysis' items summed into one estimate. */
export function total(
  items: { calories: number; protein_g: number; carbs_g: number; fat_g: number }[],
): Estimate {
  return {
    kcal: sum(items.map((i) => i.calories)),
    protein: sum(items.map((i) => i.protein_g)),
    carbs: sum(items.map((i) => i.carbs_g)),
    fat: sum(items.map((i) => i.fat_g)),
  };
}

const sum = (xs: number[]) => xs.reduce((a, b) => a + b, 0);
const round = (x: number) => Math.round(x * 10) / 10;
