import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/json_store.dart';
import '../models/activity_entry.dart';
import '../models/meal.dart';
import '../models/water_entry.dart';
import '../models/weight_entry.dart';
import '../providers/providers.dart';
import 'health_ledger.dart';
import 'health_records.dart';
import 'health_service.dart';

/// Keeps Apple Health and Google Health Connect in step with the diary.
///
/// **This is what puts Carbsai on a watch.** Neither platform lets an app draw
/// on a wrist directly, and neither syncs nutrition there by itself — what a
/// Galaxy Watch, a Fitbit, a Zepp or a HealthKit-reading watch app shows is
/// whatever is in the phone's health store. So the job here is not "talk to a
/// watch", it is "put the diary somewhere every one of those can read", which
/// is also what makes the data survive someone trying a different tracker.
///
/// One object owns every trigger, for the same reason [MealReminders] does: a
/// copy of someone's diary living in another app has to be *reconciled*, not
/// appended to. The pass below is a diff — write what is missing, rewrite what
/// changed, remove what the diary no longer has — so running it twice is the
/// same as running it once, and a write path added later that forgets to call
/// it is picked up on the next resume anyway.
///
/// Every failure is swallowed. The diary is the system of record; this is a
/// copy, and a copy that cannot be made is not a reason to fail a meal.
class HealthSync {
  HealthSync(this._ref);

  final Ref _ref;

  /// Whether the person has switched this on. Device-scoped, like the reminder
  /// times and for the same reason: the health store being written to belongs
  /// to this handset, not to the account.
  static const String key = StoreKeys.healthSync;

  bool _running = false;

  /// The window a queued pass should use — the **widest** of everything asked
  /// for while one was already running. Keeping the widest is the point: the
  /// backfill is requested once, from [setEnabled], and if a routine two-day
  /// pass happened to be in flight at that moment a naive flag would run the
  /// two-day window twice and never backfill at all. The switch would go on,
  /// the health app would stay empty, and it would read as broken.
  Duration? _queued;

  JsonStore get _store => _ref.read(jsonStoreProvider);
  HealthService get _service => _ref.read(healthServiceProvider);

  bool get isEnabled => _store.flag(key);

  Future<HealthAvailability> availability() => _service.availability();

  /// Handles the switch.
  ///
  /// Permission is asked for here — the moment someone turns it on — never at
  /// launch. A HealthKit sheet in front of someone who has not yet seen the
  /// feature is the one that gets refused, and HealthKit will not ask twice:
  /// after a refusal the only route back is the Health app's own settings.
  ///
  /// Returns the value the switch should settle on. Refusing leaves it off,
  /// because a switch that says on while nothing is being written is worse
  /// than one that says off.
  Future<bool> setEnabled({required bool enabled}) async {
    if (!enabled) {
      await _store.setFlag(key, value: false);
      // Deliberately **not** a delete of everything written so far. Both
      // platforms treat what an app has contributed as the person's data, in
      // their health app, under their control — and silently removing weeks of
      // meals from Apple Health because a switch moved is not a thing this app
      // gets to do. The settings copy says so.
      return false;
    }

    if (await _service.availability() != HealthAvailability.ready) return false;
    if (!await _service.requestPermissions()) return false;

    await _store.setFlag(key, value: true);
    // Something has to be in the health app straight away, or the first thing
    // anyone does is open it, find nothing, and decide the switch is broken.
    await reconcile(window: HealthWindows.backfill);
    return true;
  }

  /// Called on launch and on every resume.
  ///
  /// Also reconciles the switch with reality: Health Connect permissions can
  /// be revoked from the system's own settings at any time and nothing tells
  /// the app. Left alone, the switch goes on saying "on" while every write is
  /// rejected. Only an explicit `false` turns it off — see
  /// [HealthService.hasPermissions] for why iOS cannot answer this at all.
  Future<void> refresh() async {
    if (!isEnabled) return;
    if (await _service.hasPermissions() == false) {
      await _store.setFlag(key, value: false);
      return;
    }
    await reconcile();
  }

  /// Writes the window's diary into the health store, and removes from it
  /// anything the diary no longer has.
  ///
  /// Overlapping calls coalesce: a second one queues its window and returns,
  /// and the pass already running picks it up on its way round. Logging three
  /// glasses of water in a row should not start three passes over the same two
  /// days — and the queue keeps the **widest** window asked for, so a backfill
  /// requested behind a routine pass is still a backfill.
  Future<void> reconcile({Duration? window}) async {
    final requested = window ?? HealthWindows.reconcile;
    final queued = _queued;
    _queued = queued == null || requested > queued ? requested : queued;

    // Someone else is mid-pass. They will pick the queued window up on their
    // way round, so there is nothing to do but let them. The only cost is that
    // a caller who asked for the backfill may return a moment before it has
    // finished landing, which the settings screen shows as the switch settling
    // slightly early — not as missing data.
    if (_running) return;

    _running = true;
    try {
      while (_queued != null) {
        final next = _queued!;
        _queued = null;
        await _pass(next);
      }
    } catch (error) {
      // Nothing here is worth an unhandled async error. The diary is the
      // system of record; this is a copy of it, and the next resume tries
      // again.
      debugPrint('health: reconcile failed — $error');
    } finally {
      _running = false;
      _queued = null;
    }
  }

  Future<void> _pass(Duration window) async {
    if (!isEnabled) return;
    if (await _service.availability() != HealthAvailability.ready) return;

    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day)
        .subtract(window - const Duration(days: 1));
    // The window ends at the start of tomorrow, not at this instant.
    //
    // Cutting it at `now` made the four kinds disagree: [_water] reads whole
    // calendar days, so a drink at 23:00 was in, while a meal or a bout at
    // 23:00 was out until the clock reached it. Nothing in the app can date an
    // entry forward today — every log site stamps `DateTime.now()` — so that
    // difference was invisible, which is exactly what makes it worth closing
    // before something *can*. Day-end is also the only bound that does not
    // make this pass depend on the hour it runs at.
    //
    // `day + 1` rather than a `Duration`: `DateTime` normalises an
    // out-of-range day field, so this stays right across a month, a year and
    // a daylight-saving boundary, where adding 24 hours does not.
    final to = DateTime(now.year, now.month, now.day + 1);

    final wanted = <HealthKind, Map<String, HealthWrite>>{
      HealthKind.meal: await _meals(from, to),
      HealthKind.water: await _water(from, to),
      HealthKind.weight: await _weights(from, to),
      HealthKind.workout: await _workouts(from, to),
    };

    var ledger = HealthLedger.fromJson(_store.readMap(StoreKeys.healthLedger));
    var changed = false;

    /// Takes out everything a window delete took with it.
    ///
    /// Neither store deletes by id — HealthKit has no such key and the Health
    /// Connect path here deletes by type and time range — so removing one
    /// record removes **every** record of that kind whose start falls inside
    /// its window. For an instant, like a meal or a glass of water, that is
    /// only ever itself. For a workout it is a span: a walk from 18:00 to
    /// 18:40 and a gym session starting 18:20 share it, and editing the walk
    /// would silently take the gym session out of the person's health app and
    /// leave the ledger claiming it was still there. Forgetting the casualties
    /// is what gets them written again below.
    List<String> collateral(HealthKind kind, HealthLedgerEntry removed) =>
        ledger
            .idsIn(
              kind,
              DateTime.fromMillisecondsSinceEpoch(removed.startMs),
              DateTime.fromMillisecondsSinceEpoch(removed.endMs),
            )
            .toList();

    // Removals first. A meal taken out of the diary has to leave the health
    // store too, and doing it before the writes means a window delete cannot
    // land on a record this pass has just rewritten.
    for (final kind in HealthKind.values) {
      final live = wanted[kind]!.keys.toSet();
      for (final id in ledger.idsIn(kind, from, to).toList()) {
        if (live.contains(id)) continue;
        final entry = ledger[id];
        if (entry == null || !await _service.remove(entry)) continue;
        ledger = ledger.forgetting([id, ...collateral(kind, entry)]);
        changed = true;
      }
    }

    // Forgetting the casualties above is the fix; this second round is the
    // backstop. A window only ever reaches *forward*, so every record a delete
    // catches starts at or after the one being rewritten — and each of these
    // lists is in ascending time order, so the casualties are still ahead in
    // the iteration and get written again on the way past. The round exists
    // because that argument rests on four repositories all returning their
    // entries oldest-first, which is true and is not enforced anywhere. One
    // extra pass over a map is cheap; a workout missing from somebody's health
    // app, with the ledger insisting it is there, is not recoverable.
    //
    // It terminates: a casualty has no ledger entry left, so round two writes
    // it plainly and cannot evict anything in turn.
    for (var round = 0; round < 2; round++) {
      var evicted = false;

      for (final kind in HealthKind.values) {
        for (final write in wanted[kind]!.values) {
          if (ledger.holds(write)) continue;

          final prior = ledger[write.sourceId];
          if (prior != null) {
            // The entry was edited. The old samples go first — on Health
            // Connect the `clientRecordId` would replace them anyway, but
            // HealthKit has no such key, so writing on top of a failed delete
            // is how someone's corrected lunch becomes two lunches. Leaving
            // the stale figure until the next pass is the better of the two
            // wrong answers.
            if (!await _service.remove(prior)) continue;
            final alsoGone = collateral(kind, prior)
                .where((id) => id != write.sourceId)
                .toList();
            ledger = ledger.forgetting([write.sourceId, ...alsoGone]);
            changed = true;
            evicted = evicted || alsoGone.isNotEmpty;
          }

          if (await _service.write(write)) {
            ledger = ledger.recording(write.sourceId, kind, write);
            changed = true;
          }
        }
      }

      if (!evicted) break;
    }

    if (changed) {
      await _store.writeMap(StoreKeys.healthLedger, ledger.pruned().toJson());
    }
  }

  Future<Map<String, HealthWrite>> _meals(DateTime from, DateTime to) async {
    final out = <String, HealthWrite>{};
    try {
      final meals = await _ref
          .read(diaryRepositoryProvider)
          .mealsBetween(from, to);
      for (final Meal meal in meals) {
        final write = HealthRecords.forMeal(meal);
        if (write != null) out[write.sourceId] = write;
      }
    } catch (error) {
      debugPrint('health: reading meals failed — $error');
    }
    return out;
  }

  /// Water is read a day at a time because that is the only shape
  /// [WaterRepository] offers entries in — `totalsBetween` gives a day's sum,
  /// and a sum cannot be written as the drinks it was made of. Two days on the
  /// routine pass is two reads; thirty on the one-off backfill is thirty, once.
  Future<Map<String, HealthWrite>> _water(DateTime from, DateTime to) async {
    final out = <String, HealthWrite>{};
    final repository = _ref.read(waterRepositoryProvider);
    // Counted in calendar days rather than by adding 24 hours, because a
    // `Duration` of one day across a daylight-saving boundary lands at 23:00
    // or 01:00 and the day after that is then skipped or read twice.
    // `DateTime` normalises an out-of-range day field, so this cannot.
    final first = DateTime(from.year, from.month, from.day);
    // `to` is exclusive — the start of tomorrow — so the difference is already
    // the number of days to walk and must not be incremented.
    final days = to.difference(first).inDays;
    for (var i = 0; i < days; i++) {
      final day = DateTime(first.year, first.month, first.day + i);
      try {
        final entries = await repository.watchDay(day).first;
        for (final WaterEntry entry in entries) {
          final write = HealthRecords.forWater(entry);
          if (write != null) out[write.sourceId] = write;
        }
      } catch (error) {
        debugPrint('health: reading water failed — $error');
      }
    }
    return out;
  }

  Future<Map<String, HealthWrite>> _weights(DateTime from, DateTime to) async {
    final out = <String, HealthWrite>{};
    try {
      final history = await _ref.read(weightRepositoryProvider).watch().first;
      for (final WeightEntry entry in history.entries) {
        if (entry.at.isBefore(from) || entry.at.isAfter(to)) continue;
        final write = HealthRecords.forWeight(entry);
        if (write != null) out[write.sourceId] = write;
      }
    } catch (error) {
      debugPrint('health: reading weights failed — $error');
    }
    return out;
  }

  Future<Map<String, HealthWrite>> _workouts(DateTime from, DateTime to) async {
    final out = <String, HealthWrite>{};
    try {
      final logs = await _ref
          .read(activityRepositoryProvider)
          .logsBetween(from, to);
      for (final log in logs.values) {
        for (final ActivityEntry entry in log.entries) {
          final write = HealthRecords.forActivity(entry);
          if (write != null) out[write.sourceId] = write;
        }
      }
    } catch (error) {
      debugPrint('health: reading activity failed — $error');
    }
    return out;
  }
}
