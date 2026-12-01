import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/notifications/notification_voice.dart';
import 'package:carbsai/core/notifications/reminder_horizon.dart';
import 'package:carbsai/core/notifications/reminder_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every voice keeps the rules the reminders always kept. A voice with more
/// personality is the easiest place for guilt to come back in wearing a
/// joke, so each line is read, not just the defaults.
void main() {
  const slots = [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner];

  List<String> everyLine(NotificationVoice voice) => [
    for (final slot in MealSlot.values) ...VoiceCopy.mealLines(slot, voice),
    VoiceCopy.evening(voice),
    VoiceCopy.water(voice),
    VoiceCopy.weighIn(voice),
    VoiceCopy.suhoor(voice),
    VoiceCopy.iftar(voice),
  ];

  const forbidden = [
    'streak', 'don’t', "don't", 'missed', 'forgot', 'behind', 'still not',
    'still haven', 'failed', 'oops', 'hurry', 'last chance', 'you should',
    'guilt', 'lazy', 'cheat', 'bad', 'kcal', 'calorie', 'weight loss', '!',
  ];

  for (final voice in NotificationVoice.values) {
    test('${voice.label}: nothing scolds, counts or shouts', () {
      for (final line in everyLine(voice)) {
        final lower = line.toLowerCase();
        for (final word in forbidden) {
          expect(lower.contains(word), isFalse, reason: '"$line" has "$word"');
        }
        expect(RegExp(r'\d').hasMatch(line), isFalse,
            reason: 'a number on a scheduled notification is stale: "$line"');
        expect(line.length, lessThanOrEqualTo(72), reason: line);
        expect(line, anyOf(endsWith('.'), endsWith('?')), reason: line);
      }
    });

    test('${voice.label}: a meal reminder says which meal or what to do', () {
      for (final slot in slots) {
        for (final line in VoiceCopy.mealLines(slot, voice)) {
          final lower = line.toLowerCase();
          expect(
            lower.contains(slot.name) ||
                lower.contains('photo') ||
                lower.contains('snap') ||
                lower.contains('camera'),
            isTrue,
            reason: '"$line" does not say what it is for',
          );
        }
      }
    });
  }

  test('gentle is the wording the reminders always had', () {
    final day = DateTime(2026, 3, 4);
    for (final slot in MealSlot.values) {
      expect(ReminderSchedule.body(slot, on: day),
          VoiceCopy.meal(slot, NotificationVoice.gentle, day));
    }
  });

  test('an unknown stored voice falls back to gentle', () {
    expect(NotificationVoice.parse('shouty'), NotificationVoice.gentle);
    expect(NotificationVoice.parse(null), NotificationVoice.gentle);
    expect(NotificationVoice.parse('deadpan'), NotificationVoice.deadpan);
  });

  test('the plan speaks in the chosen voice', () {
    final plan = ReminderHorizon.plan(
      meals: const [MealReminder(slot: MealSlot.lunch, hour: 13, minute: 0)],
      water: const [WaterReminder(index: 0, minuteOfDay: 15 * 60)],
      now: DateTime(2026, 12, 2, 7),
      voice: NotificationVoice.minimal,
    );
    expect(plan.map((n) => n.body).toSet(), {'Lunch. Snap it.', 'Water.'});
  });

  test('the voices differ, or there is nothing to choose', () {
    final samples = {
      for (final voice in NotificationVoice.values) VoiceCopy.sample(voice),
    };
    expect(samples, hasLength(NotificationVoice.values.length));
  });
}
