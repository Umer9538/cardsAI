import 'dart:async';
import 'dart:io' show Platform;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/models/models.dart';
import '../../core/repositories/repositories.dart';
import '../worker/worker_endpoints.dart';
import 'google_sign_in_config.dart';
import 'firebase_push_registration.dart';

/// Firebase Auth behind the app's own [AuthRepository] contract.
///
/// The contract exists so screens never see a `FirebaseAuthException`. Every
/// failure is translated to a [RepositoryException] carrying a sentence a
/// person can act on — see [_translate], which is also where a project with
/// its sign-in providers still switched off gets a message that says so
/// rather than "operation-not-allowed".
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(
    this._auth,
    this._firestore,
    this._functions,
    this._profiles,
  );

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;
  final ProfileRepository _profiles;

  /// Subcollections under `users/{uid}` the client is allowed to clear.
  ///
  /// Deleting a document in Firestore does *not* delete its subcollections —
  /// they survive as orphans, invisible in the console but still billed and
  /// still returned by a collection-group query. They must be enumerated.
  ///
  /// This is the fallback path only. It is deliberately incomplete: the rules
  /// deny client writes to `scans`, `quota`, `subscription` and `private/**`,
  /// so no client can finish the job. [deleteAccount] asks the Worker first,
  /// which has the service-account authority to delete all of it.
  static const List<String> _subcollections = [
    'meals',
    'plans',
    'weights',
    'notifications',
    'prefs',
  ];

  UserProfile? _current;

  @override
  Stream<UserProfile?> authStateChanges() async* {
    await for (final user in _auth.authStateChanges()) {
      if (user == null) {
        _current = null;
        yield null;
        continue;
      }
      // The stored profile is authoritative for name and goals; the Firebase
      // user only knows what the provider told it.
      final stored = await _profiles.load();
      _current = stored ?? await _profiles.save(_profileFrom(user));
      yield _current;
    }
  }

  @override
  UserProfile? get currentUser => _current;

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _guard(
      () => _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );
    return _establish(credential.user!);
  }

  @override
  Future<UserProfile> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (name.trim().isEmpty) {
      throw const RepositoryException('Enter your name.', code: 'invalid-name');
    }

    final credential = await _guard(
      () => _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );

    // Set before the profile is written, so the display name is present the
    // first time anything reads the user back.
    await credential.user!.updateDisplayName(name.trim());
    return _establish(credential.user!, name: name.trim());
  }

  /// The code a screen checks to stay quiet. Closing the account picker is a
  /// choice, not a failure, and an error under the form for it would read as
  /// the app scolding someone for changing their mind.
  static const String cancelledCode = 'sign-in-cancelled';

  bool _googleReady = false;

  /// `initialize` must run exactly once before anything else on
  /// [GoogleSignIn.instance], and it is deferred to first use rather than done
  /// at launch: most people sign in with an email, and a plugin that wakes
  /// Credential Manager on every cold start costs them time for nothing.
  Future<void> _initGoogle() async {
    if (_googleReady) return;
    await GoogleSignIn.instance.initialize(
      clientId: !kIsWeb && Platform.isIOS ? GoogleSignInConfig.iosClientId : null,
      serverClientId: GoogleSignInConfig.webClientId,
    );
    _googleReady = true;
  }

  @override
  Future<UserProfile> signInWithGoogle() async {
    await _initGoogle();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const RepositoryException('', code: cancelledCode);
      }
      // The two configuration codes mean a fingerprint or client id is
      // missing, which nobody using the app can fix — but the description is
      // what a developer reading the crash or the log needs, so keep it.
      debugPrint('Google sign-in failed: ${e.code.name} ${e.description}');
      throw RepositoryException(
        'Google sign-in did not finish. Please try again, or use your email.',
        code: 'google-${e.code.name}',
      );
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      // Seen when the web client id is missing on Android: the picker
      // succeeds and returns no token. Say so rather than sending Firebase
      // a credential it will reject with a less useful message.
      throw const RepositoryException(
        'Google sign-in did not finish. Please try again, or use your email.',
        code: 'google-no-id-token',
      );
    }

    final credential = await _guard(
      () => _auth.signInWithCredential(
        fb.GoogleAuthProvider.credential(idToken: idToken),
      ),
    );
    return _establish(credential.user!);
  }

  /// iPhone only, by decision. Guideline 4.8 obliges Sign in with Apple on
  /// iOS because Google is offered there; Play has no such rule, and Apple on
  /// Android needs a Services ID and a key in Apple's portal that do not
  /// exist yet. The button is not shown off iOS, so reaching this there is a
  /// bug — answered with a sentence rather than a crash.
  @override
  Future<UserProfile> signInWithApple() async {
    if (kIsWeb || !Platform.isIOS) {
      throw const RepositoryException(
        'Sign in with Apple is available on iPhone.',
        code: 'provider-unavailable',
      );
    }
    final provider = fb.AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');
    final credential = await _guardApple(
      () => _auth.signInWithProvider(provider),
    );
    return _establish(credential.user!);
  }

  /// [_guard], plus the cancel that Apple's sheet reports. The native flow
  /// surfaces it as a [fb.FirebaseAuthException] whose code or message
  /// carries "cancel" or Apple's error 1001, depending on the iOS release.
  Future<T> _guardApple<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on fb.FirebaseAuthException catch (e) {
      final said = '${e.code} ${e.message ?? ''}'.toLowerCase();
      if (said.contains('cancel') || said.contains('1001')) {
        throw const RepositoryException('', code: cancelledCode);
      }
      throw RepositoryException(_translate(e), code: e.code);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) => _guard(
        () => _auth.sendPasswordResetEmail(email: email.trim()),
      );

  /// Firebase's own email verification is a *link*, not a code, which the
  /// artboard's six-box screen cannot express. So the codes are ours: minted,
  /// emailed and checked by the `sendEmailOtp` / `verifyEmailOtp` functions,
  /// which record the result on the Firebase user so `emailVerified` stays the
  /// single source of truth.
  @override
  Future<void> sendEmailOtp() => _callFunction('sendEmailOtp');

  @override
  Future<void> verifyCode(String code) async {
    if (!RegExp(r'^\d{6}$').hasMatch(code.trim())) {
      throw const RepositoryException(
        'Enter the 6-digit code.',
        code: 'invalid-code',
      );
    }
    await _callFunction('verifyEmailOtp', {'code': code.trim()});

    // The ID token still says unverified until it is refreshed, and anything
    // keying on emailVerified would read a stale value for up to an hour.
    await _auth.currentUser?.reload();
  }

  /// Codes raised by the function itself, whose `message` we wrote and can
  /// show verbatim.
  ///
  /// Everything else is the transport failing — a function that is not
  /// deployed, no network, a cold-start timeout — and its `message` is a raw
  /// status like "NOT_FOUND", which must never reach a person.
  static const Set<String> _ourCodes = {
    'invalid-argument',
    'failed-precondition',
    'resource-exhausted',
    'deadline-exceeded',
    'not-found',
    'already-exists',
    'permission-denied',
  };

  Future<void> _callFunction(
    String name, [
    Map<String, dynamic> payload = const {},
  ]) async {
    try {
      await _functions.workerCallable(name).call<Object?>(payload);
    } on FirebaseFunctionsException catch (e) {
      throw RepositoryException(_describe(e), code: e.code);
    }
  }

  static String _describe(FirebaseFunctionsException e) {
    final message = e.message;
    if (!looksLikeAStatusCode(message) && _ourCodes.contains(e.code)) {
      return message!;
    }

    return switch (e.code) {
      'unauthenticated' => 'Sign in and try again.',
      'unavailable' || 'internal' =>
        'We could not reach the server. Check your connection and try again.',
      'not-found' =>
        'That feature is not available yet. Please try again later.',
      'deadline-exceeded' => 'That took too long. Please try again.',
      _ => 'Something went wrong. Please try again.',
    };
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const RepositoryException(
        'You need to be signed in to change your password.',
        code: 'not-signed-in',
      );
    }

    // Firebase requires a recent sign-in for this. Re-authenticating with the
    // supplied current password satisfies that without a second prompt —
    // except on the reset path, which has no current password and relies on
    // the emailed link having signed the user in moments earlier.
    if (currentPassword.isNotEmpty && user.email != null) {
      await _guard(
        () => user.reauthenticateWithCredential(
          fb.EmailAuthProvider.credential(
            email: user.email!,
            password: currentPassword,
          ),
        ),
      );
    }

    await _guard(() => user.updatePassword(newPassword));
  }

  @override
  Future<void> signOut() async {
    // Google keeps its own session. Without signing out of it, the next
    // "Continue with Google" skips the account picker and signs straight back
    // into the same account, which on a shared phone is the wrong person.
    if (_googleReady) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (e) {
        debugPrint('Google sign-out failed: $e');
      }
    }
    // Before the session ends: removing this phone's push registration is a
    // write that needs it, and a shared phone must not go on receiving the
    // previous person's weekly report.
    await FirebasePushRegistration.shared.forget();
    await _auth.signOut();
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Sign in with Apple has to be revoked, not just forgotten. Apple requires
    // an app offering it to revoke the user's tokens when the account is
    // deleted, and review checks — otherwise the app stays listed under
    // "Apps Using Apple ID" in the person's settings after the account is
    // gone. Revoking needs a fresh authorization code, and the only source of
    // one is Apple's sheet, so the person confirms once more. Done before
    // anything is deleted: a cancel here must leave the account whole.
    final viaApple = user.providerData.any((p) => p.providerId == 'apple.com');
    if (viaApple && !kIsWeb && Platform.isIOS) {
      final fb.UserCredential reauth;
      try {
        reauth = await _guardApple(
          () => user.reauthenticateWithProvider(fb.AppleAuthProvider()),
        );
      } on RepositoryException catch (e) {
        throw RepositoryException(
          e.code == cancelledCode
              ? 'Deleting an account made with Apple needs one more '
                  'confirmation from Apple. Nothing has been deleted.'
              : e.message,
          code: e.code,
        );
      }
      final code = reauth.additionalUserInfo?.authorizationCode;
      if (code != null) {
        try {
          await _auth.revokeTokenWithAuthorizationCode(code);
        } catch (e) {
          // Not a reason to keep someone's data they asked to have deleted.
          // The deletion below still removes the Firebase account, which ends
          // the app's use of the Apple identity either way.
          debugPrint('Apple token revocation failed: $e');
        }
      }
    }

    // A Google account is disconnected for the same reason, so the app stops
    // appearing in the person's Google account connections. Best effort.
    if (user.providerData.any((p) => p.providerId == 'google.com')) {
      try {
        await _initGoogle();
        await GoogleSignIn.instance.disconnect();
      } catch (e) {
        debugPrint('Google disconnect failed: $e');
      }
    }

    // The Worker does the real deletion. It holds the service-account token,
    // so it reaches the four subcollections the rules keep from every client
    // — `scans`, `quota`, `subscription`, `private/**` — and it removes the
    // account through the Identity Toolkit admin API, which has no
    // `requires-recent-login` rule. On the client that error catches almost
    // everyone: it fires for any session older than about five minutes.
    try {
      // In passes. A Worker invocation may make 50 outbound subrequests and
      // every Firestore call is one, so a diary of any size cannot be deleted
      // in a single call — the first version died half-way with
      // "Too many subrequests" on a week-old account. The Worker deletes what
      // it can and says whether it finished.
      //
      // Capped so a server that never reports `done` cannot spin here for
      // ever. Twenty passes clears roughly six thousand documents, which is
      // years of diary; anything beyond that falls through to the client path
      // and then to a support request, which is the right place for it.
      var done = false;
      for (var pass = 0; pass < 20 && !done; pass++) {
        final result = await _functions.workerCallable('deleteAccount').call();
        // The SDK hands back Map<Object?, Object?> for a JSON object. Reading
        // the key rather than casting the map: a hard cast to
        // Map<String, dynamic> throws a TypeError, which is not a
        // FirebaseFunctionsException and would fall out of this block into the
        // fallback path — deleting the data and leaving the account.
        final data = result.data;
        done = data is Map && data['done'] == true;
      }

      // The account is only deleted when the server says it finished. This
      // must not fall through to the client fallback: that path deletes the
      // diary and then fails on `requires-recent-login`, which leaves a
      // signed-in account with no data — and the auth stream immediately
      // writes a fresh profile from the surviving user, so the app looks like
      // a brand-new account rather than a failed deletion. Seen on a device.
      if (!done) {
        throw const RepositoryException(
          'Your account could not be fully deleted. Nothing has been removed '
          'from your account. Please try again.',
          code: 'deletion-incomplete',
        );
      }

      await _auth.signOut();
      _current = null;
      return;
    } on RepositoryException {
      // Ours, and already a sentence the user can act on.
      rethrow;
    } on FirebaseFunctionsException catch (e) {
      // `unauthenticated` means the token was rejected, and retrying on the
      // client will not help.
      if (e.code == 'unauthenticated') {
        throw RepositoryException(
          'Please sign in again, then delete your account.',
          code: e.code,
        );
      }
      // Anything else — the Worker unreachable, an unset WORKER_URL — falls
      // through to the client path below, which deletes what it can. Better a
      // partial deletion the user can see than a button that does nothing.
    } on StateError {
      // A missing WORKER_URL. Same intent: try the client path.
    }

    // Fallback. Order matters: the rules key on request.auth.uid, so deleting
    // the auth user first would revoke permission to delete their own data and
    // strand it.
    await _purge(user.uid);
    await _guard(user.delete);
    _current = null;
  }

  /// Removes everything under `users/{uid}`.
  ///
  /// Batched at 400 — under Firestore's 500-operation limit with room for the
  /// user document itself — and looped, so an account with a long diary is not
  /// left half-deleted.
  Future<void> _purge(String uid) async {
    final userDoc = _firestore.collection('users').doc(uid);

    for (final name in _subcollections) {
      while (true) {
        final page = await userDoc.collection(name).limit(400).get();
        if (page.docs.isEmpty) break;

        final batch = _firestore.batch();
        for (final doc in page.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();

        // A short page means that was the last one.
        if (page.docs.length < 400) break;
      }
    }

    await userDoc.delete();
  }

  Future<UserProfile> _establish(fb.User user, {String? name}) async {
    final existing = await _profiles.load();
    final profile = (existing ?? _profileFrom(user)).copyWith(
      id: user.uid,
      name: name ?? existing?.name ?? _profileFrom(user).name,
      email: user.email ?? '',
    );
    _current = await _profiles.save(profile);
    return _current!;
  }

  UserProfile _profileFrom(fb.User user) => UserProfile(
        id: user.uid,
        name: user.displayName?.trim().isNotEmpty ?? false
            ? user.displayName!.trim()
            : _nameFromEmail(user.email ?? ''),
        email: user.email ?? '',
      );

  String _nameFromEmail(String email) {
    // A Hide My Email address is random letters, and "Hi, X7k2qp" is worse
    // than the neutral greeting. Apple only sends the real name on the very
    // first sign-in, so this is the fallback for every one after a reinstall.
    if (email.toLowerCase().endsWith('privaterelay.appleid.com')) {
      return 'There';
    }
    final local = email.split('@').first;
    final words = local.split(RegExp(r'[._\-+]')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return 'There';
    return words
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on fb.FirebaseAuthException catch (e) {
      throw RepositoryException(_translate(e), code: e.code);
    }
  }

  /// Firebase's codes, as sentences.
  ///
  /// `operation-not-allowed` gets a specific message because it means the
  /// provider is switched off in the console, which is a setup mistake rather
  /// than anything the user did — and is exactly the wall a fresh project hits.
  static String _translate(fb.FirebaseAuthException e) => switch (e.code) {
        'invalid-email' => 'That email address is not valid.',
        'user-disabled' => 'This account has been disabled.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'That email or password is not right.',
        'email-already-in-use' =>
          'There is already an account with that email.',
        'weak-password' => 'Use at least 6 characters.',
        'requires-recent-login' =>
          'Please sign in again before making this change.',
        'too-many-requests' =>
          'Too many attempts. Wait a moment and try again.',
        'network-request-failed' =>
          'No connection. Check your network and try again.',
        'operation-not-allowed' =>
          'This sign-in method is not enabled for this project yet. Turn it '
              'on in Firebase Console → Authentication → Sign-in method.',
        'account-exists-with-different-credential' =>
          'An account with this email already exists. Log in with your email '
              'and password.',
        _ => e.message ?? 'Something went wrong. Please try again.',
      };
}
