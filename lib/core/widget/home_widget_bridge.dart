import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../models/models.dart';

/// What the home-screen widget shows: today's calories against the target,
/// and how many meals are in. Nothing else — the widget is a glance and a way
/// in, not a second Home.
///
/// Why a widget at all: logging effort and forgetting are the two biggest
/// reasons people stop tracking (Krebs & Duncan 2015: 44.5% quit over data
/// entry time; Cordeiro et al.: forgetting is the most-cited missed entry).
/// A widget answers both from the home screen — the day's number without
/// opening anything, and the camera one tap away.
///
/// Pure, so `home_widget_test` pins the figures; [HomeWidgetBridge] is the
/// part that ends at the platform.
@immutable
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.day,
    required this.eaten,
    required this.target,
    required this.meals,
    this.labels = const {},
  });

  factory WidgetSnapshot.of(
    DailyLog log, {
    Map<String, String> labels = const {},
  }) => WidgetSnapshot(
    day: _day(log.date),
    eaten: log.consumed.calories.round(),
    target: log.targets.calories.round(),
    meals: log.meals.length,
    labels: labels,
  );

  /// The widget's words in the app's language, written beside the figures —
  /// the native widgets cannot read the app's translations, and fall back to
  /// English when a key is missing. Keys: `label_caption` ("kcal left of
  /// 2,000"), `label_meals` (today's line), `label_none` (a day with nothing
  /// logged, which is also what a stale snapshot shows), `label_start`.
  final Map<String, String> labels;

  /// `2026-11-30`. The widget compares it with its own clock, so a snapshot
  /// left over from yesterday reads as a fresh day — nothing eaten, the whole
  /// target left — rather than yesterday's total on this morning's screen.
  final String day;
  final int eaten;
  final int target;
  final int meals;

  /// Calories left, never negative. Over target is not drawn as a red minus:
  /// the widget says how much is eaten and stops there, as Home does.
  int get left => (target - eaten).clamp(0, target);

  Map<String, Object> toData() => {
    'day': day,
    'eaten': eaten,
    'target': target,
    'meals': meals,
    ...labels,
  };

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is WidgetSnapshot &&
      other.day == day &&
      other.eaten == eaten &&
      other.target == target &&
      other.meals == meals &&
      mapEquals(other.labels, labels);

  @override
  int get hashCode =>
      Object.hash(day, eaten, target, meals, Object.hashAllUnordered(
        labels.entries.map((e) => '${e.key}=${e.value}'),
      ));
}

/// Hands [WidgetSnapshot]s to the platform widgets and reports taps on them.
class HomeWidgetBridge {
  const HomeWidgetBridge();

  /// Shared with the iOS widget extension; must match both entitlements.
  static const String appGroup = 'group.com.carbsai.app';

  /// The iOS widget's `kind` and the Android provider's class name.
  static const String iOSKind = 'CarbsWidget';
  static const String androidProvider = 'com.carbsai.app.CarbsWidgetProvider';

  /// The URI the widget's camera button opens.
  static const String snapUri = 'carbsai://widget/snap?homeWidget';

  Future<void> init() async {
    try {
      await HomeWidget.setAppGroupId(appGroup);
    } catch (error) {
      debugPrint('home widget unavailable: $error');
    }
  }

  /// Writes [snapshot] and asks every placed widget to redraw. Never throws:
  /// a widget that could not be refreshed must not fail a logged meal.
  Future<void> publish(WidgetSnapshot snapshot) async {
    try {
      for (final entry in snapshot.toData().entries) {
        await HomeWidget.saveWidgetData(entry.key, entry.value);
      }
      await HomeWidget.updateWidget(
        iOSName: iOSKind,
        qualifiedAndroidName: androidProvider,
      );
    } catch (error) {
      debugPrint('home widget not refreshed: $error');
    }
  }

  /// Taps on the widget while the app runs, and the one that launched it.
  Stream<Uri?> get taps => HomeWidget.widgetClicked;
  Future<Uri?> launchTap() async {
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } catch (_) {
      return null;
    }
  }

  /// Whether [uri] is the camera button rather than the widget's body.
  static bool isSnap(Uri? uri) =>
      uri != null && uri.host == 'widget' && uri.path == '/snap';
}

/// For tests and platforms without widgets: records, draws nothing.
class NoHomeWidgetBridge extends HomeWidgetBridge {
  NoHomeWidgetBridge();

  final List<WidgetSnapshot> published = [];

  @override
  Future<void> init() async {}

  @override
  Future<void> publish(WidgetSnapshot snapshot) async =>
      published.add(snapshot);

  @override
  Stream<Uri?> get taps => const Stream.empty();

  @override
  Future<Uri?> launchTap() async => null;
}
