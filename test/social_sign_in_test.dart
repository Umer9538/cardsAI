import 'package:carbsai/core/design/design_canvas.dart';
import 'package:carbsai/features/auth/presentation/login_screen.dart';
import 'package:carbsai/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';

/// Google and Apple on the log-in screen.
///
/// Apple is iPhone-only by decision: Guideline 4.8 requires it there because
/// Google is offered, and Play has no such rule. Google is on both.
///
/// The layout half matters because the buttons live in the form column while
/// Log In is pinned at y=761. Two `Positioned` children that overlap throw
/// nothing, so the overflow sweep cannot see the Apple button sliding under
/// Log In — the worst case being both fields in their error state, which
/// pushes the column 46pt down, at the 1.15x text ceiling.
void main() {
  setUpAll(loadDesignFonts);

  Future<void> pump(
    WidgetTester tester, {
    required TargetPlatform platform,
    double textScale = 1.0,
  }) async {
    debugDefaultTargetPlatformOverride = platform;
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(428, 926);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await designScope(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  testWidgets('Android offers Google and not Apple', (tester) async {
    await pump(tester, platform: TargetPlatform.android);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('iPhone offers Google and Apple together', (tester) async {
    await pump(tester, platform: TargetPlatform.iOS);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the Apple button clears Log In in the worst case', (
    tester,
  ) async {
    await pump(
      tester,
      platform: TargetPlatform.iOS,
      textScale: DesignCanvas.maxTextScale,
    );
    // Submit empty: both fields go to their error state, the tallest the
    // column gets.
    await tester.tap(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Whole buttons, not their labels: a label sits inside its button with
    // room to spare, so comparing labels would pass with the buttons already
    // overlapping.
    final apple = tester.getRect(
      find.ancestor(
        of: find.text('Continue with Apple'),
        matching: find.byType(SocialButton),
      ),
    );
    final logIn = tester.getRect(
      find.ancestor(
        of: find.text('Log In'),
        matching: find.byType(PrimaryButton),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      apple.bottom,
      lessThanOrEqualTo(logIn.top),
      reason: 'Apple button bottom ${apple.bottom.toStringAsFixed(1)} is '
          'under the Log In label at ${logIn.top.toStringAsFixed(1)}',
    );
    debugDefaultTargetPlatformOverride = null;
  });
}
