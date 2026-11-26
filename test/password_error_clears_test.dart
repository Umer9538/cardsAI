import 'package:carbsai/features/auth/presentation/sign_up_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';

/// A fixed password must stop being flagged the moment it is fixed.
///
/// Found on a Pixel 4a, walking the app before a TestFlight build. Submitting
/// a password containing the typed name raised "Do not use your name or email
/// in your password" — correctly. Replacing it with a strong, unrelated one
/// turned all three checks green and the bar to "Strong", and left the red
/// border and that message sitting directly above them. The field contradicted
/// its own guide and told the person to fix the thing they had just fixed.
///
/// The cause was that `_passwordError` was written only by `_submit()`, while
/// the keystroke listener rebuilt the live guide and never touched it.
/// `ResetPasswordScreen` had the identical defect.
///
/// No network is reached: `_submit()` returns before calling the controller
/// whenever a field error is set, which is exactly the path under test.
void main() {
  setUpAll(loadDesignFonts);

  const nameField = 'Enter Full Name';
  const emailField = 'Enter Email';
  const passwordField = 'Enter Password';
  const personalError = 'Do not use your name or email in your password';

  Finder byHint(String hint) => find.ancestor(
        of: find.text(hint),
        matching: find.byType(TextField),
      );

  testWidgets('the password error clears once the password is fixed', (
    tester,
  ) async {
    // The default 800x600 test view puts the Sign Up button below the fold,
    // where it cannot be tapped. Tall enough that nothing needs scrolling.
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(428, 1100);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      await designScope(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: SignUpScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.enterText(byHint(nameField), 'Device');
    await tester.enterText(byHint(emailField), 'someone@example.com');
    // Contains the name, so the personal-words rule fires.
    await tester.enterText(byHint(passwordField), 'DeviceLongPass9');
    await tester.pump();

    await tester.tap(find.text('Sign Up').last);
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text(personalError),
      findsOneWidget,
      reason: 'submitting a password containing the name must flag it',
    );

    // Now fix it. Nothing is submitted — the guide alone should settle.
    await tester.enterText(byHint(passwordField), 'Kx9mPq2vLw7t');
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text(personalError),
      findsNothing,
      reason: 'the error outlived the problem: it still accused the password '
          'of containing the name after the name was taken out of it',
    );
  });
}
