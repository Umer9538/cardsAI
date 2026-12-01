import '../../features/settings/presentation/legal_content.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';

part 'regional_foods_data.dart';

/// Saudi and Bahraini dishes, per 100 g, from the two governments' own food
/// composition tables — and searched before the US database.
///
/// USDA FoodData Central, which search mirrors, has no kabsa, no machboos and
/// no harees; the nearest it offers is "rice with meat", which is a different
/// plate. The research behind this app found Gulf food-composition data
/// scarce and named the two tables that now exist: the **Saudi Food
/// Composition Tables** (SFDA, 2026, lab-analysed, 130 dishes) and the
/// **Bahrain Food Composition Tables** (Ministry of Health, 2025, 82 items).
/// Every figure here is copied from them — `tool/gulf_dishes_source.json`
/// records the page — and nothing is computed or filled in. Six rows the
/// sources contradict themselves on are left out.
///
/// Bundled rather than in Firestore: 206 rows is a few kilobytes, it works
/// offline and on `BACKEND=local`, and it costs no reads.
class RegionalFood {
  const RegionalFood(
    this.id,
    this.name,
    this.nameAr,
    this.country,
    this.source,
    this.aliases, {
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber,
    this.sugar,
  });

  final String id;
  final String name;
  final String nameAr;

  /// `SA` or `BH`.
  final String country;
  final String source;

  /// Other spellings people type — "hummus" for "Hommos".
  final String aliases;

  /// Per 100 g. A null macro is one the source reports below detection or
  /// not defined, and is carried as zero.
  final double kcal;
  final double? protein;
  final double? carbs;
  final double? fat;
  final double? fiber;
  final double? sugar;

  static List<RegionalFood> get all => _dishes;

  String get countryName => country == 'SA' ? 'Saudi' : 'Bahraini';

  /// As a diary item: 100 g, which the result screen's portion control and
  /// the household measures take from there.
  FoodItem toFoodItem() => FoodItem(
    id: 'regional-$id',
    name: '$name ($countryName)',
    nutrition: Nutrition(
      calories: kcal,
      protein: protein ?? 0,
      carbs: carbs ?? 0,
      fat: fat ?? 0,
      fiber: fiber ?? 0,
      sugar: sugar ?? 0,
    ),
    portionDescription: '100 g',
    portionGrams: 100,
    // The tables' own Arabic name, which is what an Arabic reader calls it —
    // better than anything a translation of the English would produce.
    localName: '$nameAr (${country == 'SA' ? 'سعودي' : 'بحريني'})',
    localPortion: '100 غ',
    localLanguage: 'ar',
    source: FoodSource.database,
    // Measured composition, but the portion is still the person's to set.
    confidence: FoodConfidence.medium,
  );

  /// The dishes matching [query], best first. Every word typed must start a
  /// word of the dish's name, Arabic name or aliases; an exact name match
  /// sorts above a partial one.
  static List<RegionalFood> search(String query, {int limit = 5}) {
    final words = _words(query);
    if (words.isEmpty) return const [];
    final scored = <(int, RegionalFood)>[];
    for (final dish in _dishes) {
      final hay = _words('${dish.name} ${dish.nameAr} ${dish.aliases}');
      if (!words.every((w) => hay.any((h) => h.startsWith(w)))) continue;
      final own = _words(dish.name);
      final score =
          (own.length == words.length ? 2 : 0) +
          words.where((w) => own.any((h) => h.startsWith(w))).length;
      scored.add((score, dish));
    }
    scored.sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final (_, dish) in scored.take(limit)) dish];
  }

  /// Lower-case words of two letters or more, Arabic kept as it is.
  static List<String> _words(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[’‘`]'), "'")
      .split(RegExp(r"[^a-z0-9؀-ۿ']+"))
      .map((w) => w.replaceAll("'", ''))
      .where((w) => w.length >= 2)
      .toList();

  /// The sources, for the Help page: title, publisher, year, URL.
  static List<(String, String, int, String)> get sources =>
      _sources.values.toList();

  /// Credits at the foot of Help, under the photo credits.
  static List<LegalBlock> get credits => [
    const LegalBlock('Gulf Dish Data', isHeading: true),
    const LegalBlock(
      'Nutrition for Saudi and Bahraini dishes in search is from these '
      'national food composition tables, used with thanks:',
    ),
    for (final (title, publisher, year, url) in sources)
      LegalBlock('$title — $publisher, $year. $url'),
  ];
}

/// Search with the Gulf dishes first, then whatever [inner] finds.
///
/// A query that names one of these dishes gets the measured plate ahead of
/// the nearest US entry; anything else falls straight through unchanged.
class RegionalFoodRepository implements FoodDatabaseRepository {
  RegionalFoodRepository(this.inner);

  final FoodDatabaseRepository inner;

  @override
  Future<FoodItem?> lookupBarcode(String barcode) =>
      inner.lookupBarcode(barcode);

  @override
  Future<List<FoodItem>> search(String query, {int limit = 20}) async {
    final regional = [
      for (final dish in RegionalFood.search(query)) dish.toFoodItem(),
    ];
    if (regional.length >= limit) return regional.take(limit).toList();
    List<FoodItem> rest;
    try {
      rest = await inner.search(query, limit: limit - regional.length);
    } catch (_) {
      // The regional answer is still an answer.
      if (regional.isNotEmpty) return regional;
      rethrow;
    }
    return [...regional, ...rest];
  }
}
