import 'package:carbsai/core/app_config.dart';
import 'package:carbsai/core/providers/providers.dart';
import 'package:carbsai/data/local/json_store.dart';
import 'package:carbsai/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Folding an iPhone Duo mid-use must not cost the person their place.
///
/// Apple's guidance: "a fold can resize your app in the middle of a session".
/// This puts the app somewhere with state worth losing — the log-in form with
/// an address typed into it — then waits for a person to fold the device, and
/// again to unfold it, and checks after each that it is still the same screen
/// with the same text in it.
///
///     flutter test integration_test/duo_fold_test.dart \
///       -d <duo-simulator-udid> --dart-define=BACKEND=local
///
/// It cannot fold the device itself: neither `simctl` nor Flutter can. The
/// `>>> FOLD NOW` and `>>> UNFOLD NOW` lines are the cue for whoever is at
/// Device Hub, and each wait gives up after five minutes rather than hanging.
Future<void> _settle(WidgetTester tester, [int frames = 40]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Size _window(WidgetTester tester) =>
    tester.view.physicalSize / tester.view.devicePixelRatio;

/// Pumps until the window changes size, then a little longer so the resize
/// has finished laying out. Returns the new size, or null on timeout.
Future<Size?> _awaitResize(WidgetTester tester, Size from) async {
  for (var i = 0; i < 3000; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    final now = _window(tester);
    if ((now.width - from.width).abs() > 1 ||
        (now.height - from.height).abs() > 1) {
      await _settle(tester, 30);
      return _window(tester);
    }
  }
  return null;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('folding and unfolding keeps the screen and what was typed',
      (tester) async {
    final store = await JsonStore.open();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          jsonStoreProvider.overrideWithValue(store),
          backendProvider.overrideWithValue(AppBackend.local),
        ],
        child: const CarbsaiApp(),
      ),
    );
    await _settle(tester, 120);

    // Through onboarding and the demonstration to log in.
    for (var page = 1; page <= 2; page++) {
      await tester.tap(find.text('Next').first);
      await _settle(tester);
    }
    await tester.tap(find.text('Get\nStarted').first);
    await _settle(tester, 30);
    await tester.tap(find.text('Get Started'));
    await _settle(tester);

    const typed = 'still-here@example.com';
    await tester.enterText(find.byType(TextField).at(0), typed);
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester, 20);

    Future<void> expectSamePlace(String after) async {
      expect(find.text('Welcome Back to Carbs AI'), findsOneWidget,
          reason: 'not on the log-in screen any more after $after');
      expect(find.text(typed), findsOneWidget,
          reason: 'the typed address was lost after $after');
      expect(tester.takeException(), isNull, reason: 'an error after $after');
      debugPrint('>>> OK after $after: same screen, address kept');
    }

    final before = _window(tester);
    debugPrint('>>> READY at ${before.width.toInt()}x${before.height.toInt()}');
    debugPrint('>>> FOLD NOW');
    final folded = await _awaitResize(tester, before);
    expect(folded, isNotNull, reason: 'the device was not folded in time');
    debugPrint('>>> RESIZED to ${folded!.width.toInt()}x${folded.height.toInt()}');
    await expectSamePlace('folding');

    debugPrint('>>> UNFOLD NOW');
    final unfolded = await _awaitResize(tester, folded);
    expect(unfolded, isNotNull, reason: 'the device was not unfolded in time');
    debugPrint(
        '>>> RESIZED to ${unfolded!.width.toInt()}x${unfolded.height.toInt()}');
    await expectSamePlace('unfolding');
    debugPrint('>>> FOLD TEST DONE');
  });
}
