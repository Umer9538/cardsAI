import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/providers.dart';
import '../../../core/repositories/repositories.dart';
import '../../../core/photos/meal_photos.dart';
import '../../../l10n/l10n.dart';

/// Drives the auth screens' submit buttons.
///
/// Every method returns a bool rather than throwing, so a screen can navigate
/// on success without a try/catch around the call; the failure message is read
/// from [errorMessage]. The `AsyncValue` state carries the in-flight flag the
/// buttons disable on.
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// The message to show under the form, or null when there is nothing wrong.
  ///
  /// Anything that is not a [RepositoryException] is a bug, so it gets a
  /// generic message rather than leaking an internal error to the user.
  String? get errorMessage =>
      errorMessageIn(lookupAppLocalizations(const Locale('en')));

  /// [errorMessage] with the generic fallback in the reader's language. The
  /// repository's own sentences stay as they are.
  String? errorMessageIn(AppLocalizations l10n) {
    final error = state.error;
    if (error == null) return null;
    return error is RepositoryException
        ? ContentText.of(error.message, l10n.localeName)
        : l10n.authGenericError;
  }

  /// The repository's code for the current failure, so a screen can put the
  /// message under the field it is about.
  ///
  /// Null for anything that is not a [RepositoryException], for the same
  /// reason [errorMessage] has a fallback: a cast here would throw a
  /// `TypeError` on exactly the failures nobody translated, which is the
  /// worst possible moment to add a second one.
  String? get errorCode {
    final error = state.error;
    return error is RepositoryException ? error.code : null;
  }

  Future<bool> signIn({required String email, required String password}) =>
      _run(
        () => ref
            .read(authRepositoryProvider)
            .signIn(email: email, password: password),
      );

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) => _run(
    () => ref
        .read(authRepositoryProvider)
        .signUp(name: name, email: email, password: password),
  );

  Future<bool> signInWithGoogle() =>
      _run(() => ref.read(authRepositoryProvider).signInWithGoogle());

  Future<bool> signInWithApple() =>
      _run(() => ref.read(authRepositoryProvider).signInWithApple());

  Future<bool> sendPasswordReset(String email) =>
      _run(() => ref.read(authRepositoryProvider).sendPasswordReset(email));

  Future<bool> sendEmailOtp() =>
      _run(() => ref.read(authRepositoryProvider).sendEmailOtp());

  Future<bool> verifyCode(String code) =>
      _run(() => ref.read(authRepositoryProvider).verifyCode(code));

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _run(
    () => ref
        .read(authRepositoryProvider)
        .changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
  );

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(null);
  }

  /// Returns false if the deletion failed, leaving the reason in [state].
  ///
  /// This used to swallow both. Deletion can genuinely fail — an expired
  /// session, no network — and a Delete button that silently does nothing on a
  /// screen the user is then thrown out of is the worst possible version of
  /// this feature.
  Future<bool> deleteAccount() => _run(() async {
    await ref.read(authRepositoryProvider).deleteAccount();
    // The photos kept on this phone are that person's meals too.
    await MealPhotos.clear();
  });

  /// Clears a stale message when the user edits the form.
  void clearError() {
    if (state.hasError) state = const AsyncData(null);
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    state = result;
    return !result.hasError;
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);
