/// The OAuth client ids Google sign-in needs, copied out of the Firebase
/// config files.
///
/// They are not secrets — each one is also inside the shipped
/// `google-services.json` or `GoogleService-Info.plist` — but they cannot be
/// read from those files at run time, so they are written down here.
/// `google_sign_in_config_test.dart` reads both files back and fails if either
/// id has drifted, which is what happens the next time someone re-downloads a
/// config file after adding a fingerprint or an app.
abstract final class GoogleSignInConfig {
  /// The **web** client (type 3 in `google-services.json`).
  ///
  /// Passed as `serverClientId` on both platforms. On Android it is what makes
  /// Credential Manager return an ID token at all — without it sign-in
  /// "succeeds" and hands back nothing Firebase can verify.
  static const String webClientId =
      '539925326951-f9kkqp5huju1vp7oceqsv1m7e2705im7'
      '.apps.googleusercontent.com';

  /// The iOS client (`CLIENT_ID` in `GoogleService-Info.plist`).
  ///
  /// Its reversed form is the URL scheme in `Info.plist` that Google's sign-in
  /// sheet returns to; the test checks that too, because a scheme that does
  /// not match leaves the sheet with nowhere to go back to.
  static const String iosClientId =
      '539925326951-cst9lj3ojthda384t8b7nbvep2repqnh'
      '.apps.googleusercontent.com';
}
