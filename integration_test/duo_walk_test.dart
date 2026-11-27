import 'package:carbsai/core/app_config.dart';
import 'package:carbsai/core/providers/providers.dart';
import 'package:carbsai/data/local/json_store.dart';
import 'package:carbsai/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Walks the real app end to end on whichever screen of an iPhone Duo it is
/// running on — folded (outer) or open (inner) — and stops on every screen
/// long enough to be photographed from outside.
///
///     flutter test integration_test/duo_walk_test.dart \
///       -d <duo-simulator-udid> --dart-define=BACKEND=local
///
/// The Duo's two screens are shapes no phone in the unit-test sweep has: the
/// outer one is wide and short, the inner one reports itself like an iPad. The
/// unit sweep proves nothing overflows; only the device proves the control you
/// must press is on the glass. Each `>>> SCREEN` line is the cue the capture
/// script waits for.
///
/// The bounded pumps matter: the splash, onboarding art and the how-it-works
/// demonstration all animate, and `pumpAndSettle` on a screen that never
/// settles hangs until the timeout.
Finder _asset(String name) => find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == name,
    );

Future<void> _settle(WidgetTester tester, [int frames = 40]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

final List<String> _problems = [];

/// Records whether [finder] is on the glass without scrolling. If it is not,
/// the walk notes it as a problem and scrolls it into view, so one finding
/// does not hide every screen after it.
Future<void> _reach(WidgetTester tester, Finder finder, String what) async {
  expect(finder, findsWidgets, reason: '$what is not in the tree at all');
  bool inside() {
    final box = tester.renderObject<RenderBox>(finder.first);
    final at = box.localToGlobal(Offset.zero);
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    return at.dy >= -0.5 &&
        at.dy + box.size.height <= size.height + 0.5 &&
        at.dx >= -0.5 &&
        at.dx + box.size.width <= size.width + 0.5;
  }

  if (inside()) {
    debugPrint('>>> CHECK $what on screen');
    return;
  }
  _problems.add(what);
  debugPrint('>>> CHECK $what BELOW THE FOLD');
  final scrollable = find.byType(Scrollable);
  if (scrollable.evaluate().isNotEmpty) {
    await tester.scrollUntilVisible(finder.first, 200,
        scrollable: scrollable.first);
    await tester.pump();
  }
}

/// Announces a screen, then holds it still for the camera.
Future<void> _shoot(WidgetTester tester, String name) async {
  debugPrint('>>> SCREEN $name');
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the whole app, on this Duo screen', (tester) async {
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
    await _settle(tester, 120); // past the splash hold

    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    final pad = tester.view.padding;
    final ratio = tester.view.devicePixelRatio;
    debugPrint('>>> DISPLAY ${size.width.toInt()}x${size.height.toInt()} '
        'safe area L${(pad.left / ratio).round()} T${(pad.top / ratio).round()} '
        'R${(pad.right / ratio).round()} B${(pad.bottom / ratio).round()}');

    // Onboarding.
    for (var page = 1; page <= 2; page++) {
      await _shoot(tester, 'onboarding-$page');
      await _reach(tester, find.text('Next'), 'onboarding $page Next');
      await tester.tap(find.text('Next').first);
      await _settle(tester);
    }
    await _shoot(tester, 'onboarding-3');
    await _reach(tester, find.text('Get\nStarted'), 'Get Started');
    await tester.tap(find.text('Get\nStarted').first);
    await _settle(tester, 30);

    // The how-it-works demonstration: photographed mid-run and finished.
    await _shoot(tester, 'demo-start');
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _shoot(tester, 'demo-end');
    await _reach(tester, find.text('Get Started'), 'demo Get Started');
    await tester.tap(find.text('Get Started'));
    await _settle(tester);

    // Log in, as the local backend accepts anything.
    await _shoot(tester, 'login');
    await _reach(tester, find.text('Log In'), 'Log In');
    await tester.enterText(find.byType(TextField).at(0), 'duo@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'duo-test-pass');
    // Put the keyboard away first, as a person would: with it up on the
    // folded screen, Log In is underneath it.
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester, 20);
    await _reach(tester, find.text('Log In'), 'Log In after typing');
    await tester.tap(find.text('Log In'));
    await _settle(tester, 60);

    // The goal quiz: its first step, then skipped.
    if (find.text('Skip').evaluate().isNotEmpty) {
      await _shoot(tester, 'quiz');
      await _reach(tester, find.text('Skip'), 'quiz Skip');
      await tester.tap(find.text('Skip'));
      await _settle(tester, 60);
    }

    // Home and every tab.
    await _shoot(tester, 'home');
    for (final (icon, name) in const [
      ('assets/images/app/nav_analysis.png', 'analysis'),
      ('assets/images/app/nav_diets.png', 'diets'),
      ('assets/images/app/nav_settings.png', 'settings'),
      ('assets/images/app/nav_home.png', 'home-again'),
    ]) {
      await _reach(tester, _asset(icon), '$name tab button');
      await tester.tap(_asset(icon).first, warnIfMissed: false);
      await _settle(tester, 30);
      await _shoot(tester, name);
    }

    debugPrint('>>> WALK DONE, problems: ${_problems.isEmpty ? 'none' : _problems.join(', ')}');
    expect(_problems, isEmpty, reason: 'controls below the fold');
  });
}
