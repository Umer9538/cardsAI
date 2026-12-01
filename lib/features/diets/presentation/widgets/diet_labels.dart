import '../../../../core/models/models.dart';
import '../../../../core/nutrition/dish_taxonomy.dart';
import '../../../../core/nutrition/plan_purpose.dart';
import '../../../../l10n/l10n.dart';

/// The taste quiz's and plan screens' enum labels in the reader's language.
///
/// The enums themselves keep their English `label`: those are what the
/// server, `TasteProfile.summary` and a stored plan's `builtFor` carry, so
/// translating them would change data rather than display. These are for
/// drawing only.
abstract final class DietLabels {
  static String avoidance(AppLocalizations l10n, Avoidance a) => switch (a) {
    Avoidance.beef => l10n.tasteAvoidBeef,
    Avoidance.pork => l10n.tasteAvoidPork,
    Avoidance.dairy => l10n.tasteAvoidDairy,
    Avoidance.gluten => l10n.tasteAvoidGluten,
    Avoidance.nuts => l10n.tasteAvoidNuts,
    Avoidance.eggs => l10n.tasteAvoidEggs,
    Avoidance.seafood => l10n.tasteAvoidSeafood,
  };

  static String cookTime(AppLocalizations l10n, CookTime t) => switch (t) {
    CookTime.under15 => l10n.tasteCookUnder15,
    CookTime.upTo30 => l10n.tasteCookUpTo30,
    CookTime.likesCooking => l10n.tasteCookLikes,
    CookTime.eatingOut => l10n.tasteCookEatingOut,
  };

  static String cookTimeDetail(AppLocalizations l10n, CookTime t) =>
      switch (t) {
        CookTime.under15 => l10n.tasteCookUnder15Detail,
        CookTime.upTo30 => l10n.tasteCookUpTo30Detail,
        CookTime.likesCooking => l10n.tasteCookLikesDetail,
        CookTime.eatingOut => l10n.tasteCookEatingOutDetail,
      };

  static String cuisine(AppLocalizations l10n, Cuisine c) => switch (c) {
    Cuisine.southAsian => l10n.tasteCuisineSouthAsian,
    Cuisine.mediterranean => l10n.tasteCuisineMediterranean,
    Cuisine.eastAsian => l10n.tasteCuisineEastAsian,
    Cuisine.western => l10n.tasteCuisineWestern,
    Cuisine.latin => l10n.tasteCuisineLatin,
    Cuisine.middleEastern => l10n.tasteCuisineMiddleEastern,
  };

  /// The "neither" button on a this-or-that pair.
  static String neither(AppLocalizations l10n, TasteAxis axis) =>
      axis.neither == null ? l10n.tasteEitherWay : l10n.tasteSkipBreakfast;

  static String purpose(AppLocalizations l10n, PlanPurpose p) => switch (p) {
    PlanPurpose.muscle => l10n.tastePurposeMuscle,
    PlanPurpose.loss => l10n.tastePurposeLoss,
    PlanPurpose.gain => l10n.tastePurposeGain,
    PlanPurpose.eatBetter => l10n.tastePurposeEatBetter,
    PlanPurpose.maintenance => l10n.tastePurposeMaintenance,
  };

  static String slot(AppLocalizations l10n, MealSlot s) => switch (s) {
    MealSlot.breakfast => l10n.dietSlotBreakfast,
    MealSlot.lunch => l10n.dietSlotLunch,
    MealSlot.dinner => l10n.dietSlotDinner,
    MealSlot.snack => l10n.dietSlotSnack,
  };
}
