import 'package:flutter/widgets.dart';

import '../core/models/models.dart';
import 'content_table.dart';

/// The app's own content in the reader's language: the diet catalogue, the
/// taste quiz's dishes, activities, home measures and every message a
/// repository or the Worker can raise.
///
/// The strings in `lib/l10n/parts/` are the interface; these are data. Data
/// keeps its English — it is what the server validates, what `_featuredPlan`
/// matches on and what is stored — and is translated only where it is drawn.
/// A string with no row comes back as it was, so a model-written plan or a
/// server message added later shows in English rather than not at all.
abstract final class ContentText {
  /// [english] in [language] (`en`, `ur`, `ar`).
  static String of(String english, String language) {
    final column = switch (language) {
      'ur' => 0,
      'ar' => 1,
      _ => -1,
    };
    if (column < 0) return english;
    return contentTable[english]?[column] ?? english;
  }

  /// A "Built for you" chip, which `TasteProfile.summary` composes:
  /// "South Asian & Middle Eastern", "No dairy, gluten", "Under 15 min".
  static String chip(String chip, String language) {
    if (language == 'en') return chip;
    if (contentTable.containsKey(chip)) return of(chip, language);
    final and = language == 'ar' ? ' و' : ' اور ';
    final comma = language == 'ar' ? '، ' : '، ';
    if (chip.startsWith('No ')) {
      final words = chip.substring(3).split(', ').map((w) => of(w, language));
      return '${language == 'ar' ? 'بلا ' : 'بغیر '}${words.join(comma)}';
    }
    if (chip.contains(' & ')) {
      return chip.split(' & ').map((p) => of(p, language)).join(and);
    }
    return of(chip, language);
  }

  /// A home measure's label, "2 rotis": the count stays, the unit translates.
  static String measure(String label, String language) {
    final space = label.indexOf(' ');
    if (language == 'en' || space < 0) return label;
    return '${label.substring(0, space)} '
        '${of(label.substring(space + 1), language)}';
  }

  /// The language the app is drawing in, set with [NutritionFormat.language]
  /// when the locale loads. For code with no `BuildContext` — the scan
  /// repository, which asks the model to name foods in it.
  static String language = 'en';

  /// A food's name for a reader of [language]: its own local name when the
  /// source gave one (the scan model, the Gulf tables), else a catalogue
  /// translation, else the English.
  static String food(FoodItem food, String language) {
    final own = food.displayName(language);
    return own != food.name ? own : of(food.name, language);
  }

  /// A food's portion for a reader of [language].
  static String portion(FoodItem food, String language) =>
      food.displayPortion(language) ??
      measure(food.portionDescription, language);

  /// A logged meal's name as [Meal.name] composes it, in [language].
  static String meal(Meal meal, String language) {
    final title = meal.title;
    if (title != null && title.isNotEmpty) return of(title, language);
    if (meal.items.isEmpty) return meal.name;
    final first = food(meal.items.first, language);
    return meal.items.length == 1 ? first : '$first +${meal.items.length - 1}';
  }

  /// [plan] with every word on it in [language], for drawing.
  ///
  /// Food names in the day translate too — this catalogue is ours, not a
  /// model's — so "Log this meal" writes what the person read.
  static DietPlan plan(DietPlan plan, String language) {
    if (language == 'en') return plan;
    String t(String s) => of(s, language);
    return plan.copyWith(
      name: t(plan.name),
      description: t(plan.description),
      goal: t(plan.goal),
      eat: [for (final e in plan.eat) t(e)],
      limit: [for (final l in plan.limit) t(l)],
      builtFor: [for (final c in plan.builtFor) chip(c, language)],
      day: [
        for (final meal in plan.day)
          PlannedMeal(
            slot: meal.slot,
            title: t(meal.title),
            items: [
              for (final item in meal.items) item.copyWith(name: t(item.name)),
            ],
          ),
      ],
    );
  }
}

extension ContentContext on BuildContext {
  /// The language this context reads in, `en` where there is none.
  String get languageCode =>
      Localizations.maybeLocaleOf(this)?.languageCode ?? 'en';

  /// [english] in this context's language. See [ContentText].
  String content(String english) => ContentText.of(english, languageCode);

  /// [food]'s name in this context's language. See [ContentText.food].
  String foodName(FoodItem food) => ContentText.food(food, languageCode);
}
