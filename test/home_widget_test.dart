import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/widget/home_widget_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

Meal meal(double kcal) => Meal(
  id: 'm$kcal',
  eatenAt: DateTime(2026, 11, 30, 13),
  items: [
    FoodItem(id: 'f', name: 'Food', nutrition: Nutrition(calories: kcal)),
  ],
  slot: MealSlot.lunch,
);

void main() {
  test('today in figures', () {
    final snap = WidgetSnapshot.of(
      DailyLog(
        date: DateTime(2026, 11, 30),
        meals: [meal(450), meal(380.4)],
        targets: const Nutrition(calories: 2000),
      ),
    );
    expect(snap.day, '2026-11-30');
    expect(snap.eaten, 830);
    expect(snap.target, 2000);
    expect(snap.left, 1170);
    expect(snap.meals, 2);
    expect(snap.toData(), {
      'day': '2026-11-30',
      'eaten': 830,
      'target': 2000,
      'meals': 2,
    });
  });

  test('over target shows nothing left, not a red minus', () {
    final snap = WidgetSnapshot.of(
      DailyLog(
        date: DateTime(2026, 11, 30),
        meals: [meal(2300)],
        targets: const Nutrition(calories: 2000),
      ),
    );
    expect(snap.left, 0);
    expect(snap.eaten, 2300);
  });

  test('only the camera button opens the camera', () {
    expect(HomeWidgetBridge.isSnap(Uri.parse(HomeWidgetBridge.snapUri)), isTrue);
    expect(HomeWidgetBridge.isSnap(Uri.parse('carbsai://widget/open')), isFalse);
    expect(HomeWidgetBridge.isSnap(null), isFalse);
  });
}
