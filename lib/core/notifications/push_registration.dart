/// This phone's registration for server push — the weekly report and the two
/// win-back messages, which the Worker's hourly job sends (`workers/src/
/// push.ts`). Everything the phone can know about itself it schedules locally;
/// see `ReminderHorizon`.
///
/// This default does nothing, and is what `BACKEND=local` and every widget
/// test get: there is no server to reach. `FirebasePushRegistration` is the
/// real one.
class PushRegistration {
  const PushRegistration();

  /// Records this phone for push while notifications are [permitted], and
  /// removes it when they are not — someone who switched notifications off in
  /// the system settings must not keep being sent to. Called on every open.
  Future<void> register({required bool permitted}) async {}

  /// The voice server messages should speak in, carried on the device record.
  set voice(String name) {}

  /// The language they should be written in (`NotificationLanguage` name).
  set language(String code) {}

  /// Removes this phone before its owner signs out, so a shared phone does
  /// not go on receiving the previous person's weekly report.
  Future<void> forget() async {}

  /// Shows a push that arrives while the app is open, through [show]. iOS
  /// presents them itself once asked to; Android hands them to the app.
  void listen(void Function(String title, String body, String? channel) show) {}
}

/// What a device document holds, at `users/{uid}/devices/{token}`. Pure, so
/// the server's reading of it is pinned by a test on this side.
abstract final class PushDevice {
  /// [now] is the device's local time. The offset is what lets the hourly job
  /// find only the devices whose evening it is; the local date is what the
  /// win-back counts "days away" from. Both are refreshed on every open, so
  /// a daylight-saving change or a flight is at most one open out of date.
  static Map<String, Object> fields({
    required String token,
    required String platform,
    required DateTime now,
    String? timeZone,
    String voice = 'gentle',
    String language = 'en',
  }) => {
    'token': token,
    'platform': platform,
    'offsetMinutes': now.timeZoneOffset.inMinutes,
    'lastSeenDay': day(now),
    'timeZone': ?timeZone,
    // So the weekly report and win-back speak in the voice the person chose
    // for their reminders (`NotificationVoice`).
    'voice': voice,
    // And in the app's language — `parseLang` in pushPlan.ts.
    'language': language,
  };

  /// `YYYY-MM-DD` of [local], the form the server compares.
  static String day(DateTime local) =>
      '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}
