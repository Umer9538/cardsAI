import 'dart:convert';
import 'dart:io';

import 'package:carbsai/data/firebase/google_sign_in_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// The sign-in client ids are copied into Dart because they cannot be read
/// from the Firebase config files at run time. This reads the files back so
/// the copies cannot drift — which they will, the next time a config file is
/// re-downloaded after a fingerprint or an app is added.
///
/// Read as text with regexes rather than parsed, because the iOS plist is XML
/// and nothing in the test environment parses it; the shapes matched are the
/// ones Firebase writes.
void main() {
  final googleServices =
      jsonDecode(File('android/app/google-services.json').readAsStringSync())
          as Map<String, dynamic>;
  final iosPlist = File('ios/Runner/GoogleService-Info.plist').readAsStringSync();
  final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();
  final entitlements = File('ios/Runner/Runner.entitlements').readAsStringSync();

  String plistValue(String plist, String key) => RegExp(
        '<key>$key</key>\\s*<string>([^<]+)</string>',
      ).firstMatch(plist)!.group(1)!;

  Map<String, dynamic> androidClient() =>
      (googleServices['client'] as List).cast<Map<String, dynamic>>().firstWhere(
            (c) =>
                c['client_info']['android_client_info']['package_name'] ==
                'com.carbsai.app',
          );

  test('the web client id is the one in google-services.json', () {
    final web = (androidClient()['oauth_client'] as List)
        .cast<Map<String, dynamic>>()
        .where((o) => o['client_type'] == 3)
        .map((o) => o['client_id'])
        .toList();
    expect(web, contains(GoogleSignInConfig.webClientId));
  });

  test('every signing key Android ships with has a Google client', () {
    // Upload, debug, and Play's own signing key. Missing the last is the
    // classic failure: sign-in works for the developer and fails for every
    // person who installed from Play, with Google's error 10.
    final hashes = (androidClient()['oauth_client'] as List)
        .cast<Map<String, dynamic>>()
        .where((o) => o['client_type'] == 1)
        .map((o) => o['android_info']['certificate_hash'])
        .toSet();
    expect(hashes, {
      '88cdb1ca967dbccf48cd67ccd0b362bef2d68035', // upload key
      '73e8de9485b3d1f178a41c39be3c1d7b3b084074', // debug key
      '80f009fb419316c242166c67f23c77367c585a9f', // Play app signing key
    });
  });

  test('the iOS config belongs to this app, not the macOS entry beside it', () {
    // The two sit next to each other in the Firebase console and the wrong
    // one was downloaded twice while this was being set up.
    expect(plistValue(iosPlist, 'BUNDLE_ID'), 'com.carbsai.app');
    expect(plistValue(iosPlist, 'CLIENT_ID'), GoogleSignInConfig.iosClientId);
  });

  test('the URL scheme is the reversed iOS client id', () {
    final reversed = plistValue(iosPlist, 'REVERSED_CLIENT_ID');
    expect(infoPlist, contains('<string>$reversed</string>'));
  });

  test('Sign in with Apple is entitled', () {
    expect(entitlements, contains('com.apple.developer.applesignin'));
  });
}
