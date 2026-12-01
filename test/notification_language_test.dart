import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/notifications/notification_language.dart';
import 'package:carbsai/core/notifications/notification_voice.dart';
import 'package:carbsai/core/notifications/ramadan.dart';
import 'package:carbsai/core/notifications/reminder_horizon.dart';
import 'package:carbsai/core/notifications/reminder_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

/// Urdu and Arabic notifications keep the English ones' rules.
void main() {
  const others = [NotificationLanguage.ur, NotificationLanguage.ar];

  List<String> everyLine(NotificationVoice voice, NotificationLanguage lang) => [
    for (final slot in MealSlot.values)
      ...NotificationText.mealLines(slot, voice, lang),
    NotificationText.evening(voice, lang),
    NotificationText.waterBody(voice, lang),
    NotificationText.weighIn(voice, lang),
    NotificationText.suhoor(voice, lang),
    NotificationText.iftar(voice, lang),
    NotificationText.recap(voice, NotificationText.monthName(11, lang), lang),
  ];

  for (final lang in others) {
    for (final voice in NotificationVoice.values) {
      test('${lang.name} ${voice.name}: no number, no exclamation, ends a sentence',
          () {
        for (final line in everyLine(voice, lang)) {
          expect(RegExp(r'[0-9٠-٩۰-۹]').hasMatch(line), isFalse, reason: line);
          expect(line.contains('!') || line.contains('！'), isFalse, reason: line);
          expect(line.length, lessThanOrEqualTo(72), reason: line);
          expect(
            line,
            anyOf(endsWith('.'), endsWith('?'), endsWith('۔'), endsWith('؟')),
            reason: line,
          );
          // Written in its own script, not left in English by mistake.
          expect(RegExp(r'[؀-ۿ]').hasMatch(line), isTrue, reason: line);
        }
      });
    }
  }

  test('English is exactly VoiceCopy, untouched', () {
    for (final voice in NotificationVoice.values) {
      for (final slot in MealSlot.values) {
        expect(
          NotificationText.mealLines(slot, voice, NotificationLanguage.en),
          VoiceCopy.mealLines(slot, voice),
        );
      }
      expect(
        NotificationText.evening(voice, NotificationLanguage.en),
        VoiceCopy.evening(voice),
      );
    }
    for (final slot in MealSlot.values) {
      expect(
        NotificationText.mealTitle(slot, NotificationLanguage.en),
        ReminderSchedule.title(slot),
      );
    }
  });

  test('the plan is written in the language it is given', () {
    final now = DateTime(2026, 11, 30, 6);
    const meals = [MealReminder(slot: MealSlot.lunch, hour: 13, minute: 15)];
    final urdu = ReminderHorizon.plan(
      meals: meals,
      now: now,
      language: NotificationLanguage.ur,
    );
    expect(urdu.first.title, 'دوپہر کا کھانا');
    final arabicRamadan = ReminderHorizon.plan(
      meals: const [
        MealReminder(slot: MealSlot.breakfast, hour: 8, minute: 0),
        MealReminder(slot: MealSlot.dinner, hour: 20, minute: 0),
      ],
      now: now,
      ramadan: RamadanPlace.forZone('Asia/Riyadh'),
      language: NotificationLanguage.ar,
    );
    expect(arabicRamadan.map((n) => n.title).toSet(), {'السحور', 'الإفطار'});
  });

  test('a language the app does not offer is English', () {
    expect(NotificationLanguage.parse('fr'), NotificationLanguage.en);
    expect(NotificationLanguage.parse(null), NotificationLanguage.en);
    expect(NotificationLanguage.parse('ur'), NotificationLanguage.ur);
  });
}
