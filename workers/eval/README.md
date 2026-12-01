# Scan eval

Nothing has ever measured how accurate this app's scan is. The only weighed
test of photo trackers (NIH/NIDDK, NUTRITION 2026) found Cal AI, MyFitnessPal,
Lose It! and Appediet all **under** by 252–345 kcal a meal, mostly fat, and
the scan prompt has been changed twice since without a number to say whether
it helped. This is that number.

## Making the set

1. Photograph a meal the way a person would, before eating — one photo, plate
   in frame, any phone.
2. Weigh every component on a kitchen scale, including the oil or ghee that
   went into the pan, and work out the true calories, protein, carbs and fat
   from the labels or USDA FoodData Central.
3. Put the photo in `eval/photos/` and add a row to `eval/meals.json`:

```json
[
  {
    "photo": "photos/chicken-karahi-1.jpg",
    "kcal": 712, "protein": 46, "carbs": 9, "fat": 54,
    "cuisine": "south-asian",
    "hint": ""
  }
]
```

`cuisine` groups the report (use `south-asian`, `gulf`, `western`, `east-asian`
or anything consistent). `hint` is what someone would type in the note field;
leave it empty to measure the photo alone.

Aim for 150 meals before trusting a figure — the PRD's bar — with plenty of
home-cooked desi and Gulf food, because that is where every published test
found the trackers worst and where this app's audience eats.

## Running it

```bash
cd workers
OPENROUTER_API_KEY=sk-or-... npm run eval
OPENROUTER_API_KEY=sk-or-... npm run eval -- --repeat 3            # also measure run-to-run spread
OPENROUTER_API_KEY=sk-or-... npm run eval -- --model openai/gpt-5.6-terra
```

It prints each meal, then MAPE and signed bias per nutrient (negative bias
means under), and writes the whole run — every estimate and the model's
observations — to `eval/results/`. At about $0.0012 a photo, 150 meals cost
under twenty cents a run.

Compare runs before changing the prompt or `config/scan.model`: model choice
moves accuracy far more than wording does, and a prompt edit that is not
measured here is a guess.
