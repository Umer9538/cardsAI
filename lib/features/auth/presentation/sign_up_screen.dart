import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/password_strength.dart';
import '../../../core/design/design_canvas.dart';
import '../../../core/providers/providers.dart';
import '../../../data/firebase/firebase_auth_repository.dart';
import '../../../l10n/l10n.dart';
import 'auth_controller.dart';

import 'widgets/auth_scaffold.dart';
import 'widgets/auth_widgets.dart';

/// Sign up — Figma frames `13_Sign Up-Default` (2002:1812) and
/// `14_Sign Up-Fill` (2002:1798). Frame 14 is the same layout with values
/// entered, so it is this screen's filled state rather than a second build.
///
/// The artboard has no Google or Apple buttons; this screen does. Someone
/// who lands on Sign Up from the onboarding's "Get Started" is the person
/// most likely to want one tap instead of a password, and finding the
/// buttons only on Log In meant going back a screen to find them. The block
/// is the same widget Log In uses, under Sign Up, which now follows the form
/// rather than sitting pinned at the artboard's 761 — pinned, the password
/// guide and the provider buttons ran underneath it.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, this.onBack, this.onLogIn, this.onSignedUp});

  final VoidCallback? onBack;
  final VoidCallback? onLogIn;

  /// Receives the address the account was created with, so the verification
  /// screen can address it without the caller having to hold on to it.
  final ValueChanged<String>? onSignedUp;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _passwordError;

  /// Rebuilds the guide on every keystroke. A strength meter that only moves
  /// when the form is submitted is a verdict, not guidance.
  ///
  /// It also **clears a submit-time error once the password is no longer
  /// wrong**. Without that, submitting a bad password and then fixing it left
  /// the red border and the old message sitting directly above a checklist
  /// that had gone fully green and a bar reading "Strong" — the field
  /// contradicting its own guide, telling someone to fix the one thing they
  /// just fixed. Found on a device: the message said the password contained
  /// the name while all three checks were ticked.
  ///
  /// Only ever cleared here, never set. The checklist is the guidance before
  /// submitting; raising an error mid-typing would scold someone for a
  /// password they have not finished writing.
  @override
  void initState() {
    super.initState();
    _password.addListener(() {
      if (_passwordError != null && _check.error == null) {
        setState(() => _passwordError = null);
      } else {
        setState(() {});
      }
    });
  }

  /// The live verdict, judged against the name and email on this same form —
  /// so "Does not contain your name or email" means the one they just typed.
  PasswordCheck get _check =>
      PasswordCheck.of(_password.text, name: _name.text, email: _email.text);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Google or Apple. A new account is made the first time and signed in to
  /// after, so this goes where a finished sign-up goes. Closing the provider's
  /// sheet is a choice and says nothing; any other failure goes under the
  /// email field, as on Log In.
  Future<void> _submitProvider(Future<bool> Function() signIn) async {
    setState(() {
      _nameError = null;
      _emailError = null;
      _passwordError = null;
    });
    final controller = ref.read(authControllerProvider.notifier);
    final ok = await signIn();
    if (!mounted) return;
    if (ok) {
      widget.onSignedUp?.call(ref.read(authStateProvider).value?.email ?? '');
    } else if (controller.errorCode == FirebaseAuthRepository.cancelledCode) {
      controller.clearError();
    } else {
      setState(() => _emailError = controller.errorMessageIn(context.l10n));
    }
  }

  Future<void> _submit() async {
    setState(() {
      _nameError = _name.text.trim().isEmpty
          ? context.l10n.authEnterFullName
          : null;
      _emailError = _email.text.trim().isEmpty
          ? context.l10n.authEnterEmail
          : null;
      // Checked here rather than left to Firebase: Firebase enforces six
      // characters and nothing else, and it only says so after a round trip.
      _passwordError = _password.text.isEmpty
          ? context.l10n.authEnterAPassword
          : passwordCheckError(context.l10n, _check);
    });
    if (_nameError != null || _emailError != null || _passwordError != null) {
      return;
    }

    final controller = ref.read(authControllerProvider.notifier);
    final ok = await controller.signUp(
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (ok) {
      widget.onSignedUp?.call(_email.text.trim());
    } else {
      setState(() {
        final message = controller.errorMessageIn(context.l10n);
        // Route it to the field it is actually about, exactly as the login
        // screen already does. Sending every failure to `_emailError` put
        // "Use at least 6 characters." — a `weak-password` message — under the
        // Email field, with the email outlined in red and the password left
        // looking fine. The person is then told to fix the one thing that was
        // correct.
        final aboutPassword = controller.errorCode == 'weak-password';
        _emailError = aboutPassword ? null : message;
        _passwordError = aboutPassword ? message : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(authControllerProvider).isLoading;

    final guide = _password.text.isNotEmpty;
    final errors = [_nameError, _emailError, _passwordError].nonNulls.length;

    return AuthScaffold(
      onBack: widget.onBack,
      // Not "Create Your Carbs AI Account": at 28pt that is 28 characters
      // against a 388pt box, so "Account" wrapped onto a line the 42pt box
      // cannot show. The brand is already on the screen before this one and on
      // the home screen itself; the verb is what this title has to carry.
      title: context.l10n.authCreateAccount,
      subtitle: context.l10n.authTagline,
      // The form, the password guide while it shows, Sign Up, the provider
      // buttons and the footer, one column from y=254. The artboard's 926
      // holds it until the guide or an error line appears; then it scrolls.
      height: _height(guide: guide, errors: errors),
      wideHeight: _height(guide: guide, errors: errors) - 266,
      children: [
        // One auto-layout column at y=254 with 20pt gaps, so an inline
        // validation message pushes everything below it down as in frame 06.
        Positioned(
          left: 20,
          top: 254,
          width: 388,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                label: context.l10n.authFullName,
                hint: context.l10n.authFullNameHint,
                controller: _name,
                errorText: _nameError,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),
              AuthTextField(
                label: context.l10n.authEmail,
                hint: context.l10n.authEmailHint,
                controller: _email,
                errorText: _emailError,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),
              AuthTextField(
                label: context.l10n.authPassword,
                hint: context.l10n.authPasswordHint,
                controller: _password,
                errorText: _passwordError,
                obscure: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              // Only once there is something to judge, so a freshly opened
              // Sign Up is still the artboard.
              if (guide) ...[
                const SizedBox(height: 12),
                PasswordStrengthGuide(check: _check),
              ],
              const SizedBox(height: 32),
              SizedBox(
                height: 50,
                child: PrimaryButton(
                  label: context.l10n.authSignUp,
                  onPressed: _submit,
                  busy: busy,
                ),
              ),
              const SizedBox(height: 32),
              SocialSignInButtons(
                busy: busy,
                onGoogle: () => _submitProvider(
                  ref.read(authControllerProvider.notifier).signInWithGoogle,
                ),
                onApple: () => _submitProvider(
                  ref.read(authControllerProvider.notifier).signInWithApple,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 25,
                child: AuthFooterLink(
                  text: context.l10n.authHaveAccount,
                  actionText: context.l10n.authLogIn,
                  onTap: widget.onLogIn,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The canvas the column needs: the form from 254, what grows under it, the
  /// button, the provider block and the footer, and room below the footer.
  /// Never less than the artboard. `sign_up_layout_test` holds it to the
  /// rendered column, at the text ceiling, in every state.
  static double _height({required bool guide, required int errors}) => math.max(
    DesignCanvas.designHeight,
    254 +
        _formHeight +
        (guide ? _guideHeight : 0) +
        errors * _errorHeight +
        32 +
        50 +
        32 +
        SocialSignInButtons.height +
        24 +
        25 +
        40,
  );

  /// Three fields and the two gaps between them, at the 1.15x text ceiling.
  static const double _formHeight = 3 * 80 + 2 * 20;

  /// The password guide with the 12 above it, at the text ceiling.
  static const double _guideHeight = 122;

  /// One validation line under a field, at the text ceiling.
  static const double _errorHeight = 26;
}
