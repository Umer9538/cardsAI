import 'package:carbsai/features/onboarding/presentation/how_it_works_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';

/// The demonstration shown once between onboarding and sign-up.
///
/// What is pinned here is what keeps it honest and what keeps it out of the
/// way: the plate is labelled an example at every point, the way out works
/// from the first frame, and someone who has asked for no motion gets the
/// finished state instead of twelve seconds of animation.
void main() {
  setUpAll(loadDesignFonts);

  Future<void> pump(WidgetTester tester, Widget screen,
      {bool reduceMotion = false}) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(428, 926);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await designScope(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the plate is labelled an example from first frame to last', (
    tester,
  ) async {
    for (final at in const [0.0, 0.3, 0.6, 1.0]) {
      await pump(tester, HowItWorksScreen(key: ValueKey(at), preview: at));
      expect(find.text('Example meal'), findsOneWidget, reason: 'at $at');
    }
  });

  testWidgets('Get Started works before the demonstration has finished', (
    tester,
  ) async {
    var finished = 0;
    await pump(tester, HowItWorksScreen(onFinished: () => finished++));
    // Three hundred milliseconds in, of twelve seconds.
    await tester.tap(find.text('Get Started'));
    expect(finished, 1);
    // Let the one-shot run out so no ticker outlives the test.
    await tester.pump(HowItWorksScreen.length);
  });

  testWidgets('the last step shows the correction, and the sum agrees', (
    tester,
  ) async {
    await pump(tester, const HowItWorksScreen(preview: 1));
    expect(find.text('Wrong? Fix it in one tap'), findsOneWidget);
    expect(find.text('1½×'), findsOneWidget);
    // 420 + 240 + 90. A demonstration whose own rows do not add up to its
    // own total is the invented-number problem in miniature.
    expect(find.text('420 kcal'), findsOneWidget);
    expect(find.text('240 kcal'), findsOneWidget);
    expect(find.text('90 kcal'), findsOneWidget);
    expect(find.text('750 kcal'), findsOneWidget);
  });

  testWidgets('before the correction the sum agrees too', (tester) async {
    await pump(tester, const HowItWorksScreen(preview: 0.8));
    expect(find.text('280 kcal'), findsOneWidget);
    expect(find.text('610 kcal'), findsOneWidget);
  });

  testWidgets('reduced motion opens on the finished state', (tester) async {
    await pump(tester, const HowItWorksScreen(), reduceMotion: true);
    expect(find.text('Wrong? Fix it in one tap'), findsOneWidget);
    expect(find.text('750 kcal'), findsOneWidget);
  });

  testWidgets('it makes no claim about speed or accuracy', (tester) async {
    for (final at in const [0.0, 0.3, 0.6, 1.0]) {
      await pump(tester, HowItWorksScreen(key: ValueKey(at), preview: at));
      final words = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => (t.data ?? '').toLowerCase())
          .join(' ');
      for (final banned in const ['accurate', 'exact', 'second', '%', 'instant']) {
        expect(words.contains(banned), isFalse, reason: '"$banned" at $at');
      }
    }
  });
}
