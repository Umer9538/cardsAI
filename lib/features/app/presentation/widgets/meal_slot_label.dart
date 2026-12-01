import '../../../../core/models/models.dart';
import '../../../../l10n/l10n.dart';

/// [MealSlot.label] in the reader's language.
///
/// The model's own `label` stays English — it has no `BuildContext`, and
/// reminder copy and tests read it — so screens that show a slot go through
/// this instead.
extension MealSlotLabel on MealSlot {
  String localized(AppLocalizations l10n) => switch (this) {
    MealSlot.breakfast => l10n.mealSlotBreakfast,
    MealSlot.lunch => l10n.mealSlotLunch,
    MealSlot.dinner => l10n.mealSlotDinner,
    MealSlot.snack => l10n.mealSlotSnack,
  };
}
