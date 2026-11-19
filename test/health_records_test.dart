import 'package:carbsai/core/health/health_records.dart';
import 'package:carbsai/core/models/activity_entry.dart';
import 'package:carbsai/core/models/food_item.dart';
import 'package:carbsai/core/models/meal.dart';
import 'package:carbsai/core/models/nutrition.dart';
import 'package:carbsai/core/models/water_entry.dart';
import 'package:carbsai/core/models/weight_entry.dart';
import 'package:flutter_test/flutter_test.dart';

/// The half of the health feature that can be decided exactly.
///
/// A wrong number here is a wrong number in somebody's Apple Health, read by
/// people who never installed this app and have no way of knowing where it
/// came from — so this is the layer that gets the exact tests, the same way
/// `TargetCalculator` does.
void main() {
  Meal mealOf(Nutrition n, {DateTime? at, String? title}) => Meal(
        id: 'meal-1',
        eatenAt: at ?? DateTime(2026, 11, 19, 13, 30),
        title: title,
        items: [
          FoodItem(id: 'f1', name: 'Chicken rice', nutrition: n),
        ],
      );

  const full = Nutrition(
    calories: 520,
    protein: 38,
    carbs: 54,
    fat: 12,
    fiber: 4,
    sugar: 6,
  );

  group('what is worth writing', () {
    test('a meal that adds up to nothing writes nothing', () {
      expect(HealthRecords.forMeal(mealOf(Nutrition.zero)), isNull);
      expect(
        HealthRecords.forMeal(
          Meal(id: 'x', eatenAt: DateTime(2026, 11, 19), items: const []),
        ),
        isNull,
      );
    });

    test('a real meal carries every figure the schema produces', () {
      final write = HealthRecords.forMeal(mealOf(full))!;
      expect(write.calories, 520);
      expect(write.protein, 38);
      expect(write.carbs, 54);
      expect(write.fat, 12);
      // Fibre and sugar are carried through every edit untouched elsewhere in
      // the app; dropping them here would be the one place they vanish.
      expect(write.fiber, 4);
      expect(write.sugar, 6);
      expect(write.slot, MealSlot.lunch);
      // An instant, not a span: both stores treat a dietary sample that way.
      expect(write.start, write.end);
    });

    test('water and weight refuse a non-positive reading', () {
      expect(
        HealthRecords.forWater(
          WaterEntry(id: 'w', at: DateTime(2026, 11, 19), ml: 0),
        ),
        isNull,
      );
      expect(
        HealthRecords.forWeight(
          WeightEntry(id: 'k', at: DateTime(2026, 11, 19), kg: 0),
        ),
        isNull,
      );
    });

    test('a bout runs for its minutes, and a zero-minute one is not a bout',
        () {
      final at = DateTime(2026, 11, 19, 7);
      final write = HealthRecords.forActivity(
        ActivityEntry(id: 'a', at: at, name: 'Running', minutes: 32, kcal: 410),
      )!;
      expect(write.start, at);
      expect(write.end, at.add(const Duration(minutes: 32)));
      expect(write.kcal, 410);

      expect(
        HealthRecords.forActivity(
          ActivityEntry(id: 'a', at: at, name: 'Running', minutes: 0, kcal: 0),
        ),
        isNull,
      );
    });
  });

  group('the fingerprint decides whether a record is rewritten', () {
    test('a portion halved and doubled is not a change', () {
      // `Nutrition * factor` is floating point, so half-then-double returns a
      // number that differs from the original in the last few bits. Reading
      // that as an edit would delete and rewrite the meal in somebody's health
      // app for nothing, every single reconcile.
      final once = HealthRecords.forMeal(mealOf(full))!;
      final again = HealthRecords.forMeal(mealOf(full * 0.5 * 2))!;
      expect(again.fingerprint, once.fingerprint);
    });

    test('a corrected figure, a moved time and a new title are all changes',
        () {
      final base = HealthRecords.forMeal(mealOf(full))!;
      expect(
        HealthRecords.forMeal(mealOf(full.copyWith(calories: 460)))!
            .fingerprint,
        isNot(base.fingerprint),
      );
      expect(
        HealthRecords.forMeal(
          mealOf(full, at: DateTime(2026, 11, 19, 14, 30)),
        )!.fingerprint,
        isNot(base.fingerprint),
      );
      // The title is metadata on the HealthKit sample, so it has to move it.
      expect(
        HealthRecords.forMeal(mealOf(full, title: 'Lunch at Nadia’s'))!
            .fingerprint,
        isNot(base.fingerprint),
      );
    });

    test('a photo attached after the fact is not a change', () {
      // The photo never reaches the health store, so a fingerprint that moved
      // with it would rewrite the meal the moment the R2 upload came back —
      // which happens *after* every scanned meal is logged.
      final before = mealOf(full);
      final after = before.copyWith(photoPath: 'https://example/pic.jpg');
      expect(
        HealthRecords.forMeal(after)!.fingerprint,
        HealthRecords.forMeal(before)!.fingerprint,
      );
    });
  });

  group('workout kinds', () {
    test('every activity the sheet offers has a workout of its own', () {
      // The failure this catches is silent: an unmapped name falls through to
      // `other`, so adding "Badminton" to the catalogue would quietly file
      // every badminton session as "Other" in Apple Health. Both stores know
      // the sports below, and `PlatformHealthService._activityType` is what
      // turns these into the per-platform spelling.
      final mapped = <WorkoutKind>{};
      for (final kind in ActivityCatalogue.kinds) {
        final workout = HealthRecords.workoutKindFor(kind.name);
        if (kind.name == 'Other' || kind.name == 'Housework') {
          expect(workout,
              anyOf(WorkoutKind.other, WorkoutKind.housework),
              reason: '${kind.name} has no equivalent in either store');
          continue;
        }
        expect(
          workout,
          isNot(WorkoutKind.other),
          reason: '${kind.name} is not mapped to a workout type',
        );
        expect(mapped.add(workout), isTrue,
            reason: '${kind.name} shares a workout type with another activity');
      }
    });

    test('a name typed by hand is "other", not a guess', () {
      expect(HealthRecords.workoutKindFor('Padel with Bilal'),
          WorkoutKind.other);
      expect(HealthRecords.workoutKindFor(''), WorkoutKind.other);
    });
  });

  test('the routine pass is much cheaper than the backfill', () {
    // The reconcile runs on every resume and the backfill runs once. If these
    // ever met, every resume would read thirty days of diary — up to ninety
    // Firestore reads against a 50,000-a-day tier shared with every screen.
    expect(HealthWindows.reconcile, lessThan(HealthWindows.backfill));
    expect(HealthWindows.reconcile.inDays, lessThanOrEqualTo(2));
  });
}
