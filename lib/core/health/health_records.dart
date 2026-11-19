/// What this app puts into Apple Health and Google Health Connect, as plain
/// values with no plugin types in sight.
///
/// The split is the same one [ReminderSchedule] makes against
/// `ReminderService`: everything that can be decided exactly lives here and is
/// unit-tested, and the half that ends at a platform channel lives in
/// `health_service.dart`. A mapping bug in here is a wrong number in somebody
/// else's health app, which is about the worst place this app can be wrong —
/// it is read by people who did not install us, and nothing on the screen says
/// where it came from.
///
/// **Write only, deliberately.** Reading steps or heart rate is a separate
/// feature with its own permissions, its own disclosure and its own privacy
/// answer; this is the half that makes the diary visible everywhere else,
/// which is what a watch, a ring or a second tracker actually reads.
library;

import 'package:flutter/foundation.dart';

import '../models/activity_entry.dart';
import '../models/meal.dart';
import '../models/water_entry.dart';
import '../models/weight_entry.dart';

/// The platform-neutral name for a bout of exercise.
///
/// Our own enum rather than the plugin's, because the plugin's names are not
/// the same on both platforms — strength training is
/// `TRADITIONAL_STRENGTH_TRAINING` on HealthKit and `STRENGTH_TRAINING` on
/// Health Connect, and `writeWorkoutData` **throws** when handed the other
/// platform's spelling. Translating once, in the service, keeps that fork in
/// one place instead of at every call site.
enum WorkoutKind {
  walking,
  running,
  cycling,
  strength,
  swimming,
  football,
  cricket,
  yoga,
  housework,
  other,
}

/// One thing to write, and everything needed to write, re-write or remove it.
sealed class HealthWrite {
  const HealthWrite({
    required this.sourceId,
    required this.start,
    required this.end,
    required this.fingerprint,
  });

  /// The diary entry's own id. It becomes Health Connect's `clientRecordId`,
  /// which makes a second write of the same entry an **update** rather than a
  /// duplicate.
  ///
  /// HealthKit has no equivalent and the plugin drops the field on iOS, so on
  /// iPhone the ledger in `health_sync.dart` is the only thing standing
  /// between an edited meal and double calories in Apple Health. That
  /// asymmetry is the single most important fact about this feature.
  final String sourceId;

  final DateTime start;
  final DateTime end;

  /// Everything that reaches the health store, in one string.
  ///
  /// The ledger compares it to decide between "already written, skip" and
  /// "changed, delete then write again". It covers the figures and the time
  /// and nothing else: re-titling a meal rewrites it because the title is
  /// metadata on the sample, but attaching a photo does not, because no part
  /// of a photo is ever written.
  final String fingerprint;
}

/// A logged meal, as one correlated food record.
final class MealWrite extends HealthWrite {
  const MealWrite({
    required super.sourceId,
    required super.start,
    required super.end,
    required super.fingerprint,
    required this.name,
    required this.slot,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.sugar,
  });

  final String name;
  final MealSlot slot;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;
}

/// A drink. Stored here in millilitres like everything else in this app; the
/// service converts, because the plugin's unit for water is litres.
final class WaterWrite extends HealthWrite {
  const WaterWrite({
    required super.sourceId,
    required super.start,
    required super.end,
    required super.fingerprint,
    required this.ml,
  });

  final double ml;
}

final class WeightWrite extends HealthWrite {
  const WeightWrite({
    required super.sourceId,
    required super.start,
    required super.end,
    required super.fingerprint,
    required this.kg,
  });

  final double kg;
}

/// A bout of exercise, as a workout session with its energy attached.
final class WorkoutWrite extends HealthWrite {
  const WorkoutWrite({
    required super.sourceId,
    required super.start,
    required super.end,
    required super.fingerprint,
    required this.title,
    required this.kind,
    required this.kcal,
  });

  final String title;
  final WorkoutKind kind;

  /// Rounded to whole kilocalories: `writeWorkoutData` takes an `int`.
  final int kcal;
}

/// Turns diary entries into [HealthWrite]s. Pure, and the only place that
/// decides what is worth writing at all.
abstract final class HealthRecords {
  /// Figures are rounded to one decimal before they are fingerprinted.
  ///
  /// A portion factor multiplies through `Nutrition`, so ½× then 2× returns a
  /// number that differs from the original in the sixteenth decimal place —
  /// and an unrounded fingerprint would read that as a change and rewrite the
  /// meal in somebody's Health app for nothing.
  static String _g(double value) => value.toStringAsFixed(1);

  /// A meal, or null when there is nothing worth writing.
  ///
  /// An empty meal and a meal that adds up to nothing both write no sample at
  /// all. `writeMeal` would happily store a correlation of zeroes, and a
  /// stream of 0 kcal entries in Apple Health is worse than silence: it is
  /// indistinguishable from the app being broken.
  static MealWrite? forMeal(Meal meal) {
    final n = meal.nutrition;
    if (n.calories <= 0 && n.protein <= 0 && n.carbs <= 0 && n.fat <= 0) {
      return null;
    }
    final name = meal.name;
    return MealWrite(
      sourceId: meal.id,
      start: meal.eatenAt,
      end: meal.eatenAt,
      fingerprint: [
        'meal',
        meal.eatenAt.millisecondsSinceEpoch,
        meal.slot.name,
        _g(n.calories),
        _g(n.protein),
        _g(n.carbs),
        _g(n.fat),
        _g(n.fiber),
        _g(n.sugar),
        name,
      ].join('|'),
      name: name,
      slot: meal.slot,
      calories: n.calories,
      protein: n.protein,
      carbs: n.carbs,
      fat: n.fat,
      fiber: n.fiber,
      sugar: n.sugar,
    );
  }

  static WaterWrite? forWater(WaterEntry entry) {
    if (entry.ml <= 0) return null;
    return WaterWrite(
      sourceId: entry.id,
      start: entry.at,
      end: entry.at,
      fingerprint:
          'water|${entry.at.millisecondsSinceEpoch}|${_g(entry.ml)}',
      ml: entry.ml,
    );
  }

  static WeightWrite? forWeight(WeightEntry entry) {
    if (entry.kg <= 0) return null;
    return WeightWrite(
      sourceId: entry.id,
      start: entry.at,
      end: entry.at,
      fingerprint: 'weight|${entry.at.millisecondsSinceEpoch}|${_g(entry.kg)}',
      kg: entry.kg,
    );
  }

  /// A bout, as a workout running from [ActivityEntry.at] for its minutes.
  ///
  /// Unlike the others this is a real interval rather than an instant, which
  /// is what makes it show up as a session rather than a stray energy sample.
  /// A zero-minute bout is dropped: both stores reject a workout that ends
  /// when it started, and `ActivityCatalogue.minimumMinutes` means the sheet
  /// cannot produce one anyway.
  static WorkoutWrite? forActivity(ActivityEntry entry) {
    if (entry.minutes < ActivityCatalogue.minimumMinutes) return null;
    final end = entry.at.add(Duration(minutes: entry.minutes));
    final kcal = entry.kcal.round();
    return WorkoutWrite(
      sourceId: entry.id,
      start: entry.at,
      end: end,
      fingerprint: [
        'workout',
        entry.at.millisecondsSinceEpoch,
        entry.minutes,
        kcal,
        entry.name,
      ].join('|'),
      title: entry.name,
      kind: workoutKindFor(entry.name),
      kcal: kcal,
    );
  }

  /// Maps an [ActivityCatalogue] name — or anything typed by hand — onto a
  /// workout both platforms know.
  ///
  /// Every name in [ActivityCatalogue.kinds] is covered, and
  /// `health_records_test.dart` asserts that, because the failure mode is
  /// invisible: an unmapped name falls to [WorkoutKind.other], and a *wrong*
  /// workout type is a run filed as housework in somebody's fitness app.
  /// Anything typed by hand lands on [WorkoutKind.other] by design — guessing
  /// from free text would be worse than saying "other".
  static WorkoutKind workoutKindFor(String name) => switch (name) {
        'Walking' => WorkoutKind.walking,
        'Running' => WorkoutKind.running,
        'Cycling' => WorkoutKind.cycling,
        'Gym / weights' => WorkoutKind.strength,
        'Swimming' => WorkoutKind.swimming,
        'Football' => WorkoutKind.football,
        'Cricket' => WorkoutKind.cricket,
        'Yoga' => WorkoutKind.yoga,
        'Housework' => WorkoutKind.housework,
        _ => WorkoutKind.other,
      };
}

/// How far back each pass looks.
///
/// Two windows rather than one, and the reason is Firestore's read quota. The
/// reconcile runs on every resume, and 30 days of diary is up to ninety
/// document reads against a 50,000-a-day free tier shared with every other
/// screen — so the routine pass covers today and yesterday, which is enough
/// for a meal logged just before midnight and for an edit made the next
/// morning. The wide pass runs **once**, when the switch is turned on, so the
/// Health app has something in it immediately rather than looking broken until
/// the next meal.
@immutable
abstract final class HealthWindows {
  /// Written once, on first enable.
  static const Duration backfill = Duration(days: 30);

  /// Re-checked on launch, on resume, and after anything is logged.
  static const Duration reconcile = Duration(days: 2);
}
