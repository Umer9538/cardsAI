import 'dart:io';

import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/nutrition/cooking_fat.dart';
import 'package:carbsai/core/nutrition/dish_taxonomy.dart';
import 'package:carbsai/data/local/seed_data.dart';
import 'package:carbsai/l10n/content.dart';
import 'package:carbsai/l10n/content_table.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every piece of the app's own content has an Urdu and an Arabic row.
///
/// A missing row is not an error at run time — the English shows instead —
/// which is exactly why it needs a test: the person who notices is the one
/// reading an Urdu screen with an English plan name in the middle of it.
void main() {
  void allIn(Iterable<String> strings, String what) {
    final missing = {
      for (final s in strings)
        if (!contentTable.containsKey(s)) s,
    };
    expect(
      missing,
      isEmpty,
      reason:
          '$what with no translation:\n'
          '${missing.join('\n')}',
    );
  }

  test('every row has both languages, and neither is empty', () {
    for (final MapEntry(:key, :value) in contentTable.entries) {
      expect(value, hasLength(2), reason: key);
      expect(value.every((v) => v.trim().isNotEmpty), isTrue, reason: key);
    }
  });

  test('the diet catalogue', () {
    for (final plan in SeedData.dietPlans) {
      allIn([
        plan.name,
        plan.description,
        plan.goal,
        ...plan.eat,
        ...plan.limit,
        for (final meal in plan.day) ...[
          meal.title,
          for (final item in meal.items) item.name,
        ],
      ], plan.name);
    }
  });

  test('the cooking fat row, at every count it offers', () {
    allIn([
      for (var n = 1; n <= CookingFat.maxSpoons; n++) CookingFat.item(n).name,
    ], 'Cooking fat');
  });

  test('a food shows its own local name, then the table, then English', () {
    const scanned = FoodItem(
      id: 'a',
      name: 'Chicken karahi',
      nutrition: Nutrition(),
      portionDescription: '1 plate',
      localName: 'چکن کڑاہی',
      localPortion: 'ایک پلیٹ',
      localLanguage: 'ur',
    );
    expect(ContentText.food(scanned, 'ur'), 'چکن کڑاہی');
    expect(ContentText.portion(scanned, 'ur'), 'ایک پلیٹ');
    // An Arabic reader of an Urdu-named scan gets the table, then English.
    expect(ContentText.food(scanned, 'ar'), 'دجاج كراهي');
    expect(ContentText.food(scanned, 'en'), 'Chicken karahi');
    // Renaming drops the translation rather than keeping a stale one.
    final renamed = scanned.copyWith(name: 'Mutton karahi');
    expect(renamed.localName, isNull);
    expect(ContentText.food(renamed, 'ur'), 'Mutton karahi');
    // A portion change keeps it.
    expect(scanned.copyWith(portionGrams: 200).localName, 'چکن کڑاہی');
    // And it survives the diary.
    expect(FoodItem.fromJson(scanned.toJson()).localName, 'چکن کڑاہی');
  });

  test('the taste quiz dishes', () {
    allIn(DishTaxonomy.all.map((d) => d.name), 'Dishes');
  });

  test('the activities', () {
    allIn(ActivityCatalogue.kinds.map((k) => k.name), 'Activities');
  });

  test('the regions a suggested reminder time names', () {
    final source = File(
      'lib/core/notifications/meal_clock.dart',
    ).readAsStringSync();
    final regions = RegExp(
      r"region: '([^']+)'",
    ).allMatches(source).map((m) => m.group(1)!);
    expect(regions, isNotEmpty);
    allIn(regions, 'Regions');
  });

  test("every message the app's repositories raise", () {
    final messages = <String>{};
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.contains('/gen/')) continue;
      final source = file.readAsStringSync();
      for (final m in RegExp(
        r"RepositoryException\(\s*((?:'(?:[^'\\]|\\.)*'\s*)+)",
      ).allMatches(source)) {
        final text = m
            .group(1)!
            .trim()
            .replaceAll(RegExp(r"'\s*'"), '')
            .replaceAll(RegExp(r"^'|'$"), '');
        // Interpolated ids ("No plan $id") and a build missing its
        // --dart-define are developer errors that no release reaches.
        if (text.isEmpty ||
            text.contains(r'$') ||
            text.contains('--dart-define')) {
          continue;
        }
        messages.add(text);
      }
    }
    expect(messages.length, greaterThan(20));
    allIn(messages, 'App messages');
  });

  test("every message the Worker sends a person", () {
    final messages = <String>{};
    for (final file in Directory('workers/src').listSync()) {
      if (file is! File || !file.path.endsWith('.ts')) continue;
      final source = file.readAsStringSync();
      for (final m in RegExp(
        r'HttpsError\(\s*"[a-z-]+",\s*((?:(?:"[^"]*"|`[^`]*`)\s*\+?\s*)+)',
      ).allMatches(source)) {
        final text = RegExp(
          r'"([^"]*)"|`([^`]*)`',
        ).allMatches(m.group(1)!).map((p) => p.group(1) ?? p.group(2)!).join();
        // Operator-only and interpolated messages never reach a screen as
        // written: a missing key, an FDC failure, a cooldown count.
        if (text.contains(r'${') ||
            text.contains('_KEY') ||
            text.startsWith('FDC')) {
          continue;
        }
        messages.add(text);
      }
    }
    expect(messages.length, greaterThan(30));
    allIn(messages, 'Worker messages');
  });

  test('a built plan translates whole, and English is untouched', () {
    final plan = SeedData.dietPlans.first;
    expect(ContentText.plan(plan, 'en'), same(plan));
    final ur = ContentText.plan(plan, 'ur');
    expect(ur.id, plan.id);
    expect(ur.name, isNot(plan.name));
    expect(
      ur.day.first.items.first.name,
      isNot(plan.day.first.items.first.name),
    );
    expect(ur.nutrition, plan.nutrition);
  });

  test('chips and measures keep their numbers', () {
    expect(ContentText.measure('2 roti', 'ur'), '2 روٹی');
    expect(ContentText.measure('½ cup', 'ar'), '½ كوب');
    expect(
      ContentText.chip('South Asian & Middle Eastern', 'ur'),
      'جنوبی ایشیائی اور مشرقِ وسطیٰ',
    );
    expect(ContentText.chip('Mexican & Latin', 'ar'), 'مكسيكي ولاتيني');
    expect(ContentText.chip('No dairy, gluten', 'ar'), 'بلا الألبان، الغلوتين');
    expect(ContentText.of('Not in the table', 'ur'), 'Not in the table');
  });

  test('units follow the language on screen', () {
    addTearDown(() => NutritionFormat.language = 'en');
    NutritionFormat.language = 'ur';
    expect(NutritionFormat.calories(2000), '2,000 کیلوریز');
    expect(
      NutritionFormat.macroRow(const Nutrition(protein: 30))[1],
      'پروٹین: 30 گرام',
    );
    NutritionFormat.language = 'en';
    expect(NutritionFormat.calories(2000), '2,000 kcal');
    expect(NutritionFormat.grams(30), '30g');
  });
}
