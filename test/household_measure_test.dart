import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/nutrition/household_measure.dart';
import 'package:carbsai/features/scan/presentation/widgets/item_edit_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';

List<String> labels(String name) =>
    HouseholdMeasure.forFood(name).map((m) => m.label).toList();

void main() {
  setUpAll(loadDesignFonts);

  test('flatbreads count by the piece', () {
    expect(labels('Roti'), ['1 roti', '2 roti', '3 roti']);
    expect(labels('Chapatis, whole wheat'), ['1 roti', '2 roti', '3 roti']);
    expect(labels('Aloo paratha'), ['1 paratha', '2 paratha']);
    expect(labels('Garlic naan'), ['1 naan', '2 naan']);
    expect(HouseholdMeasure.forFood('Roti').first.grams, 40);
  });

  test('rice dishes by the cup, before anything in them matches', () {
    expect(labels('Chicken biryani'), ['½ cup', '1 cup', '2 cups']);
    expect(labels('Lamb mandi'), ['½ cup', '1 cup', '2 cups']);
    expect(labels('Kabsa'), ['½ cup', '1 cup', '2 cups']);
    expect(HouseholdMeasure.forFood('Plain rice')[1].grams, 160);
  });

  test('wet dishes by the katori', () {
    expect(labels('Daal tarka'), ['½ katori', '1 katori', '2 katori']);
    expect(labels('Chicken karahi'), ['½ katori', '1 katori', '2 katori']);
    expect(labels('Hummus'), ['½ katori', '1 katori', '2 katori']);
    expect(HouseholdMeasure.forFood('Chana masala')[1].grams, 150);
  });

  test('drinks and dates', () {
    expect(labels('Karak chai'), ['1 cup', '2 cups', '3 cups']);
    expect(labels('Mango lassi'), ['1 glass', '2 glasses']);
    expect(labels('Dates'), ['1 date', '3 dates', '5 dates']);
  });

  test('the false friends stay out', () {
    expect(labels('Sugar, 1 teaspoon'), isEmpty);
    expect(labels('Milk chocolate'), isEmpty);
    expect(labels('Rice flour'), isEmpty);
    expect(labels('Grilled chicken breast'), isEmpty);
    expect(labels('Banana'), isEmpty);
    expect(labels('Full fat yogurt'), ['½ katori', '1 katori', '2 katori']);
  });

  testWidgets('tapping a measure sets the weight and rescales', (tester) async {
    tester.view.physicalSize = const Size(428, 926) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    ItemEdit? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                saved = await showModalBottomSheet<ItemEdit>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => const ItemEditSheet(
                    food: FoodItem(
                      id: 'r',
                      name: 'Roti',
                      nutrition: Nutrition(
                        calories: 120,
                        protein: 4,
                        carbs: 24,
                        fat: 1,
                      ),
                      portionGrams: 40,
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 roti · 120 g'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved?.grams, 120);
    expect(saved?.nutrition.calories, 360);
    expect(tester.takeException(), isNull);
  });
}
