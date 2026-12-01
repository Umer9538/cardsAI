import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/nutrition/cooking_fat.dart';
import 'package:carbsai/data/local/seed_data.dart';
import 'package:carbsai/features/scan/presentation/scan_controller.dart';
import 'package:carbsai/features/scan/presentation/scan_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';

void main() {
  setUpAll(loadDesignFonts);

  group('CookingFat', () {
    test('one tablespoon is 120 kcal and 13.6 g fat, nothing else', () {
      final item = CookingFat.item(1);
      expect(item.nutrition.calories, 120);
      expect(item.nutrition.fat, 13.6);
      expect(item.nutrition.protein, 0);
      expect(item.nutrition.carbs, 0);
      expect(item.name, 'Oil or ghee, 1 tbsp');
    });

    test('taps grow one row rather than adding rows', () {
      var items = SeedData.scannedFoods;
      items = CookingFat.addSpoon(items);
      items = CookingFat.addSpoon(items);
      items = CookingFat.addSpoon(items);
      final fat = items.where((i) => i.id == CookingFat.id).toList();
      expect(fat, hasLength(1));
      expect(fat.single.name, 'Oil or ghee, 3 tbsp');
      expect(fat.single.nutrition.calories, 360);
      expect(CookingFat.spoonsIn(items), 3);
      expect(items.length, SeedData.scannedFoods.length + 1);
    });

    test('stops at the ceiling', () {
      var items = <FoodItem>[];
      for (var i = 0; i < CookingFat.maxSpoons + 3; i++) {
        items = CookingFat.addSpoon(items);
      }
      expect(CookingFat.spoonsIn(items), CookingFat.maxSpoons);
    });

    test('offered for photos and descriptions, not labels or the database', () {
      expect(CookingFat.offeredFor(ScanInput.photo), isTrue);
      expect(CookingFat.offeredFor(ScanInput.gallery), isTrue);
      expect(CookingFat.offeredFor(ScanInput.text), isTrue);
      expect(CookingFat.offeredFor(ScanInput.barcode), isFalse);
      expect(CookingFat.offeredFor(ScanInput.search), isFalse);
      expect(CookingFat.offeredFor(null), isFalse);
    });
  });

  test('a portion factor applies to the amount after the tap', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final scan = container.read(scanControllerProvider.notifier);
    scan.fromSearch(SeedData.scannedFoods);
    scan.addCookingFat();
    scan.addCookingFat();
    scan.adjustPortion(CookingFat.id, 0.5);
    final fat = container
        .read(scanControllerProvider)
        .value!
        .items
        .singleWhere((i) => i.id == CookingFat.id);
    // Half of two tablespoons, not half of one.
    expect(fat.nutrition.calories, closeTo(120, 0.01));
  });

  testWidgets('the result screen offers it under a photo scan', (tester) async {
    tester.view.physicalSize = const Size(428, 926) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await designScope(
        MaterialApp(
          home: ScanResultScreen(
            result: ScanResult(
              id: 'p',
              capturedAt: DateTime(2026, 11, 30, 13),
              items: SeedData.scannedFoods,
              photoPath: 'assets/images/app/scan_food.webp',
              confidence: FoodConfidence.medium,
              clarifyingQuestion: 'Was this cooked in a little oil or a lot?',
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('+ Oil or ghee'), findsOneWidget);
    // The row and the note under it do not overlap.
    final row = tester.getRect(find.text('+ Oil or ghee'));
    final note = tester.getRect(
      find.text('Was this cooked in a little oil or a lot?'),
    );
    expect(note.top, greaterThanOrEqualTo(row.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('not offered for a barcode', (tester) async {
    tester.view.physicalSize = const Size(428, 926) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await designScope(
        MaterialApp(
          home: ScanResultScreen(
            result: ScanResult(
              id: 'b',
              capturedAt: DateTime(2026, 11, 30, 13),
              items: SeedData.scannedFoods.take(1).toList(),
              input: ScanInput.barcode,
              confidence: FoodConfidence.high,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('+ Oil or ghee'), findsNothing);
  });
}
