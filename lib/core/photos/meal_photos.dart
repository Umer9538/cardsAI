import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Where a logged meal's photograph lives, and how to find it again.
///
/// A capture is prepared in the OS **temporary** directory (`ImageCapture`),
/// which iOS and Android are both free to empty whenever they want space. That
/// is right for a scan nobody logs, and wrong for one somebody did: the diary
/// kept a path to a file that could vanish overnight, and a monthly Plate Recap
/// would have holes in it. So when a meal is logged its photo is copied into
/// the app's documents directory, under `meal_photos/`, and the diary keeps
/// that path. Unlogged captures stay temporary, so abandoned scans cost
/// nothing.
///
/// **iOS moves the app's container when the app updates**, so an absolute
/// path written today can point at last version's directory tomorrow.
/// [resolve] repairs that: a missing path that was ever under `meal_photos/`
/// is looked up again under the current documents directory by its file name.
abstract final class MealPhotos {
  static const String folder = 'meal_photos';

  static String? _documents;

  /// Reads the documents directory once, so [resolve] can answer
  /// synchronously while a list scrolls. Called from `main()`.
  static Future<void> init() async {
    try {
      _documents = (await getApplicationDocumentsDirectory()).path;
    } catch (error) {
      debugPrint('documents directory unavailable: $error');
    }
  }

  /// For tests: pretend the documents directory is [path].
  @visibleForTesting
  static set documentsForTesting(String? path) => _documents = path;

  /// A path that exists now, or [path] unchanged when there is nothing better.
  static String resolve(String path) {
    if (path.startsWith('http') || path.startsWith('assets/')) return path;
    if (File(path).existsSync()) return path;
    final documents = _documents;
    final marker = '/$folder/';
    final at = path.lastIndexOf(marker);
    if (documents == null || at < 0) return path;
    return '$documents/$folder/${path.substring(at + marker.length)}';
  }

  /// Copies a logged meal's temporary photo into [folder] as `[mealId].jpg`
  /// and returns the new path. Anything that is not a local file — a packshot
  /// URL, an asset, nothing — comes back unchanged, and so does a failed copy:
  /// a meal is never refused for its photo.
  static Future<String?> keep(String? path, {required String mealId}) async {
    if (path == null ||
        path.startsWith('http') ||
        path.startsWith('assets/') ||
        path.contains('/$folder/')) {
      return path;
    }
    // Read once at start-up by [init]. Unknown means there is nowhere
    // durable to put it, and the meal keeps its temporary path.
    final documents = _documents;
    if (documents == null) return path;
    try {
      final dir = Directory('$documents/$folder');
      if (!dir.existsSync()) await dir.create(recursive: true);
      final kept = await File(path).copy('${dir.path}/$mealId.jpg');
      return kept.path;
    } catch (error) {
      debugPrint('meal photo not kept: $error');
      return path;
    }
  }

  /// Deletes every kept photo. On account deletion: they are that person's
  /// meals, and the next account on this phone has no business with them.
  static Future<void> clear() async {
    final documents = _documents;
    if (documents == null) return;
    try {
      final dir = Directory('$documents/$folder');
      if (dir.existsSync()) await dir.delete(recursive: true);
    } catch (error) {
      debugPrint('meal photos not cleared: $error');
    }
  }
}
