import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/notifications/reminder_horizon.dart';
import 'package:carbsai/core/notifications/reminder_payload.dart';
import 'package:carbsai/core/notifications/reminder_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

/// The buttons on a meal reminder: "Same as last time", "Snap it", "Not
/// today". What each one acts on is decided from the notification's own
/// payload, which is pure, so every case is stated here.
void main() {
  final now = DateTime(2026, 12, 2, 13, 20);

  Meal meal(String name, DateTime at, MealSlot slot) => Meal(
    id: '$name-$at',
    eatenAt: at,
    slot: slot,
    items: [FoodItem(id: name, name: name, nutrition: Nutrition.zero)],
  );

  test('a payload round-trips, and a foreign one is ignored', () {
    const p = ReminderPayload(
      kind: ReminderPayload.meal,
      slot: MealSlot.lunch,
      day: '2026-12-02',
    );
    final back = ReminderPayload.decode(p.encode())!;
    expect((back.kind, back.slot, back.day), ('meal', MealSlot.lunch, '2026-12-02'));
    expect(ReminderPayload.decode(null), isNull);
    expect(ReminderPayload.decode('something else'), isNull);
  });

  test('every planned reminder says what it is and which day', () {
    final plan = ReminderHorizon.plan(
      meals: const [MealReminder(slot: MealSlot.dinner, hour: 20, minute: 0)],
      daySummary: const DaySummaryReminder(hour: 21, minute: 30),
      water: const [WaterReminder(index: 0, minuteOfDay: 15 * 60)],
      now: now,
    );
    for (final n in plan) {
      final p = ReminderPayload.decode(n.payload);
      expect(p, isNotNull, reason: '$n carries no payload');
      expect(p!.day, ReminderPayload.dayOf(n.at));
    }
    final dinner = plan.firstWhere((n) => n.title == 'Dinner');
    expect(ReminderPayload.decode(dinner.payload)!.slot, MealSlot.dinner);
  });

  test('"Not today" cancels today\'s meals and evening nudge, nothing else', () {
    String p(String kind, String day, [MealSlot? slot]) =>
        ReminderPayload(kind: kind, day: day, slot: slot).encode();
    final pending = [
      (id: 1, payload: p('meal', '2026-12-02', MealSlot.dinner)),
      (id: 2, payload: p('evening', '2026-12-02')),
      (id: 3, payload: p('water', '2026-12-02')),
      (id: 4, payload: p('meal', '2026-12-03', MealSlot.breakfast)),
      (id: 5, payload: p('weighin', '2026-12-02')),
      (id: 6, payload: null),
    ];
    expect(ReminderPayload.skipToday(pending, now), [1, 2]);
  });

  test('"Same as last time" repeats the latest meal in that slot', () {
    final diary = [
      meal('porridge', DateTime(2026, 12, 1, 8), MealSlot.breakfast),
      meal('ramen', DateTime(2026, 11, 30, 13), MealSlot.lunch),
      meal('salad', DateTime(2026, 12, 1, 13), MealSlot.lunch),
      meal('old soup', DateTime(2026, 10, 1, 13), MealSlot.lunch),
    ];
    expect(sameAsLast(diary, MealSlot.lunch, now)!.items.single.name, 'salad');
    expect(sameAsLast(diary, MealSlot.dinner, now), isNull,
        reason: 'no dinner logged: the app opens the camera instead');
    expect(
      sameAsLast([diary.last], MealSlot.lunch, now),
      isNull,
      reason: 'two months ago is not "last time"',
    );
  });
}
