import 'package:carbsai/core/links/store_links.dart';
import 'package:carbsai/features/settings/presentation/legal_content.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:io';

void main() {
  test('each store opens its own subscription page', () {
    expect(
      StoreLinks.manageSubscriptions(TargetPlatform.iOS).toString(),
      'https://apps.apple.com/account/subscriptions',
    );
    final play = StoreLinks.manageSubscriptions(TargetPlatform.android);
    expect(play.host, 'play.google.com');
    expect(play.path, '/store/account/subscriptions');
    expect(play.queryParameters['package'], 'com.carbsai.app');
  });

  test('the package name is the one the app ships as', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('applicationId = "${StoreLinks.androidPackage}"'));
  });

  test('support email goes to the operator, with a subject', () {
    final uri = StoreLinks.supportEmail(subject: 'Carbs AI billing');
    expect(uri.scheme, 'mailto');
    expect(uri.path, LegalOperator.email);
    expect(uri.toString(), contains('subject=Carbs%20AI%20billing'));
  });

  test('Android can see a mail app and a browser', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, contains('android:scheme="mailto"'));
    expect(manifest, contains('android.intent.action.SENDTO'));
  });

  test('the subscription screen no longer dead-ends on Cancel', () {
    final source = File(
      'lib/features/settings/presentation/payment_method_screen.dart',
    ).readAsStringSync();
    expect(source, contains('StoreLinks.manageSubscriptions'));
    expect(source, isNot(contains("'Cancel It'")));
  });
}
