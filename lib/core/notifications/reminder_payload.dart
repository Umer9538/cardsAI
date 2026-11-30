import '../models/models.dart';

/// What a planned reminder is, carried on the notification itself — the kind,
/// the meal when it is one, and the day it was planned for.
///
/// The buttons on a meal reminder need it: "Same as last time" has to know
/// which meal to repeat, and "Not today" has to find *today's* remaining
/// reminders among a week of planned ones — from a background isolate, with
/// no app state to ask. The operating system hands the payload back on a tap
/// and lists it with every pending notification, so the notification can say
/// for itself what it is.
class ReminderPayload {
  const ReminderPayload({required this.kind, required this.day, this.slot});

  /// `meal`, `evening`, `water` or `weighin`.
  final String kind;
  final MealSlot? slot;

  /// `YYYY-MM-DD` of the day it was planned for, in local time.
  final String day;

  static const String meal = 'meal';
  static const String evening = 'evening';
  static const String water = 'water';
  static const String weighIn = 'weighin';
  static const String recap = 'recap';

  String encode() => '$kind|${slot?.name ?? ''}|$day';

  /// Null for anything this app did not write — a test reminder, a payload
  /// from an older version.
  static ReminderPayload? decode(String? raw) {
    if (raw == null) return null;
    final parts = raw.split('|');
    if (parts.length != 3) return null;
    MealSlot? slot;
    for (final s in MealSlot.values) {
      if (s.name == parts[1]) slot = s;
    }
    return ReminderPayload(kind: parts[0], slot: slot, day: parts[2]);
  }

  static String dayOf(DateTime local) =>
      '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';

  /// Which pending notifications "Not today" cancels: the rest of today's meal
  /// reminders and tonight's evening nudge. Water and the weigh-in are about
  /// something else and stay.
  static List<int> skipToday(
    Iterable<({int id, String? payload})> pending,
    DateTime now,
  ) {
    final today = dayOf(now);
    return [
      for (final p in pending)
        if (decode(p.payload) case final payload?
            when payload.day == today &&
                (payload.kind == meal || payload.kind == evening))
          p.id,
    ];
  }
}

/// The buttons on a meal reminder. The ids are what the OS hands back.
abstract final class ReminderActions {
  /// Log a fresh copy of the last meal eaten in this slot. Opens the app,
  /// which does the logging and says what it logged.
  static const String again = 'again';

  /// Open straight to the camera.
  static const String snap = 'snap';

  /// No more meal reminders today. Handled without opening the app.
  static const String skip = 'skip';

  /// The iOS category the buttons are registered under.
  static const String category = 'meal';
}

/// Which meal "Same as last time" repeats: the most recent one in [slot],
/// within [window] of [now] — the breakfast someone actually has, not one from
/// last spring. Null when there is none, and the app opens the camera instead.
Meal? sameAsLast(
  Iterable<Meal> diary,
  MealSlot slot,
  DateTime now, {
  Duration window = const Duration(days: 28),
}) {
  Meal? best;
  for (final meal in diary) {
    if (meal.slot != slot || meal.items.isEmpty) continue;
    if (meal.eatenAt.isAfter(now) || now.difference(meal.eatenAt) > window) {
      continue;
    }
    if (best == null || meal.eatenAt.isAfter(best.eatenAt)) best = meal;
  }
  return best;
}
