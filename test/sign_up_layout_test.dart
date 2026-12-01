import 'package:carbsai/core/design/design_canvas.dart';
import 'package:carbsai/features/auth/presentation/sign_up_screen.dart';
import 'package:carbsai/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:carbsai/l10n/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';

/// Sign Up carries Google and Apple, and its button and footer follow the
/// form instead of sitting pinned at the artboard's 761. That only holds if
/// the canvas it books is tall enough for the column in its tallest state —
/// a canvas shorter than its content clips the footer with nothing thrown —
/// so this renders every state at the 1.15x text ceiling and measures.
void main() {
  setUpAll(loadDesignFonts);

  Future<void> render(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(428, 926);
    tester.platformDispatcher.textScaleFactorTestValue =
        DesignCanvas.maxTextScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final scope = await designScopeBuilder();
    await tester.pumpWidget(
      scope(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: const SignUpScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Fails when the footer — the last thing in the column — is not inside the
  /// canvas, or anything overflowed on the way.
  void expectFits(WidgetTester tester, String state) {
    expect(tester.takeException(), isNull, reason: state);
    final canvas = tester.widget<DesignCanvas>(find.byType(DesignCanvas));
    // Measured from the back button, which sits at the artboard's y=71 and
    // scrolls with everything else, so the figure is a canvas position
    // whatever the scroll offset is.
    final top = tester.getRect(find.byType(BackCircleButton)).top - 71;
    final footer = tester
        .getRect(find.byType(AuthFooterLink))
        .shift(Offset(0, -top));
    final google = tester.getRect(find.byType(SocialButton).first);
    expect(
      footer.bottom,
      lessThanOrEqualTo(canvas.height),
      reason:
          '$state: footer ends at ${footer.bottom}, canvas is '
          '${canvas.height}',
    );
    expect(google.top, greaterThan(0), reason: state);
    // And no long empty scroll under it: the booking tracks the content.
    if (canvas.height > DesignCanvas.designHeight) {
      expect(
        canvas.height - footer.bottom,
        lessThan(80),
        reason: '$state: ${canvas.height - footer.bottom} of empty scroll',
      );
    }
  }

  Future<void> fillPassword(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(2), 'abc');
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> submitEmpty(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(PrimaryButton));
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump(const Duration(milliseconds: 100));
  }

  final platforms = TargetPlatformVariant(const {
    TargetPlatform.android,
    TargetPlatform.iOS,
  });
  bool ios() => defaultTargetPlatform == TargetPlatform.iOS;

  testWidgets('Google, and Apple on iPhone, are offered after Sign Up', (
    tester,
  ) async {
    await render(tester);
    expect(find.byType(SocialSignInButtons), findsOneWidget);
    expect(find.byType(SocialButton), findsNWidgets(ios() ? 2 : 1));
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(
      find.text('Continue with Apple'),
      ios() ? findsOneWidget : findsNothing,
    );
    // The button comes after the form and before the providers.
    final signUp = tester.getRect(find.byType(PrimaryButton));
    final google = tester.getRect(find.byType(SocialButton).first);
    final password = tester.getRect(find.byType(TextField).at(2));
    expect(signUp.top, greaterThan(password.bottom));
    expect(google.top, greaterThan(signUp.bottom));
    expectFits(tester, 'fresh');
  }, variant: platforms);

  testWidgets('the tallest state still fits', (tester) async {
    await render(tester);
    await fillPassword(tester);
    expectFits(tester, 'password guide');
    // A weak password with no name or email: three error lines and the
    // guide at once.
    await submitEmpty(tester);
    expectFits(tester, 'guide and every error');
  }, variant: platforms);

  testWidgets('Urdu, tallest state', (tester) async {
    await render(tester, locale: const Locale('ur'));
    await fillPassword(tester);
    await submitEmpty(tester);
    expectFits(tester, 'Urdu');
  }, variant: platforms);
}
