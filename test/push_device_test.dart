import 'dart:io';

import 'package:carbsai/core/notifications/push_registration.dart';
import 'package:flutter_test/flutter_test.dart';

/// The device document is written by the app and read by the Worker's hourly
/// push job, in two languages. A field one side names and the other does not
/// is a phone that is never reached, silently — so the TypeScript is read back
/// here, as `dish_taxonomy_test` does for the taste quiz.
void main() {
  test('the fields carry the offset and the local day', () {
    // 23:30 local on 1 December: the day is the local one, not UTC's.
    final now = DateTime(2026, 12, 1, 23, 30);
    final fields = PushDevice.fields(
      token: 'abc:123',
      platform: 'ios',
      now: now,
      timeZone: 'Asia/Karachi',
    );
    expect(fields['token'], 'abc:123');
    expect(fields['platform'], 'ios');
    expect(fields['offsetMinutes'], now.timeZoneOffset.inMinutes);
    expect(fields['offsetMinutes'], isA<int>(),
        reason: 'firestore.rules requires an int, and the server queries IN');
    expect(fields['lastSeenDay'], '2026-12-01');
    expect(fields['timeZone'], 'Asia/Karachi');
  });

  test('an unknown zone is left out rather than written as null', () {
    final fields = PushDevice.fields(
      token: 't',
      platform: 'android',
      now: DateTime(2026, 1, 5, 9),
    );
    expect(fields.containsKey('timeZone'), isFalse);
    expect(fields['lastSeenDay'], '2026-01-05');
  });

  test('the Worker and the rules read the fields the app writes', () {
    final worker = File('workers/src/push.ts').readAsStringSync();
    final rules = File('firestore.rules').readAsStringSync();
    final indexes = File('firestore.indexes.json').readAsStringSync();
    for (final field in [
      'token',
      'offsetMinutes',
      'lastSeenDay',
      'voice',
      'language',
    ]) {
      expect(worker, contains('data.$field'), reason: 'push.ts never reads $field');
    }
    // Every voice the app can store is one the server knows.
    final plan = File('workers/src/pushPlan.ts').readAsStringSync();
    for (final voice in ['deadpan', 'minimal']) {
      expect(plan, contains('"$voice"'), reason: voice);
    }
    expect(worker, contains('"devices"'));
    expect(rules, contains('match /devices/{token}'));
    for (final field in ['token', 'offsetMinutes', 'lastSeenDay']) {
      expect(rules, contains('request.resource.data.$field'), reason: field);
    }
    // The collection-group query needs this index, or it fails at run time.
    expect(indexes, contains('"collectionGroup": "devices"'));
    expect(indexes, contains('"COLLECTION_GROUP"'));
  });

  test('the server reads the same switches the app stores', () {
    final worker = File('workers/src/push.ts').readAsStringSync();
    // Progress Summary and Meal Reminders, by their stored keys.
    expect(worker, contains('"goalProgress"'));
    expect(worker, contains('"mealReminders"'));
  });
}
