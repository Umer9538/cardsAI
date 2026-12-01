import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../core/notifications/device_time_zone.dart';
import '../../core/notifications/push_registration.dart';

/// [PushRegistration] over Firebase Cloud Messaging.
///
/// One instance for the app ([shared]), because the auth repository needs it
/// at sign-out and the shell on every open, and both must mean the same token.
class FirebasePushRegistration extends PushRegistration {
  FirebasePushRegistration._();

  static final FirebasePushRegistration shared = FirebasePushRegistration._();

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;

  String? _token;
  StreamSubscription<String>? _refresh;
  StreamSubscription<RemoteMessage>? _foreground;

  /// The voice the server's messages should use; see `NotificationVoice`.
  /// Set by the shell before each [register].
  String _voice = 'gentle';

  @override
  set voice(String name) => _voice = name;

  String _language = 'en';

  @override
  set language(String code) => _language = code;

  @override
  Future<void> register({required bool permitted}) async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      if (!permitted) {
        await forget();
        return;
      }
      // On iOS the FCM token is only issued once Apple has handed the app its
      // APNs token, which can trail the first frame by a moment on a fresh
      // install. Asking before then throws; a short wait, not a failure.
      if (Platform.isIOS) {
        String? apns;
        for (var i = 0; i < 5 && apns == null; i++) {
          apns = await _messaging.getAPNSToken();
          if (apns == null) {
            await Future<void>.delayed(const Duration(seconds: 1));
          }
        }
        if (apns == null) return;
      }
      final token = await _messaging.getToken();
      if (token == null) return;
      final previous = _token;
      _token = token;
      if (previous != null && previous != token) {
        unawaited(_device(user.uid, previous).delete());
      }
      // Not awaited: Firestore resolves a write when the *server* has it, and
      // nothing here is worth holding the app for. See CLAUDE.md.
      unawaited(
        _device(user.uid, token).set({
          ...PushDevice.fields(
            token: token,
            platform: Platform.isIOS ? 'ios' : 'android',
            now: DateTime.now(),
            timeZone: DeviceTimeZone.name,
            voice: _voice,
            language: _language,
          ),
          'lastSeen': FieldValue.serverTimestamp(),
        }),
      );
      _refresh ??= _messaging.onTokenRefresh.listen(
        (_) => register(permitted: true),
      );
    } catch (error) {
      // Push is a nicety. Nothing about the app may depend on it.
      debugPrint('push registration failed: $error');
    }
  }

  @override
  Future<void> forget() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      final token = _token ?? await _messaging.getToken();
      if (token != null) {
        // Awaited, with a ceiling: this runs just before sign-out, and a
        // write still queued when the session ends would be replayed without
        // one and refused. Should it not land, deleteToken below still
        // retires the token, and the server deletes a document whose token
        // FCM reports as gone.
        await _device(user.uid, token)
            .delete()
            .timeout(const Duration(seconds: 3));
      }
      await _messaging.deleteToken();
      _token = null;
    } catch (error) {
      debugPrint('push unregistration failed: $error');
    }
  }

  @override
  void listen(void Function(String title, String body, String? channel) show) {
    try {
      // iOS presents a push itself while the app is open, once asked to.
      unawaited(
        _messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          sound: true,
        ),
      );
      // Android does not: an FCM notification that arrives in the foreground
      // goes to the app, and is shown through the app's own channels.
      _foreground ??= FirebaseMessaging.onMessage.listen((message) {
        final n = message.notification;
        if (!Platform.isAndroid || n == null) return;
        show(n.title ?? '', n.body ?? '', n.android?.channelId);
      });
    } catch (error) {
      debugPrint('push listen failed: $error');
    }
  }

  DocumentReference<Map<String, dynamic>> _device(String uid, String token) =>
      _db.collection('users').doc(uid).collection('devices').doc(token);
}
