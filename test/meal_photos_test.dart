import 'dart:io';

import 'package:carbsai/core/photos/meal_photos.dart';
import 'package:flutter_test/flutter_test.dart';

/// A logged meal's photo is moved out of the OS temporary directory, and found
/// again after iOS moves the app's container on an update.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('meal_photos_test');
    MealPhotos.documentsForTesting = '${root.path}/docs-v1';
  });
  tearDown(() {
    MealPhotos.documentsForTesting = null;
    root.deleteSync(recursive: true);
  });

  test('a logged photo is copied out of the temporary directory', () async {
    final temp = File('${root.path}/tmp/scan_1.jpg')
      ..createSync(recursive: true)
      ..writeAsStringSync('jpeg');
    final kept = await MealPhotos.keep(temp.path, mealId: 'meal-1');
    expect(kept, '${root.path}/docs-v1/meal_photos/meal-1.jpg');
    expect(File(kept!).readAsStringSync(), 'jpeg');
    // The temporary one can now go; the meal keeps its photo.
    temp.deleteSync();
    expect(File(kept).existsSync(), isTrue);
  });

  test('URLs, assets and already-kept photos are left alone', () async {
    for (final path in [
      'https://images.openfoodfacts.org/x.jpg',
      'assets/images/app/scan_food.webp',
      '${root.path}/docs-v1/meal_photos/m.jpg',
      null,
    ]) {
      expect(await MealPhotos.keep(path, mealId: 'm'), path);
    }
  });

  test('a path from before an iOS update is found in the new container', () {
    // Kept under v1; the app updated and iOS moved it to v2.
    final moved = File('${root.path}/docs-v2/meal_photos/meal-9.jpg')
      ..createSync(recursive: true);
    MealPhotos.documentsForTesting = '${root.path}/docs-v2';
    expect(
      MealPhotos.resolve('${root.path}/docs-v1/meal_photos/meal-9.jpg'),
      moved.path,
    );
    // Anything else missing is returned as it was, for the caller's fallback.
    expect(MealPhotos.resolve('/gone/scan.jpg'), '/gone/scan.jpg');
  });

  test('deleting the account deletes the kept photos', () async {
    File('${root.path}/docs-v1/meal_photos/a.jpg').createSync(recursive: true);
    await MealPhotos.clear();
    expect(Directory('${root.path}/docs-v1/meal_photos').existsSync(), isFalse);
  });
}
