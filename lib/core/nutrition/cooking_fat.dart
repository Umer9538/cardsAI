import '../models/models.dart';

/// The fat a photograph cannot show, as one item the person adds in a tap.
///
/// A weighed-meal test of photo trackers (NIH/NIDDK, NUTRITION 2026: Cal AI,
/// MyFitnessPal, Lose It! and Appediet against 102 meals weighed to 0.1 g)
/// found every one of them **under** by 252–345 kcal a meal, about 30 g of
/// that in fat — the oil, butter and ghee a dish is cooked in, which is
/// absorbed or underneath and so is not in the picture. Desi home cooking is
/// the extreme case: a karahi or a daal tarka carries tablespoons of oil or
/// ghee that no camera can see.
///
/// The prompt now assumes a cuisine's typical cooking fat, but the person was
/// in the kitchen and the model was not. So the result screen offers this:
/// one tap adds a tablespoon, each further tap another, and the item can be
/// removed or edited like any other. One tablespoon is the unit because it
/// is the one people pour in — and close enough across oils and ghee that a
/// single figure is honest.
abstract final class CookingFat {
  /// The diary item's id. One per meal: further taps grow it rather than
  /// adding a second row.
  static const String id = 'cooking-fat';

  /// Per tablespoon, about 13.6 g: USDA FoodData Central puts vegetable oils
  /// at 884 kcal/100 g and ghee at 876, so 120 kcal and 13.6 g fat is both.
  static const double gramsPerSpoon = 13.6;
  static const Nutrition perSpoon = Nutrition(calories: 120, fat: 13.6);

  /// Most tablespoons the button will add. Past this it is a typo, not a
  /// meal, and the edit sheet is there for anything genuinely larger.
  static const int maxSpoons = 6;

  /// The item for [spoons] tablespoons.
  static FoodItem item(int spoons) => FoodItem(
    id: id,
    name: 'Oil or ghee, $spoons tbsp',
    nutrition: perSpoon * spoons.toDouble(),
    portionDescription: '$spoons tbsp',
    portionGrams: gramsPerSpoon * spoons,
    source: FoodSource.manual,
    confidence: FoodConfidence.high,
    userEdited: true,
  );

  /// Tablespoons already in [items], or 0.
  static int spoonsIn(List<FoodItem> items) {
    for (final item in items) {
      if (item.id != id) continue;
      final grams = item.portionGrams ?? gramsPerSpoon;
      return (grams / gramsPerSpoon).round().clamp(1, maxSpoons);
    }
    return 0;
  }

  /// [items] with one more tablespoon, or unchanged at [maxSpoons].
  static List<FoodItem> addSpoon(List<FoodItem> items) {
    final spoons = spoonsIn(items);
    if (spoons >= maxSpoons) return items;
    final next = item(spoons + 1);
    if (spoons == 0) return [...items, next];
    return [for (final i in items) i.id == id ? next : i];
  }

  /// Whether to offer the button for a scan from [input]. Not for a barcode
  /// or a database search: a packet's label and a reference food already
  /// state their fat.
  static bool offeredFor(ScanInput? input) =>
      input == ScanInput.photo ||
      input == ScanInput.gallery ||
      input == ScanInput.text;
}
