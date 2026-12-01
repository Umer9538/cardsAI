import 'dart:convert';
import 'dart:io';

import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/nutrition/regional_foods.dart';
import 'package:carbsai/core/repositories/repositories.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> names(String query) =>
    RegionalFood.search(query).map((d) => d.name).toList();

class _Inner implements FoodDatabaseRepository {
  _Inner({this.fail = false});
  final bool fail;

  @override
  Future<FoodItem?> lookupBarcode(String barcode) async => null;

  @override
  Future<List<FoodItem>> search(String query, {int limit = 20}) async {
    if (fail) throw Exception('offline');
    return [
      const FoodItem(id: 'usda', name: 'Rice, white', nutrition: Nutrition()),
    ];
  }
}

void main() {
  test('the dishes people type find the measured plate', () {
    expect(names('kabsa'), contains('Chicken Kabsa'));
    expect(names('chicken kabsa').first, 'Chicken Kabsa');
    expect(names('machboos'), contains('Machboos dajaj'));
    expect(names('chicken machboos').first, 'Machboos dajaj');
    expect(names('hummus'), contains('Hommos'));
    expect(names('luqaimat'), contains('Gemat (luqaimat)'));
    expect(names('harees'), isNotEmpty);
    expect(names('كبسة'), isNotEmpty);
    expect(names('grilled salmon'), isEmpty);
    expect(names(''), isEmpty);
  });

  test('every row is the source file, value for value', () {
    final source =
        jsonDecode(File('tool/gulf_dishes_source.json').readAsStringSync())
            as Map<String, dynamic>;
    final dishes = (source['dishes'] as List).cast<Map<String, dynamic>>();
    final kept = dishes.where((d) => d['flag'] == null).toList();
    expect(RegionalFood.all, hasLength(kept.length));
    for (final (i, row) in kept.indexed) {
      final dish = RegionalFood.all[i];
      expect(dish.name, (row['name_en'] as String).trim());
      expect(dish.kcal, (row['kcal'] as num).toDouble());
      expect(dish.protein, (row['protein'] as num?)?.toDouble());
      expect(dish.carbs, (row['carbs'] as num?)?.toDouble());
      expect(dish.fat, (row['fat'] as num?)?.toDouble());
    }
  });

  test('the rows the sources contradict themselves on are not shipped', () {
    final shipped = RegionalFood.all.map((d) => d.name).toSet();
    for (final name in ['Machboos hamour', 'Kounafa bil jeben', 'Ruwakah']) {
      expect(shipped, isNot(contains(name)));
    }
  });

  test('as a diary item: 100 g, measured, portion still to set', () {
    final item = RegionalFood.search('chicken kabsa').first.toFoodItem();
    expect(item.name, 'Chicken Kabsa (Saudi)');
    expect(item.portionGrams, 100);
    expect(item.source, FoodSource.database);
    expect(item.confidence, FoodConfidence.medium);
  });

  test('first in search, and still there when the network is not', () async {
    final results = await RegionalFoodRepository(_Inner()).search('kabsa');
    expect(results.first.name, contains('Kabsa'));
    expect(results.last.id, 'usda');
    final offline = await RegionalFoodRepository(
      _Inner(fail: true),
    ).search('kabsa');
    expect(offline, isNotEmpty);
    expect(
      () => RegionalFoodRepository(_Inner(fail: true)).search('salmon'),
      throwsException,
    );
  });

  test('both sources are credited on Help', () {
    final text = RegionalFood.credits.map((b) => b.text).join('\n');
    expect(text, contains('Saudi Food Composition Tables'));
    expect(text, contains('Bahrain'));
  });
}
