import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import '../models/meal.dart';
import 'glucose.dart';
import 'health_ledger.dart';
import 'health_records.dart';

/// Whether this phone can take the data at all.
enum HealthAvailability {
  ready,

  /// Android without the Health Connect app. On Android 14 and later it is
  /// part of the system and this should not happen; below that it is a Play
  /// download, and [HealthService.promptInstall] opens it.
  notInstalled,

  /// Health Connect is there but older than the client library needs.
  needsUpdate,

  /// Not iOS and not Android — every test, and the desktop targets this
  /// project does not ship.
  unsupported,
}

/// The edge of the app, where the data leaves for Apple Health or Google
/// Health Connect.
///
/// Everything that can be decided without a platform is in
/// `health_records.dart`; this half can only be proven on a device, so it is
/// kept as thin as the plugin allows. Nothing here throws: a health store that
/// cannot be written to is a feature that silently does less, never a broken
/// diary. The diary is the system of record and this is a copy of it.
abstract interface class HealthService {
  Future<HealthAvailability> availability();

  /// Whether the permissions are still granted.
  ///
  /// **Null means "cannot tell", and iOS always answers null.** HealthKit's
  /// sheet is per-nutrient — forty-odd rows, because the plugin asks for the
  /// whole nutrition family at once — so someone who grants energy and carbs
  /// but not molybdenum reads as "not permitted" while the writes that matter
  /// all succeed. Only an explicit `false` is acted on.
  Future<bool?> hasPermissions();

  /// Shows the platform's own permission sheet. False when it was refused or
  /// could not be shown.
  Future<bool> requestPermissions();

  Future<bool> write(HealthWrite write);

  /// Removes what [entry] records, so an edited diary entry can be written
  /// again without the old samples still sitting beside the new ones.
  ///
  /// Both platforms only ever let an app delete data it wrote itself, so this
  /// cannot reach a reading from a scale or another tracker.
  Future<bool> remove(HealthLedgerEntry entry);

  /// Opens the Play listing for Health Connect. Does nothing on iOS.
  Future<void> promptInstall();

  /// Asks to **read blood glucose** — the one thing this app reads, and only
  /// when someone turns on "Glucose after meals". A separate sheet from the
  /// write permissions above, so turning on the diary sync never asks for it.
  Future<bool> requestGlucose();

  /// Glucose readings between [from] and [to], in mg/dL, oldest first.
  /// Empty when there are none or reading is not permitted — iOS does not
  /// say which, by design.
  Future<List<GlucoseReading>> glucoseBetween(DateTime from, DateTime to);
}

/// A service that does nothing, successfully.
///
/// What tests get, and what a build on a platform with no health store gets.
/// It reports [HealthAvailability.unsupported], so the coordinator never calls
/// anything else on it.
class NoHealthService implements HealthService {
  const NoHealthService();

  @override
  Future<HealthAvailability> availability() async =>
      HealthAvailability.unsupported;

  @override
  Future<bool?> hasPermissions() async => false;

  @override
  Future<bool> requestPermissions() async => false;

  @override
  Future<bool> write(HealthWrite write) async => false;

  @override
  Future<bool> remove(HealthLedgerEntry entry) async => false;

  @override
  Future<void> promptInstall() async {}

  @override
  Future<bool> requestGlucose() async => false;

  @override
  Future<List<GlucoseReading>> glucoseBetween(DateTime from, DateTime to) async =>
      const [];
}

/// The real one, over the `health` plugin.
class PlatformHealthService implements HealthService {
  PlatformHealthService([Health? health]) : _health = health ?? Health();

  final Health _health;
  bool _configured = false;

  /// What permission is asked for, and nothing more.
  ///
  /// **Write only.** Reading would double the size of the permission sheet,
  /// add a Data Safety answer, and need its own case in the Play Health Apps
  /// declaration — for a feature nothing in this app currently uses. Asking
  /// for a permission you do not exercise is also the quickest way to have a
  /// health declaration rejected.
  ///
  /// `NUTRITION` is one entry on both platforms but not one permission: the
  /// plugin expands it to HealthKit's whole dietary family on iOS, and maps it
  /// to `WRITE_NUTRITION` on Health Connect. `TOTAL_CALORIES_BURNED` is
  /// Android-only because that is where a workout's energy is a second record;
  /// on HealthKit it is a field on the workout itself and asking for it would
  /// put a row on the sheet for nothing.
  static List<HealthDataType> get _types => [
        HealthDataType.NUTRITION,
        HealthDataType.WATER,
        HealthDataType.WEIGHT,
        HealthDataType.WORKOUT,
        if (Platform.isAndroid) HealthDataType.TOTAL_CALORIES_BURNED,
      ];

  static List<HealthDataAccess> get _access =>
      List.filled(_types.length, HealthDataAccess.WRITE);

  /// The six dietary samples `writeMeal` actually produces from what this app
  /// knows about a meal.
  ///
  /// Only needed on iOS, and only for deletion: HealthKit stores a meal as an
  /// `HKCorrelation` over one quantity sample per nutrient, so removing it
  /// means removing each of those types in the window. Health Connect stores
  /// the same meal as a single `NutritionRecord`, which is why Android deletes
  /// one type and iOS deletes six. **This list must match what
  /// [_writeMeal] passes** — a nutrient written and not listed here survives
  /// the delete and is then counted twice.
  static const List<HealthDataType> _mealTypes = [
    HealthDataType.DIETARY_ENERGY_CONSUMED,
    HealthDataType.DIETARY_CARBS_CONSUMED,
    HealthDataType.DIETARY_PROTEIN_CONSUMED,
    HealthDataType.DIETARY_FATS_CONSUMED,
    HealthDataType.DIETARY_FIBER,
    HealthDataType.DIETARY_SUGAR,
  ];

  Future<void> _configure() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  @override
  Future<HealthAvailability> availability() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return HealthAvailability.unsupported;
    }
    try {
      await _configure();
      if (Platform.isIOS) return HealthAvailability.ready;
      return switch (await _health.getHealthConnectSdkStatus()) {
        HealthConnectSdkStatus.sdkAvailable => HealthAvailability.ready,
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
          HealthAvailability.needsUpdate,
        _ => HealthAvailability.notInstalled,
      };
    } catch (error) {
      debugPrint('health: availability failed — $error');
      return HealthAvailability.unsupported;
    }
  }

  @override
  Future<bool?> hasPermissions() async {
    // See the interface: HealthKit's answer is all-or-nothing across forty
    // nutrient types, so it is not usable as "is this feature working".
    if (Platform.isIOS) return null;
    try {
      await _configure();
      return await _health.hasPermissions(_types, permissions: _access);
    } catch (error) {
      debugPrint('health: hasPermissions failed — $error');
      return null;
    }
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      await _configure();
      return await _health.requestAuthorization(_types, permissions: _access);
    } catch (error) {
      debugPrint('health: requestAuthorization failed — $error');
      return false;
    }
  }

  @override
  Future<bool> write(HealthWrite write) async {
    try {
      await _configure();
      return switch (write) {
        MealWrite() => await _writeMeal(write),
        WaterWrite() => await _health.writeHealthData(
            value: write.ml / 1000,
            type: HealthDataType.WATER,
            startTime: write.start,
            endTime: write.end,
            clientRecordId: write.sourceId,
            clientRecordVersion: _version(),
            recordingMethod: RecordingMethod.manual,
          ),
        WeightWrite() => await _health.writeHealthData(
            value: write.kg,
            type: HealthDataType.WEIGHT,
            startTime: write.start,
            endTime: write.end,
            clientRecordId: write.sourceId,
            clientRecordVersion: _version(),
            recordingMethod: RecordingMethod.manual,
          ),
        WorkoutWrite() => await _health.writeWorkoutData(
            activityType: _activityType(write.kind),
            start: write.start,
            end: write.end,
            totalEnergyBurned: write.kcal > 0 ? write.kcal : null,
            title: write.title,
            recordingMethod: RecordingMethod.manual,
          ),
      };
    } catch (error) {
      // Includes the plugin's own `UnsupportedError` when Health Connect has
      // been uninstalled since the switch was turned on. Nothing to do about
      // it here: the diary already has the entry, and the next reconcile will
      // try again once the store is back.
      debugPrint('health: write failed — $error');
      return false;
    }
  }

  Future<bool> _writeMeal(MealWrite write) => _health.writeMeal(
        mealType: switch (write.slot) {
          MealSlot.breakfast => MealType.BREAKFAST,
          MealSlot.lunch => MealType.LUNCH,
          MealSlot.dinner => MealType.DINNER,
          MealSlot.snack => MealType.SNACK,
        },
        startTime: write.start,
        endTime: write.end,
        name: write.name,
        caloriesConsumed: write.calories,
        carbohydrates: write.carbs,
        protein: write.protein,
        fatTotal: write.fat,
        fiber: write.fiber,
        sugar: write.sugar,
        clientRecordId: write.sourceId,
        clientRecordVersion: _version(),
        // Manual, not automatic: a person photographed this and accepted the
        // estimate. Health Connect shows the distinction, and claiming a
        // device measured it would be a lie about where the number came from.
        recordingMethod: RecordingMethod.manual,
      );

  /// Health Connect keeps the **higher** version when two records share a
  /// `clientRecordId`, which is how a corrected meal replaces the original
  /// rather than joining it. Wall-clock milliseconds are monotonic enough for
  /// that: a rewrite always happens after the write it replaces.
  ///
  /// iOS has no equivalent and the plugin drops the field, so there the ledger
  /// in `health_sync.dart` does this job by deleting first.
  static double _version() =>
      DateTime.now().millisecondsSinceEpoch.toDouble();

  @override
  Future<bool> remove(HealthLedgerEntry entry) async {
    final start = DateTime.fromMillisecondsSinceEpoch(entry.startMs);
    final end = DateTime.fromMillisecondsSinceEpoch(entry.endMs);
    final types = switch (entry.kind) {
      HealthKind.meal => Platform.isIOS
          ? _mealTypes
          : const [HealthDataType.NUTRITION],
      HealthKind.water => const [HealthDataType.WATER],
      HealthKind.weight => const [HealthDataType.WEIGHT],
      HealthKind.workout => [
          HealthDataType.WORKOUT,
          // The energy is a separate record on Health Connect, so deleting
          // only the session would leave the calories behind.
          if (Platform.isAndroid) HealthDataType.TOTAL_CALORIES_BURNED,
        ],
    };

    var ok = true;
    for (final type in types) {
      try {
        await _configure();
        final deleted = await _health.delete(
          type: type,
          startTime: start,
          endTime: end,
        );
        ok = ok && deleted;
      } catch (error) {
        debugPrint('health: delete of $type failed — $error');
        ok = false;
      }
    }
    return ok;
  }

  @override
  Future<void> promptInstall() async {
    try {
      await _health.installHealthConnect();
    } catch (error) {
      debugPrint('health: installHealthConnect failed — $error');
    }
  }

  /// The plugin's names are **not the same on both platforms**, and
  /// `writeWorkoutData` throws `HealthException` when handed the other one.
  /// Strength training is the one that differs; the rest are shared, and
  /// `health_records_test.dart` holds the list of activities this has to
  /// cover.
  static HealthWorkoutActivityType _activityType(WorkoutKind kind) =>
      switch (kind) {
        WorkoutKind.walking => HealthWorkoutActivityType.WALKING,
        WorkoutKind.running => HealthWorkoutActivityType.RUNNING,
        WorkoutKind.cycling => HealthWorkoutActivityType.BIKING,
        WorkoutKind.strength => Platform.isIOS
            ? HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING
            : HealthWorkoutActivityType.STRENGTH_TRAINING,
        WorkoutKind.swimming => HealthWorkoutActivityType.SWIMMING_POOL,
        WorkoutKind.football => HealthWorkoutActivityType.SOCCER,
        WorkoutKind.cricket => HealthWorkoutActivityType.CRICKET,
        WorkoutKind.yoga => HealthWorkoutActivityType.YOGA,
        // Neither store has a name for housework, so it is filed as other
        // rather than as the nearest sport. "Other, 40 min, 160 kcal" is true;
        // "elliptical" would not be.
        WorkoutKind.housework => HealthWorkoutActivityType.OTHER,
        WorkoutKind.other => HealthWorkoutActivityType.OTHER,
      };

  @override
  Future<bool> requestGlucose() async {
    try {
      await _configure();
      return await _health.requestAuthorization(
        const [HealthDataType.BLOOD_GLUCOSE],
        permissions: const [HealthDataAccess.READ],
      );
    } catch (error) {
      debugPrint('health: glucose authorization failed — $error');
      return false;
    }
  }

  @override
  Future<List<GlucoseReading>> glucoseBetween(DateTime from, DateTime to) async {
    try {
      await _configure();
      final points = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.BLOOD_GLUCOSE],
        preferredUnits: const {
          HealthDataType.BLOOD_GLUCOSE: HealthDataUnit.MILLIGRAM_PER_DECILITER,
        },
        startTime: from,
        endTime: to,
      );
      final readings = <GlucoseReading>[
        for (final p in points)
          if (p.value case NumericHealthValue(:final numericValue))
            GlucoseReading(
              p.dateFrom,
              p.unit == HealthDataUnit.MILLIMOLES_PER_LITER
                  ? numericValue * 18.0182
                  : numericValue.toDouble(),
            ),
      ]..sort((a, b) => a.at.compareTo(b.at));
      return readings;
    } catch (error) {
      debugPrint('health: glucose read failed — $error');
      return const [];
    }
  }
}
