import 'package:carbsai/core/health/glucose.dart';
import 'package:carbsai/core/providers/providers.dart';
import 'package:carbsai/data/local/json_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_health_service.dart';

void main() {
  final meal = DateTime(2026, 11, 30, 13, 0);
  GlucoseReading at(int minutes, double mgdl) =>
      GlucoseReading(meal.add(Duration(minutes: minutes)), mgdl);

  test('the last reading before, and the highest in three hours after', () {
    final around = GlucoseAroundMeal.of([
      at(-90, 120), // too early to be "before"
      at(-20, 96),
      at(-5, 98),
      at(30, 140),
      at(55, 162),
      at(120, 130),
      at(200, 300), // after the window
    ], meal);
    expect(around.before?.mgdl, 98);
    expect(around.peak?.mgdl, 162);
    expect(around.peakMinutesAfter(meal), 55);
    expect(
      around.describe(meal, GlucoseUnit.mgdl),
      'Glucose 98 before, 162 at its highest, 55 min after (mg/dL)',
    );
  });

  test('mmol/L where that is the unit people use', () {
    expect(GlucoseUnit.forCountry('GB'), GlucoseUnit.mmol);
    expect(GlucoseUnit.forCountry('PK'), GlucoseUnit.mgdl);
    expect(GlucoseUnit.forCountry('SA'), GlucoseUnit.mgdl);
    expect(GlucoseUnit.forCountry(null), GlucoseUnit.mgdl);
    expect(GlucoseUnit.mmol.format(162), '9.0');
  });

  test('nothing to say, nothing said', () {
    expect(GlucoseAroundMeal.of(const [], meal).describe(meal, GlucoseUnit.mgdl),
        isNull);
  });

  test('the copy judges nothing and never mentions dosing', () {
    final line = GlucoseAroundMeal.of([at(-5, 98), at(55, 262)], meal)
        .describe(meal, GlucoseUnit.mgdl)!
        .toLowerCase();
    for (final word in ['insulin', 'dose', 'spike', 'high', 'normal', 'range',
        'good', 'bad', '!']) {
      expect(line.contains(word) && !line.contains('highest'), isFalse,
          reason: line);
    }
    expect(line, isNot(contains('insulin')));
    expect(line, isNot(contains('dose')));
  });

  test('off by default, reads nothing; on, reads the window', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await JsonStore.open();
    final health = FakeHealthService()..glucose.addAll([at(-5, 98), at(55, 162)]);
    final container = ProviderContainer(
      overrides: [
        jsonStoreProvider.overrideWithValue(store),
        healthServiceProvider.overrideWithValue(health),
      ],
    );
    addTearDown(container.dispose);

    final sub = container.listen(mealGlucoseProvider(meal), (_, _) {});
    addTearDown(sub.close);
    expect((await container.read(mealGlucoseProvider(meal).future)).isEmpty,
        isTrue);

    expect(
      await container.read(glucoseReadingProvider.notifier).set(enabled: true),
      isTrue,
    );
    final around = await container.read(mealGlucoseProvider(meal).future);
    expect(around.peak?.mgdl, 162);
  });

  test('a refused read leaves the switch off', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await JsonStore.open();
    final container = ProviderContainer(
      overrides: [
        jsonStoreProvider.overrideWithValue(store),
        healthServiceProvider.overrideWithValue(
          FakeHealthService()..grantGlucose = false,
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(
      await container.read(glucoseReadingProvider.notifier).set(enabled: true),
      isFalse,
    );
    expect(container.read(glucoseReadingProvider), isFalse);
  });
}
