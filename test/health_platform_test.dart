import 'dart:io';

import 'package:carbsai/features/settings/presentation/legal_content.dart';
import 'package:flutter_test/flutter_test.dart';

/// The half of this feature that lives outside Dart.
///
/// Health Connect and HealthKit are configured in a manifest, a plist, an
/// entitlements file and a Gradle script, and **not one of those is checked by
/// `flutter analyze` or by any other test here.** A missing entitlement
/// compiles, installs, and fails only at the moment someone taps the switch on
/// a real phone; a missing manifest permission does the same; a missing
/// privacy-policy intent filter gets the Play submission rejected weeks later.
/// So this reads the files as text, the way `dish_taxonomy_test.dart` reads
/// the TypeScript taxonomy.
void main() {
  String read(String path) => File(path).readAsStringSync();

  group('Android', () {
    late final manifest = read('android/app/src/main/AndroidManifest.xml');

    test('declares exactly the Health Connect permissions it exercises', () {
      // Each one is a line in Play's Health Apps declaration that has to be
      // justified, so the list is write-only and as short as the writes allow.
      // TOTAL_CALORIES_BURNED is not optional: a workout's energy is a second
      // record on Health Connect, so without it a logged run arrives with no
      // calories on it.
      for (final permission in const [
        'WRITE_NUTRITION',
        'WRITE_HYDRATION',
        'WRITE_WEIGHT',
        'WRITE_EXERCISE',
        'WRITE_TOTAL_CALORIES_BURNED',
      ]) {
        expect(
          manifest,
          contains('android.permission.health.$permission'),
          reason: '$permission is written by PlatformHealthService',
        );
      }
    });

    test('reads blood glucose and nothing else', () {
      // Each read is its own Data Safety answer and its own case in the Play
      // declaration. Glucose is exercised by "Glucose after meals"; anything
      // more is a permission nothing uses, which is how a declaration gets
      // rejected.
      final reads = RegExp(r'android\.permission\.health\.READ_[A-Z_]+')
          .allMatches(manifest)
          .map((m) => m.group(0))
          .toSet();
      expect(reads, {'android.permission.health.READ_BLOOD_GLUCOSE'});
    });

    test('can see the Health Connect app', () {
      // Without the package visibility entry, Android 11+ hides Health Connect
      // from us and `getSdkStatus` reports it missing on a phone that has it —
      // which reads to the user as "my phone does not support this".
      expect(manifest, contains('com.google.android.apps.healthdata'));
    });

    test('offers the privacy policy from both permission screens', () {
      // Required of any app requesting Health Connect permissions, and checked
      // by Google when approving the declaration. The rationale action covers
      // Android 13 and below; the permission-usage pair covers 14 and later,
      // where Health Connect is part of the system.
      expect(manifest,
          contains('androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE'));
      expect(manifest, contains('android.intent.action.VIEW_PERMISSION_USAGE'));
      expect(
          manifest, contains('android.intent.category.HEALTH_PERMISSIONS'));
      // Only the system may launch it.
      expect(manifest,
          contains('android.permission.START_VIEW_PERMISSION_USAGE'));
    });

    test('the policy link points at the policy we actually publish', () {
      final activity = read(
        'android/app/src/main/kotlin/com/carbsai/app/HealthPolicyActivity.kt',
      );
      expect(
        activity,
        contains('"${LegalOperator.privacyUrl}"'),
        reason: 'HealthPolicyActivity has drifted from LegalOperator.privacyUrl',
      );
    });

    test('MainActivity is a FlutterFragmentActivity', () {
      // Health Connect requests permissions through `registerForActivityResult`,
      // which only exists on a ComponentActivity. With a plain FlutterActivity
      // the plugin's cast fails and the permission sheet never appears — with
      // nothing in the logs that looks like the cause.
      final main = read(
        'android/app/src/main/kotlin/com/carbsai/app/MainActivity.kt',
      );
      expect(main, contains('FlutterFragmentActivity'));
      expect(main, isNot(contains(': FlutterActivity()')));
    });

    test('minSdk is at least 26', () {
      // `androidx.health.connect:connect-client` declares 26 and the manifest
      // merger refuses to build below it.
      final gradle = read('android/app/build.gradle.kts');
      final match =
          RegExp(r'minSdk\s*=\s*(\d+)').firstMatch(gradle);
      expect(match, isNotNull, reason: 'minSdk is not a literal any more');
      expect(int.parse(match!.group(1)!), greaterThanOrEqualTo(26));
    });
  });

  group('iOS', () {
    test('both HealthKit usage strings are present', () {
      // Apple rejects a build that links HealthKit without them, and iOS will
      // not present the authorisation sheet without the share string even for
      // a write-only request.
      final plist = read('ios/Runner/Info.plist');
      expect(plist, contains('NSHealthUpdateUsageDescription'));
      expect(plist, contains('NSHealthShareUsageDescription'));
    });

    test('the HealthKit entitlement exists and is wired into the target', () {
      // Without the entitlement every HealthKit call fails at runtime with
      // nothing at build time to say so.
      final entitlements = read('ios/Runner/Runner.entitlements');
      expect(entitlements, contains('com.apple.developer.healthkit'));
      // Clinical records are a different and far more sensitive capability,
      // and this app writes a food diary.
      expect(entitlements, isNot(contains('health-records')));

      final project = read('ios/Runner.xcodeproj/project.pbxproj');
      // Debug, Release and Profile. A missing one builds fine and then fails
      // on exactly the configuration nobody tested.
      expect(
        RegExp('CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;')
            .allMatches(project)
            .length,
        3,
      );
    });
  });

  test('the privacy policy says the health store is a place data goes', () {
    final text = privacyPolicy.map((b) => b.text).join('\n');
    expect(text, contains('Apple Health'));
    expect(text, contains('Health Connect'));
    // The part people get wrong: switching it off does not take it back out.
    expect(text, contains('we have no way'));
  });
}
