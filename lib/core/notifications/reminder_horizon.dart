import '../models/models.dart';
import 'notification_language.dart';
import 'notification_voice.dart';
import 'ramadan.dart';
import '../recap/plate_recap.dart';
import 'reminder_payload.dart';
import 'reminder_schedule.dart';
import 'reminder_service.dart';

/// One notification to schedule: what, when, and on which channel.
///
/// [at] is a wall-clock time in the device's own zone — year, month, day,
/// hour, minute — so a daylight-saving change moves nothing: 08:30 stays
/// 08:30 on the day the clocks go forward.
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    required this.channel,
    this.payload,
  });

  final int id;
  final String title;
  final String body;
  final DateTime at;
  final NotificationChannel channel;

  /// What it is and for which day — see [ReminderPayload].
  final String? payload;

  @override
  String toString() => '$id ${channel.name} $at';
}

/// The scheduled reminders for the coming days, as dated one-off
/// notifications — and the reason it is not a daily repeat any more.
///
/// Every reminder used to be scheduled once as a repeat (`matchDateTimeComponents:
/// time`), which the operating system then fires every day for ever without
/// the app taking part. So someone who stopped opening the app a month ago was
/// still getting three meal reminders a day — the pattern the research on
/// prompts names as the road to notifications being switched off, or the app
/// deleted: a reminder that keeps arriving after it has stopped being used is
/// noise, and people learn to ignore the whole channel.
///
/// Planned one day at a time instead, for a short **horizon**, and re-planned
/// every time the app opens or a meal is logged. Someone who uses the app never
/// reaches the end of it. Someone who stops gets [mealDays] days of meal
/// reminders and then quiet — the back-off, with no counter to keep and nothing
/// to go wrong, because the reminders simply run out. Winning that person back
/// is a job for a server, which can know they have gone; the phone cannot.
///
/// Two more things fall out of planning by date:
///
///  * **Each day gets its own wording.** [ReminderSchedule.body] rotates by
///    the day of the year, but a repeat froze whichever line was current when
///    it was scheduled. Each dated reminder now carries that day's line.
///  * **The evening nudge only asks on an incomplete day.** It is sent for
///    today only while fewer than [fullPicture] meals are logged — the same
///    "full picture" the Analysis screen counts — and every later day is
///    re-decided when that day is logged.
///
/// iOS keeps at most 64 pending notifications per app and silently drops the
/// rest, so the horizons are sized to stay inside it: 3 meals x 7 days, 7
/// evening nudges, up to 6 water nudges x 3 days, one weigh-in — 47 at most.
/// `reminder_horizon_test` holds the worst case to that limit.
abstract final class ReminderHorizon {
  /// Days of meal reminders and evening nudges planned ahead.
  static const int mealDays = 7;

  /// Days of water nudges. Shorter than the meals' because water can run to
  /// six a day, and a smaller nudge earns less of the 64.
  static const int waterDays = 3;

  /// iOS's cap on pending local notifications per app.
  static const int iosPendingLimit = 64;

  /// Meals logged in a day that make it a day with a full picture.
  static const int fullPicture = 2;

  /// Id ranges, one per kind and day, clear of the ids the repeat-based
  /// schedule used (100-102, 200, 201, 300-305) so those can still be
  /// cancelled on the first run after an update.
  static int mealId(int day, MealSlot slot) => 1000 + day * 10 + slot.index;
  static int summaryId(int day) => 1100 + day;
  static int waterId(int day, int index) => 1200 + day * 10 + index;
  static const int weighInId = 1300;
  static const int recapId = 1301;

  /// Every id this planner can produce, and every id the old repeat-based
  /// schedule used — what a resync has to clear before it plans again.
  static Iterable<int> get allIds sync* {
    for (var day = 0; day < mealDays; day++) {
      for (final slot in MealSlot.values) {
        yield mealId(day, slot);
      }
      yield summaryId(day);
    }
    for (var day = 0; day < waterDays; day++) {
      for (var i = 0; i < WaterSchedule.maxPerDay; i++) {
        yield waterId(day, i);
      }
    }
    yield weighInId;
    yield recapId;
    // The repeat-based schedule's ids.
    for (final slot in MealSlot.values) {
      yield 100 + slot.index;
    }
    yield WeightReminder.notificationId;
    yield DaySummaryReminder.notificationId;
    for (var i = 0; i < WaterSchedule.maxPerDay; i++) {
      yield WaterReminder(index: i, minuteOfDay: 0).id;
    }
  }

  /// The notifications to schedule from [now].
  ///
  /// [mealsLoggedToday] is how many meals today already has; it decides
  /// whether tonight's evening nudge is still worth sending.
  static List<PlannedNotification> plan({
    List<MealReminder> meals = const [],
    List<WaterReminder> water = const [],
    DaySummaryReminder? daySummary,
    WeightReminder? weighIn,
    required DateTime now,
    int mealsLoggedToday = 0,
    NotificationVoice voice = NotificationVoice.gentle,
    DateTime? recapAt,
    RamadanPlace? ramadan,
    NotificationLanguage language = NotificationLanguage.en,
  }) {
    final lang = language;
    final out = <PlannedNotification>[];
    DateTime on(int day, int hour, int minute) =>
        DateTime(now.year, now.month, now.day + day, hour, minute);

    // Ramadan mode: suhoor and iftar in place of the day's meals, water only
    // after iftar, and no evening nudge — the night after iftar is family
    // time, and the iftar reminder already asks for the plate. Only while
    // meal reminders are on at all, which is what a non-empty [meals] says.
    if (ramadan != null && meals.isNotEmpty) {
      _planRamadan(out, ramadan, meals, water, now, voice, lang, on);
      return _rest(out, weighIn, recapAt, now, voice, lang, on);
    }

    for (var day = 0; day < mealDays; day++) {
      for (final meal in meals) {
        // A meal already logged today is not reminded about today.
        if (day == 0 && meal.loggedToday) continue;
        final at = on(day, meal.hour, meal.minute);
        if (!at.isAfter(now)) continue;
        final body = NotificationText.meal(meal.slot, voice, at, lang);
        out.add(
          PlannedNotification(
            id: mealId(day, meal.slot),
            title: NotificationText.mealTitle(meal.slot, lang),
            body: body,
            at: at,
            channel: NotificationChannel.meals,
            payload: ReminderPayload(
              kind: ReminderPayload.meal,
              slot: meal.slot,
              day: ReminderPayload.dayOf(at),
            ).encode(),
          ),
        );
      }

      if (daySummary != null) {
        // Tonight's is only for a day that is not already a full picture.
        // Later days cannot be known yet; each is decided again when the
        // day is logged, because logging re-plans.
        if (day == 0 && mealsLoggedToday >= fullPicture) continue;
        final at = on(day, daySummary.hour, daySummary.minute);
        if (!at.isAfter(now)) continue;
        out.add(
          PlannedNotification(
            id: summaryId(day),
            title: NotificationText.eveningTitle(lang),
            body: NotificationText.evening(voice, lang),
            at: at,
            channel: NotificationChannel.progress,
            payload: ReminderPayload(
              kind: ReminderPayload.evening,
              day: ReminderPayload.dayOf(at),
            ).encode(),
          ),
        );
      }
    }

    for (var day = 0; day < waterDays; day++) {
      for (final drink in water) {
        final at = on(day, drink.hour, drink.minute);
        if (!at.isAfter(now)) continue;
        out.add(
          PlannedNotification(
            id: waterId(day, drink.index),
            title: NotificationText.water(lang),
            body: NotificationText.waterBody(voice, lang),
            at: at,
            channel: NotificationChannel.water,
            payload: ReminderPayload(
              kind: ReminderPayload.water,
              day: ReminderPayload.dayOf(at),
            ).encode(),
          ),
        );
      }
    }

    return _rest(out, weighIn, recapAt, now, voice, lang, on);
  }

  /// Suhoor, iftar and post-iftar water for the coming days. Times move with
  /// the sun, so each day is computed on its own.
  static void _planRamadan(
    List<PlannedNotification> out,
    RamadanPlace place,
    List<MealReminder> meals,
    List<WaterReminder> water,
    DateTime now,
    NotificationVoice voice,
    NotificationLanguage lang,
    DateTime Function(int, int, int) on,
  ) {
    bool logged(MealSlot slot) =>
        meals.any((m) => m.slot == slot && m.loggedToday);

    for (var day = 0; day < mealDays; day++) {
      final date = on(day, 12, 0);
      final (suhoor, iftar) = RamadanSchedule.mealsOn(place, date);
      for (final (slot, minute, title, body) in [
        (
          MealSlot.breakfast,
          suhoor,
          NotificationText.suhoorTitle(lang),
          NotificationText.suhoor(voice, lang),
        ),
        (
          MealSlot.dinner,
          iftar,
          NotificationText.iftarTitle(lang),
          NotificationText.iftar(voice, lang),
        ),
      ]) {
        if (day == 0 && logged(slot)) continue;
        final at = on(day, minute ~/ 60, minute % 60);
        if (!at.isAfter(now)) continue;
        out.add(
          PlannedNotification(
            id: mealId(day, slot),
            title: title,
            body: body,
            at: at,
            channel: NotificationChannel.meals,
            payload: ReminderPayload(
              kind: ReminderPayload.meal,
              slot: slot,
              day: ReminderPayload.dayOf(at),
            ).encode(),
          ),
        );
      }
    }

    if (water.isEmpty) return;
    for (var day = 0; day < waterDays; day++) {
      final date = on(day, 12, 0);
      for (final (i, minute) in RamadanSchedule.waterOn(
        place,
        date,
        water.length,
      ).indexed) {
        final at = on(day, minute ~/ 60, minute % 60);
        if (!at.isAfter(now)) continue;
        out.add(
          PlannedNotification(
            id: waterId(day, i),
            title: NotificationText.water(lang),
            body: NotificationText.waterBody(voice, lang),
            at: at,
            channel: NotificationChannel.water,
            payload: ReminderPayload(
              kind: ReminderPayload.water,
              day: ReminderPayload.dayOf(at),
            ).encode(),
          ),
        );
      }
    }
  }

  /// The weigh-in and the recap, which Ramadan does not change, then the sort.
  static List<PlannedNotification> _rest(
    List<PlannedNotification> out,
    WeightReminder? weighIn,
    DateTime? recapAt,
    DateTime now,
    NotificationVoice voice,
    NotificationLanguage lang,
    DateTime Function(int, int, int) on,
  ) {
    if (weighIn != null) {
      // The next one only. Someone who has not opened the app in a week has
      // not been weighing in through it either.
      var at = on(0, weighIn.hour, weighIn.minute);
      while (at.weekday != weighIn.weekday || !at.isAfter(now)) {
        at = DateTime(at.year, at.month, at.day + 1, at.hour, at.minute);
      }
      if (weighIn.loggedThisWeek) {
        at = DateTime(at.year, at.month, at.day + 7, at.hour, at.minute);
      }
      out.add(
        PlannedNotification(
          id: weighInId,
          title: NotificationText.weighInTitle(lang),
          body: NotificationText.weighIn(voice, lang),
          at: at,
          channel: NotificationChannel.weighIn,
          payload: ReminderPayload(
            kind: ReminderPayload.weighIn,
            day: ReminderPayload.dayOf(at),
          ).encode(),
        ),
      );
    }

    // The monthly Plate Recap, when the coordinator says one is due within
    // the horizon. About the month that has just ended at [recapAt].
    if (recapAt != null && recapAt.isAfter(now)) {
      final month = NotificationText.monthName(
        PlateRecap.previousMonth(recapAt).month,
        lang,
      );
      out.add(
        PlannedNotification(
          id: recapId,
          title: NotificationText.recapTitle(lang),
          body: NotificationText.recap(voice, month, lang),
          at: recapAt,
          channel: NotificationChannel.progress,
          payload: ReminderPayload(
            kind: ReminderPayload.recap,
            day: ReminderPayload.dayOf(recapAt),
          ).encode(),
        ),
      );
    }

    out.sort((a, b) => a.at.compareTo(b.at));
    return out;
  }
}
