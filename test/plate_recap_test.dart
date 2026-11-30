import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/notifications/notification_voice.dart';
import 'package:carbsai/core/notifications/reminder_horizon.dart';
import 'package:carbsai/core/notifications/reminder_payload.dart';
import 'package:carbsai/core/recap/plate_recap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Meal meal(DateTime at, {String? photo}) => Meal(
    id: '$at',
    eatenAt: at,
    photoPath: photo,
    items: [FoodItem(id: '$at', name: 'x', nutrition: Nutrition.zero)],
  );

  List<Meal> november(int photos, {int withoutPhotos = 0}) => [
    for (var i = 0; i < photos; i++)
      meal(DateTime(2026, 11, 1 + i % 28, 13), photo: '/p/$i.jpg'),
    for (var i = 0; i < withoutPhotos; i++) meal(DateTime(2026, 11, 2, 9 + i)),
  ];

  test('too few photos makes no recap, rather than a sparse one', () {
    expect(PlateRecap.forMonth(november(3), DateTime(2026, 11)), isNull);
    expect(PlateRecap.forMonth(november(4), DateTime(2026, 11)), isNotNull);
  });

  test('the frame holds twelve, spread from the first to the last', () {
    // One a day, 1-28 November.
    final recap = PlateRecap.forMonth(november(28), DateTime(2026, 11))!;
    expect(recap.photos, hasLength(PlateRecap.framePhotos));
    expect(recap.photos.first, '/p/0.jpg');
    expect(recap.photos.last, '/p/27.jpg',
        reason: 'the month, not its first fortnight');
  });

  test('plates count every meal, days count distinct days, other months out', () {
    final meals = [
      ...november(5, withoutPhotos: 2),
      meal(DateTime(2026, 10, 31, 20), photo: '/oct.jpg'),
      meal(DateTime(2026, 12, 1, 8), photo: '/dec.jpg'),
    ];
    final recap = PlateRecap.forMonth(meals, DateTime(2026, 11, 17))!;
    expect(recap.month, DateTime(2026, 11));
    expect(recap.plates, 7);
    expect(recap.days, 5, reason: 'days 1-5; the two without photos are on day 2');
    expect(recap.photos, isNot(contains('/oct.jpg')));
    expect(recap.photos, isNot(contains('/dec.jpg')));
  });

  test('the notification is due on the 1st at 18:00, only near it', () {
    final meals = november(10);
    expect(recapDue(meals, DateTime(2026, 11, 26, 9), enabled: true),
        DateTime(2026, 12, 1, 18));
    expect(recapDue(meals, DateTime(2026, 11, 10), enabled: true), isNull,
        reason: 'three weeks out: the next re-plan will pick it up');
    expect(recapDue(meals, DateTime(2026, 11, 26), enabled: false), isNull);
    expect(recapDue(november(2), DateTime(2026, 11, 26), enabled: true), isNull,
        reason: 'not enough photos: no let-down sent on purpose');
  });

  test('the planned recap opens last month, in the chosen voice', () {
    final plan = ReminderHorizon.plan(
      now: DateTime(2026, 11, 28, 9),
      recapAt: DateTime(2026, 12, 1, 18),
      voice: NotificationVoice.deadpan,
    );
    final recap = plan.single;
    expect(recap.id, ReminderHorizon.recapId);
    expect(recap.body, contains('November'));
    final payload = ReminderPayload.decode(recap.payload)!;
    expect(payload.kind, ReminderPayload.recap);
    expect(PlateRecap.previousMonth(DateTime.parse(payload.day)),
        DateTime(2026, 11));
    expect(ReminderHorizon.allIds, contains(ReminderHorizon.recapId));
  });

  test('every voice of the recap notification keeps the copy rules', () {
    for (final voice in NotificationVoice.values) {
      final line = VoiceCopy.recap(voice, 'November');
      expect(RegExp(r'\d').hasMatch(line), isFalse, reason: line);
      expect(line, isNot(contains('!')));
      for (final word in ['kcal', 'calorie', 'weight', 'best', 'worst']) {
        expect(line.toLowerCase(), isNot(contains(word)), reason: line);
      }
    }
  });
}
