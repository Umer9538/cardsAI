import 'package:carbsai/core/app_config.dart';
import 'package:carbsai/core/health/health_ledger.dart';
import 'package:carbsai/core/health/health_records.dart';
import 'package:carbsai/core/health/health_service.dart';
import 'package:carbsai/core/health/health_sync.dart';
import 'package:carbsai/core/models/activity_entry.dart';
import 'package:carbsai/core/models/food_item.dart';
import 'package:carbsai/core/models/meal.dart';
import 'package:carbsai/core/models/nutrition.dart';
import 'package:carbsai/core/providers/providers.dart';
import 'package:carbsai/data/local/json_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_health_service.dart';

/// The reconcile, and the one thing it must never do: write the same meal
/// twice.
///
/// Health Connect de-duplicates on `clientRecordId`, so on Android this is
/// belt and braces. **HealthKit has no such key**, so on iPhone the ledger
/// these tests exercise is the only thing between a corrected portion and a
/// day that reads 4,000 kcal in Apple Health — an app the person trusts more
/// than this one, with nothing on screen to say where the number came from.
void main() {
  late FakeHealthService health;
  late ProviderContainer container;
  late JsonStore store;
  late HealthSync sync;

  Future<void> boot() async {
    // Empty rather than absent: null means "seed me", and the seeded demo
    // diary would be written to the health store along with everything else.
    SharedPreferences.setMockInitialValues(<String, Object>{
      StoreKeys.meals: '[]',
      StoreKeys.water: '[]',
      StoreKeys.weights: '[]',
      StoreKeys.activity: '[]',
    });
    store = await JsonStore.open();
    health = FakeHealthService();
    container = ProviderContainer(
      overrides: [
        jsonStoreProvider.overrideWithValue(store),
        backendProvider.overrideWithValue(AppBackend.local),
        healthServiceProvider.overrideWithValue(health),
      ],
    );
    addTearDown(container.dispose);
    sync = container.read(healthSyncProvider);
  }

  Meal mealAt(DateTime at, {String id = 'm1', double calories = 520}) => Meal(
        id: id,
        eatenAt: at,
        items: [
          FoodItem(
            id: 'f1',
            name: 'Chicken rice',
            nutrition: Nutrition(
              calories: calories,
              protein: 38,
              carbs: 54,
              fat: 12,
            ),
          ),
        ],
      );

  /// A time today, so it falls inside the reconcile window whatever the hour
  /// the suite happens to run at.
  DateTime today([int hour = 13]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour);
  }

  setUp(boot);

  group('the switch', () {
    test('off means nothing is written at all', () async {
      await container.read(diaryRepositoryProvider).addMeal(mealAt(today()));
      await sync.reconcile();
      expect(health.records, isEmpty);
      expect(sync.isEnabled, isFalse);
    });

    test('turning it on asks, then backfills what is already logged',
        () async {
      await container.read(diaryRepositoryProvider).addMeal(mealAt(today()));

      expect(await sync.setEnabled(enabled: true), isTrue);
      expect(health.permissionRequests, 1);
      expect(health.of(HealthKind.meal), hasLength(1));
    });

    test('a refusal leaves the switch off rather than claiming it is on',
        () async {
      health.grant = false;
      expect(await sync.setEnabled(enabled: true), isFalse);
      expect(sync.isEnabled, isFalse);
      expect(health.records, isEmpty);
    });

    test('no health store on the phone means the switch cannot be turned on',
        () async {
      health.available = HealthAvailability.notInstalled;
      expect(await sync.setEnabled(enabled: true), isFalse);
      // And the sheet was never shown, because there is nothing to show it.
      expect(health.permissionRequests, 0);
    });

    test('turning it off leaves what is already in the health store', () async {
      await container.read(diaryRepositoryProvider).addMeal(mealAt(today()));
      await sync.setEnabled(enabled: true);
      expect(health.of(HealthKind.meal), hasLength(1));

      await sync.setEnabled(enabled: false);
      // Deliberate: those samples are the person's, in their health app. The
      // settings copy promises exactly this.
      expect(health.of(HealthKind.meal), hasLength(1));
      expect(sync.isEnabled, isFalse);
    });

    test('a revoked permission turns the switch off', () async {
      await sync.setEnabled(enabled: true);
      health.permissions = false;
      await sync.refresh();
      expect(sync.isEnabled, isFalse);
    });

    test('an iPhone, which cannot answer, is left alone', () async {
      await sync.setEnabled(enabled: true);
      // `null` is what HealthKit's all-or-nothing answer amounts to. Acting on
      // it would switch the feature off for everyone on iOS who declined one
      // nutrient out of forty.
      health.permissions = null;
      await sync.refresh();
      expect(sync.isEnabled, isTrue);
    });
  });

  group('the reconcile is a diff, not an append', () {
    test('running it again writes nothing more', () async {
      await container.read(diaryRepositoryProvider).addMeal(mealAt(today()));
      await sync.setEnabled(enabled: true);

      await sync.reconcile();
      await sync.reconcile();
      expect(health.of(HealthKind.meal), hasLength(1));
    });

    test('a restart does not write the same day again', () async {
      await container.read(diaryRepositoryProvider).addMeal(mealAt(today()));
      await sync.setEnabled(enabled: true);
      expect(health.of(HealthKind.meal), hasLength(1));

      // A fresh container over the same preferences, which is what a cold
      // start is. The ledger lives in the store, so it survives.
      final restarted = ProviderContainer(
        overrides: [
          jsonStoreProvider.overrideWithValue(await JsonStore.open()),
          backendProvider.overrideWithValue(AppBackend.local),
          healthServiceProvider.overrideWithValue(health),
        ],
      );
      addTearDown(restarted.dispose);
      await restarted.read(healthSyncProvider).refresh();

      expect(health.of(HealthKind.meal), hasLength(1));
    });

    test('a corrected meal replaces its record instead of joining it',
        () async {
      final diary = container.read(diaryRepositoryProvider);
      final meal = mealAt(today());
      await diary.addMeal(meal);
      await sync.setEnabled(enabled: true);
      health.calls.clear();

      // The correction path: `ItemEditSheet` writing a fixed portion back.
      await diary.updateMeal(
        meal.copyWith(
          items: [meal.items.first.copyWith(
            nutrition: const Nutrition(
              calories: 320,
              protein: 24,
              carbs: 30,
              fat: 8,
            ),
          )],
        ),
      );
      await sync.reconcile();

      final records = health.of(HealthKind.meal).toList();
      expect(records, hasLength(1), reason: 'the old samples were not removed');
      expect((records.single as MealWrite).calories, 320);
      // Order matters and is the whole point: HealthKit has no upsert, so a
      // write that lands before the delete leaves two meals, and the delete
      // that follows then takes *both* out.
      expect(health.calls, ['remove meal ${meal.eatenAt.millisecondsSinceEpoch}',
          'write ${meal.id}']);
    });

    test('a meal deleted from the diary comes out of the health store',
        () async {
      final diary = container.read(diaryRepositoryProvider);
      final meal = mealAt(today());
      await diary.addMeal(meal);
      await sync.setEnabled(enabled: true);
      expect(health.of(HealthKind.meal), hasLength(1));

      await diary.deleteMeal(meal.id);
      await sync.reconcile();
      expect(health.of(HealthKind.meal), isEmpty);
    });

    test('a failed delete does not write on top of the old record', () async {
      final diary = container.read(diaryRepositoryProvider);
      final meal = mealAt(today());
      await diary.addMeal(meal);
      await sync.setEnabled(enabled: true);

      health.removeSucceeds = false;
      await diary.updateMeal(
        meal.copyWith(items: [
          meal.items.first.copyWith(
            nutrition: const Nutrition(calories: 999),
          ),
        ]),
      );
      await sync.reconcile();

      // Still the original figure, and still exactly one of it. A stale number
      // is the better of the two wrong answers — the other one is two meals.
      final records = health.of(HealthKind.meal).toList();
      expect(records, hasLength(1));
      expect((records.single as MealWrite).calories, 520);

      // And it heals on the next pass once the delete works again.
      health.removeSucceeds = true;
      await sync.reconcile();
      final healed = health.of(HealthKind.meal).toList();
      expect(healed, hasLength(1));
      expect((healed.single as MealWrite).calories, 999);
    });

    test('a write that failed is retried rather than recorded as done',
        () async {
      await container.read(diaryRepositoryProvider).addMeal(mealAt(today()));
      health.writeSucceeds = false;
      await sync.setEnabled(enabled: true);
      expect(health.records, isEmpty);

      health.writeSucceeds = true;
      await sync.reconcile();
      expect(health.of(HealthKind.meal), hasLength(1));
    });
  });

  group('everything the diary holds', () {
    test('water, weight and exercise all reach the store', () async {
      await container.read(waterRepositoryProvider).log(500, at: today(9));
      await container.read(weightRepositoryProvider).log(74.2, at: today(7));
      await container.read(activityRepositoryProvider).log(
            ActivityEntry(
              id: 'a1',
              at: today(18),
              name: 'Running',
              minutes: 32,
              kcal: 410,
            ),
          );

      await sync.setEnabled(enabled: true);

      expect(health.of(HealthKind.water), hasLength(1));
      expect(health.of(HealthKind.weight), hasLength(1));
      expect(health.of(HealthKind.workout), hasLength(1));
      expect((health.of(HealthKind.weight).single as WeightWrite).kg, 74.2);
      expect(
        (health.of(HealthKind.workout).single as WorkoutWrite).kind,
        WorkoutKind.running,
      );
    });

    test('an entry dated later today reaches the store before the clock does',
        () async {
      // The pass used to end its window at `DateTime.now()`, which made it
      // depend on the hour it ran at: the two tests around this one log at
      // 18:00 and passed only in the evening. Nothing in the app can date an
      // entry forward — every log site stamps `DateTime.now()` — so no user
      // ever lost anything to it. It is pinned because day-end is not an
      // obvious bound, and tidying it back to `now` breaks a suite that then
      // only fails before dark, which is the worst way for a test to fail.
      await container.read(waterRepositoryProvider).log(250, at: today(23));
      await container.read(activityRepositoryProvider).log(
            ActivityEntry(
              id: 'late',
              at: today(23),
              name: 'Walking',
              minutes: 20,
              kcal: 80,
            ),
          );

      await sync.setEnabled(enabled: true);

      expect(health.of(HealthKind.water), hasLength(1));
      expect(health.of(HealthKind.workout), hasLength(1));
    });

    test('editing one bout does not quietly delete the one it overlaps',
        () async {
      // Neither store deletes by id — the delete is by type and time range —
      // so rewriting a walk that ran 18:00–18:40 also takes out a gym session
      // that started at 18:20. The ledger has to forget what the window took
      // with it, or that session is gone from the person's health app while
      // the ledger insists it is still there, and nothing ever puts it back.
      // Removing that eviction is what fails this test.
      final activity = container.read(activityRepositoryProvider);
      final walk = ActivityEntry(
        id: 'walk',
        at: today(18),
        name: 'Walking',
        minutes: 40,
        kcal: 150,
      );
      await activity.log(walk);
      await activity.log(
        ActivityEntry(
          id: 'gym',
          at: today(18).add(const Duration(minutes: 20)),
          name: 'Gym / weights',
          minutes: 45,
          kcal: 300,
        ),
      );
      await sync.setEnabled(enabled: true);
      expect(health.of(HealthKind.workout), hasLength(2));

      await activity.log(walk.copyWith(minutes: 50, kcal: 190));
      await sync.reconcile();

      final workouts = health.of(HealthKind.workout).cast<WorkoutWrite>();
      expect(workouts, hasLength(2), reason: 'the gym session was collateral');
      expect(
        workouts.map((w) => w.kind),
        containsAll([WorkoutKind.walking, WorkoutKind.strength]),
      );
      expect(
        workouts.firstWhere((w) => w.kind == WorkoutKind.walking).kcal,
        190,
      );
    });

    test('an undone glass of water is removed again', () async {
      final water = container.read(waterRepositoryProvider);
      await water.log(500, at: today(9));
      await sync.setEnabled(enabled: true);
      expect(health.of(HealthKind.water), hasLength(1));

      await water.removeLast(today());
      await sync.reconcile();
      expect(health.of(HealthKind.water), isEmpty);
    });
  });

  test('a backfill queued behind a running pass still happens', () async {
    // The bug this is here for: `setEnabled` asks for the thirty-day window,
    // and if a routine two-day pass happens to be in flight at that moment,
    // a naive "run it again" flag would repeat the two-day window and the
    // backfill would never run. The switch goes on, the health app stays
    // empty, and it reads as broken.
    final diary = container.read(diaryRepositoryProvider);
    await diary.addMeal(mealAt(today()));
    await diary.addMeal(
      mealAt(
        today().subtract(const Duration(days: 10)),
        id: 'old',
        calories: 300,
      ),
    );

    await sync.setEnabled(enabled: true);
    expect(health.of(HealthKind.meal), hasLength(2),
        reason: 'the ten-day-old meal is inside the backfill window');
  });

  test('overlapping passes coalesce instead of stacking', () async {
    await container.read(diaryRepositoryProvider).addMeal(mealAt(today()));
    await sync.setEnabled(enabled: true);
    health.calls.clear();

    // Three glasses logged in a row is three reconcile calls, and they must
    // not become three passes over the same two days.
    await Future.wait([
      sync.reconcile(),
      sync.reconcile(),
      sync.reconcile(),
    ]);
    expect(health.of(HealthKind.meal), hasLength(1));
  });
}
