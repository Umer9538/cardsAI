import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/notifications/reminder_horizon.dart';
import 'package:carbsai/core/notifications/reminder_schedule.dart';
import 'package:carbsai/core/notifications/reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// The reminder plan: dated one-off notifications for the coming days, which
/// replaced daily repeats so that reminders stop for someone who has stopped
/// opening the app. Pure, so every rule is stated exactly here.
void main() {
  // A Wednesday morning.
  final now = DateTime(2026, 12, 2, 7, 30);

  const meals = [
    MealReminder(slot: MealSlot.breakfast, hour: 8, minute: 15),
    MealReminder(slot: MealSlot.lunch, hour: 13, minute: 15),
    MealReminder(slot: MealSlot.dinner, hour: 20, minute: 0),
  ];
  const summary = DaySummaryReminder(hour: 21, minute: 30);
  final water = [
    for (var i = 0; i < WaterSchedule.maxPerDay; i++)
      WaterReminder(index: i, minuteOfDay: 9 * 60 + i * 90),
  ];
  const weighIn = WeightReminder(weekday: DateTime.monday, hour: 8, minute: 0);

  List<PlannedNotification> of(
    List<PlannedNotification> all,
    NotificationChannel channel,
  ) => [for (final n in all) if (n.channel == channel) n];

  test('meal reminders cover the next seven days, then stop', () {
    final plan = ReminderHorizon.plan(meals: meals, now: now);
    final mealPlan = of(plan, NotificationChannel.meals);
    expect(mealPlan, hasLength(3 * ReminderHorizon.mealDays));
    final last = mealPlan.map((n) => n.at).reduce((a, b) => a.isAfter(b) ? a : b);
    // The back-off: nothing is planned past the horizon, so someone who stops
    // opening the app gets a week of reminders and then quiet.
    expect(last.isBefore(now.add(const Duration(days: ReminderHorizon.mealDays))),
        isTrue);
  });

  test('a meal already logged today is not reminded about today', () {
    final plan = ReminderHorizon.plan(
      meals: const [
        MealReminder(
          slot: MealSlot.breakfast,
          hour: 8,
          minute: 15,
          loggedToday: true,
        ),
      ],
      now: now,
    );
    expect(plan.first.at, DateTime(2026, 12, 3, 8, 15),
        reason: 'the first breakfast reminder should be tomorrow');
    expect(plan, hasLength(ReminderHorizon.mealDays - 1));
  });

  test('times already past today start tomorrow', () {
    final evening = DateTime(2026, 12, 2, 14, 0);
    final plan = ReminderHorizon.plan(meals: meals, now: evening);
    final today = plan.where((n) => n.at.day == 2).toList();
    expect(today.map((n) => n.title), ['Dinner']);
  });

  test('the evening nudge asks only on a day without a full picture', () {
    List<DateTime> nights(int logged) => [
      for (final n in of(
        ReminderHorizon.plan(
          daySummary: summary,
          now: now,
          mealsLoggedToday: logged,
        ),
        NotificationChannel.progress,
      ))
        n.at,
    ];
    // One meal logged: today is not yet a full picture, so tonight asks.
    expect(nights(1).first, DateTime(2026, 12, 2, 21, 30));
    // Two logged: today is a full picture, so tonight says nothing and the
    // first nudge is tomorrow's.
    expect(nights(2).first, DateTime(2026, 12, 3, 21, 30));
    expect(nights(2), hasLength(ReminderHorizon.mealDays - 1));
  });

  test('water runs three days, the weigh-in only the next one', () {
    final plan = ReminderHorizon.plan(
      water: water,
      weighIn: weighIn,
      now: now,
    );
    expect(of(plan, NotificationChannel.water),
        hasLength(WaterSchedule.maxPerDay * ReminderHorizon.waterDays));
    final weigh = of(plan, NotificationChannel.weighIn);
    expect(weigh.single.at, DateTime(2026, 12, 7, 8, 0), reason: 'next Monday');

    final logged = ReminderHorizon.plan(
      weighIn: const WeightReminder(
        weekday: DateTime.monday,
        hour: 8,
        minute: 0,
        loggedThisWeek: true,
      ),
      now: now,
    );
    expect(logged.single.at, DateTime(2026, 12, 14, 8, 0),
        reason: 'already weighed in this week, so the one after');
  });

  test('the worst case fits inside iOS\'s 64 pending notifications', () {
    final plan = ReminderHorizon.plan(
      meals: meals,
      water: water,
      daySummary: summary,
      weighIn: weighIn,
      // Just after midnight, so every slot of every day is still ahead.
      now: DateTime(2026, 12, 2, 0, 1),
    );
    expect(plan.length, lessThanOrEqualTo(ReminderHorizon.iosPendingLimit),
        reason: 'iOS silently drops pending notifications past 64');
  });

  test('every planned id is unique and among the ids a resync clears', () {
    final plan = ReminderHorizon.plan(
      meals: meals,
      water: water,
      daySummary: summary,
      weighIn: weighIn,
      now: DateTime(2026, 12, 2, 0, 1),
    );
    final ids = plan.map((n) => n.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    final cleared = ReminderHorizon.allIds.toSet();
    expect(cleared.containsAll(ids), isTrue);
    // And the daily repeats from before this plan, so an update does not
    // leave them firing beside it.
    expect(
      cleared.containsAll([100, 101, 102, 200, 201, 300, 305]),
      isTrue,
    );
  });

  test('each day carries its own line of the rotation', () {
    final plan = of(
      ReminderHorizon.plan(
        meals: const [
          MealReminder(slot: MealSlot.lunch, hour: 13, minute: 0),
        ],
        now: now,
      ),
      NotificationChannel.meals,
    );
    for (final n in plan) {
      expect(n.body, ReminderSchedule.body(MealSlot.lunch, on: n.at));
    }
    expect(plan.map((n) => n.body).toSet().length, greaterThan(1),
        reason: 'a week of the same sentence is what people stop reading');
  });

  test('wall-clock times hold across a daylight-saving change', () {
    // Europe's clocks go back on the last Sunday of October.
    final plan = ReminderHorizon.plan(
      meals: const [
        MealReminder(slot: MealSlot.breakfast, hour: 8, minute: 15),
      ],
      now: DateTime(2026, 10, 22, 6, 0),
    );
    for (final n in plan) {
      expect((n.at.hour, n.at.minute), (8, 15), reason: '${n.at}');
    }
  });
}
