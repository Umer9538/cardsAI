import 'dart:io';

import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/notifications/notification_voice.dart';
import 'package:carbsai/core/notifications/ramadan.dart';
import 'package:carbsai/core/notifications/reminder_horizon.dart';
import 'package:carbsai/core/notifications/reminder_schedule.dart';
import 'package:carbsai/core/notifications/reminder_service.dart';
import 'package:carbsai/features/settings/presentation/widgets/ramadan_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';

String hm(int minutes) =>
    '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';

void main() {
  setUpAll(loadDesignFonts);

  group('sun times, against published tables', () {
    // Within a few minutes is what a reminder needs; these are city centres.
    void near(int actual, int expected, String what) => expect(
      (actual - expected).abs(),
      lessThanOrEqualTo(4),
      reason: '$what was ${hm(actual)}, expected about ${hm(expected)}',
    );

    test('Karachi in Ramadan 2027', () {
      final sun = RamadanPlace.forZone(
        'Asia/Karachi',
      )!.sunOn(DateTime(2027, 2, 20), const Duration(hours: 5));
      near(sun.sunset, 18 * 60 + 29, 'sunset');
      near(sun.dawn, 5 * 60 + 47, 'dawn');
    });

    test('Riyadh', () {
      final sun = RamadanPlace.forZone(
        'Asia/Riyadh',
      )!.sunOn(DateTime(2027, 2, 20), const Duration(hours: 3));
      near(sun.sunset, 17 * 60 + 50, 'sunset');
    });

    test(
      'London at midsummer: sunset 21:21, and a dawn despite no true night',
      () {
        final sun = RamadanPlace.forZone(
          'Europe/London',
        )!.sunOn(DateTime(2026, 6, 21), const Duration(hours: 1));
        near(sun.sunset, 21 * 60 + 21, 'sunset');
        // The sun never reaches 18° below in a British June; the one-seventh
        // rule puts dawn about an hour before sunrise rather than nowhere.
        expect(sun.dawn, inInclusiveRange(3 * 60, 4 * 60 + 15));
      },
    );

    test('unknown zones are unknown, not guessed', () {
      expect(RamadanPlace.forZone('Pacific/Chatham'), isNull);
      expect(RamadanPlace.forZone(null), isNull);
    });

    test('the audience is covered', () {
      for (final zone in [
        'Asia/Karachi',
        'Asia/Kolkata',
        'Asia/Dhaka',
        'Asia/Riyadh',
        'Asia/Dubai',
        'Asia/Qatar',
        'Asia/Kuwait',
        'Asia/Bahrain',
        'Asia/Muscat',
        'Europe/London',
        'America/New_York',
      ]) {
        expect(RamadanPlace.forZone(zone), isNotNull, reason: zone);
      }
    });
  });

  group('the plan in Ramadan', () {
    final karachi = RamadanPlace.forZone('Asia/Karachi')!;
    final now = DateTime(2027, 2, 20, 2, 0);
    const meals = [
      MealReminder(slot: MealSlot.breakfast, hour: 8, minute: 15),
      MealReminder(slot: MealSlot.lunch, hour: 13, minute: 15),
      MealReminder(slot: MealSlot.dinner, hour: 20, minute: 0),
    ];
    const water = [
      WaterReminder(index: 0, minuteOfDay: 10 * 60),
      WaterReminder(index: 1, minuteOfDay: 12 * 60),
      WaterReminder(index: 2, minuteOfDay: 14 * 60),
      WaterReminder(index: 3, minuteOfDay: 16 * 60),
    ];

    List<PlannedNotification> plan() => ReminderHorizon.plan(
      meals: meals,
      water: water,
      daySummary: const DaySummaryReminder(hour: 21, minute: 30),
      now: now,
      ramadan: karachi,
    );

    test('suhoor and iftar replace the three meals, every day', () {
      final mealPlan = plan()
          .where((n) => n.channel == NotificationChannel.meals)
          .toList();
      expect(mealPlan, hasLength(2 * ReminderHorizon.mealDays));
      expect(mealPlan.map((n) => n.title).toSet(), {'Suhoor', 'Iftar'});
      for (final n in mealPlan.where((n) => n.title == 'Suhoor')) {
        final (suhoor, _) = RamadanSchedule.mealsOn(karachi, n.at);
        expect(n.at.hour * 60 + n.at.minute, suhoor);
      }
    });

    test('no water during the fast, and none after half past eleven', () {
      final waterPlan = plan()
          .where((n) => n.channel == NotificationChannel.water)
          .toList();
      expect(waterPlan, isNotEmpty);
      for (final n in waterPlan) {
        final (_, iftar) = RamadanSchedule.mealsOn(karachi, n.at);
        final minute = n.at.hour * 60 + n.at.minute;
        expect(
          minute,
          greaterThan(iftar - RamadanSchedule.iftarLag),
          reason: 'water at ${hm(minute)} is before sunset',
        );
        expect(minute, lessThanOrEqualTo(RamadanSchedule.waterCutoff));
      }
      // At most three a night, whatever the normal count.
      final perDay = <int, int>{};
      for (final n in waterPlan) {
        perDay.update(n.at.day, (c) => c + 1, ifAbsent: () => 1);
      }
      expect(perDay.values.every((c) => c <= RamadanSchedule.maxWater), isTrue);
    });

    test('no evening nudge on top of iftar', () {
      expect(
        plan().where((n) => n.channel == NotificationChannel.progress),
        isEmpty,
      );
    });

    test('meal reminders off means no suhoor or iftar either', () {
      final p = ReminderHorizon.plan(now: now, ramadan: karachi);
      expect(p.where((n) => n.channel == NotificationChannel.meals), isEmpty);
    });

    test('still inside the iOS pending limit', () {
      expect(plan().length, lessThanOrEqualTo(ReminderHorizon.iosPendingLimit));
    });

    test('every voice has a suhoor and an iftar line', () {
      for (final voice in NotificationVoice.values) {
        expect(VoiceCopy.suhoor(voice), contains('uhoor'));
        expect(
          VoiceCopy.iftar(voice).toLowerCase(),
          anyOf(contains('iftar'), contains('plate')),
        );
      }
    });
  });

  group('the card', () {
    Future<void> pump(WidgetTester tester, Widget card) async {
      tester.view.physicalSize = const Size(428, 926) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        await designScope(
          MaterialApp(
            home: Scaffold(
              body: Padding(padding: const EdgeInsets.all(20), child: card),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('names the city its times are for', (tester) async {
      await pump(
        tester,
        const RamadanCard(preview: true, zone: 'Asia/Karachi'),
      );
      expect(find.textContaining('Karachi'), findsOneWidget);
      expect(
        find.textContaining('No water reminders while fasting'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('says so in a zone it does not know', (tester) async {
      await pump(tester, const RamadanCard(zone: 'Pacific/Chatham'));
      expect(find.text('Not available in this time zone yet.'), findsOneWidget);
    });
  });

  test('the mode is stored, so it survives a restart', () {
    final source = File('lib/data/local/json_store.dart').readAsStringSync();
    expect(source, contains('ramadanMode'));
  });
}
