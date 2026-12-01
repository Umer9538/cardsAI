import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../theme/app_colors.dart';
import 'device_time_zone.dart';
import 'notification_voice.dart';
import 'notification_language.dart';
import 'ramadan.dart';
import 'reminder_horizon.dart';
import 'reminder_payload.dart';
import 'reminder_schedule.dart';

/// What happened when someone asked for a test reminder.
enum ReminderTestResult {
  sent,

  /// The OS is dropping notifications for this app. Permission can be taken
  /// away in system settings long after it was given.
  noPermission,

  /// The plugin could not start at all — no platform side, or the icon
  /// resource did not resolve.
  unavailable,
}

/// Schedules the meal reminders.
///
/// Local notifications only. Nothing here needs a server to decide when to
/// notify — the times come from the person's own diary — and push would mean an
/// APNs certificate, a token registry, and a second thing that can wake the app.
///
/// Every failure is swallowed. A notification that cannot be scheduled is a
/// missing nicety; an exception on the path that also renders Home is a broken
/// app.
/// The kinds of notification this app sends, which is also the set of Android
/// channels it owns.
enum NotificationChannel { meals, water, weighIn, progress, milestones }

class ReminderService {
  ReminderService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  /// Built per notification rather than held as a constant, because
  /// [BigTextStyleInformation] carries the body: without it Android truncates
  /// the collapsed line and there is nothing to expand to, so the half of the
  /// sentence that says what to do is simply lost on a narrow phone.
  /// One Android channel per kind, not one for everything.
  ///
  /// A channel is the unit Android gives people to mute: with a single channel,
  /// someone who does not want the water nudges can only silence the meal
  /// reminders too, and the usual outcome of that choice is all of them off.
  /// The ids are fixed forever — a channel's importance is set when it is first
  /// created and renaming the id makes a second one rather than editing the
  /// first.
  static ({String id, String name, String description}) _channel(
    NotificationChannel channel,
  ) => switch (channel) {
    NotificationChannel.meals => (
      id: 'meal_reminders',
      name: 'Meal reminders',
      description: 'A reminder at your usual meal times.',
    ),
    NotificationChannel.water => (
      id: 'water_reminders',
      name: 'Water reminders',
      description: 'A nudge to drink something, across your own day.',
    ),
    NotificationChannel.weighIn => (
      id: 'weigh_in',
      name: 'Weekly weigh-in',
      description: 'One reminder a week to step on the scales.',
    ),
    NotificationChannel.progress => (
      id: 'progress',
      name: 'Daily progress',
      description: 'How the day went against your calorie target.',
    ),
    NotificationChannel.milestones => (
      id: 'milestones',
      name: 'Milestones',
      description: 'Streaks, and getting closer to your goal weight.',
    ),
  };

  NotificationDetails _detailsFor(
    String body, {
    NotificationChannel channel = NotificationChannel.meals,
  }) {
    final spec = _channel(channel);
    return NotificationDetails(
      android: AndroidNotificationDetails(
        spec.id,
        spec.name,
        channelDescription: spec.description,
        // Default, not high: this makes a sound and sits in the shade. A
        // heads-up banner over whatever someone is doing is not what a meal
        // reminder is worth, and is how a channel gets muted.
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        // Android draws a small icon from its **alpha channel only**, so the
        // launcher icon — opaque edge to edge — renders as a solid white
        // square. This is the monochrome mark from
        // `tool/make_notification_icon.py`.
        icon: 'ic_stat_meal',
        // Tints that icon and the app name on the notification.
        color: AppColors.primary,
        category: channel == NotificationChannel.milestones
            ? AndroidNotificationCategory.status
            : AndroidNotificationCategory.reminder,
        styleInformation: BigTextStyleInformation(body),
        ticker: spec.name,
        // A meal reminder can be answered from the lock screen. Two of the
        // three buttons open the app — logging and the camera both need it —
        // and "Not today" does not.
        actions: channel == NotificationChannel.meals ? _androidActions : null,
      ),
      iOS: DarwinNotificationDetails(
        // Groups a kind under one heading in Notification Centre instead of
        // one stack per notification from the same app.
        threadIdentifier: spec.id,
        interruptionLevel: InterruptionLevel.active,
        categoryIdentifier: channel == NotificationChannel.meals
            ? ReminderActions.category
            : null,
      ),
    );
  }

  /// The language the buttons are labelled in — set by [sync]. Android
  /// reads it per notification; iOS registers its category once per launch,
  /// so there a change of language reaches the buttons on the next launch.
  NotificationLanguage _language = NotificationLanguage.en;

  List<AndroidNotificationAction> get _androidActions => [
    AndroidNotificationAction(
      ReminderActions.again,
      NotificationText.actionAgain(_language),
      showsUserInterface: true,
      cancelNotification: true,
    ),
    AndroidNotificationAction(
      ReminderActions.snap,
      NotificationText.actionSnap(_language),
      showsUserInterface: true,
      cancelNotification: true,
    ),
    AndroidNotificationAction(
      ReminderActions.skip,
      NotificationText.actionSkip(_language),
      cancelNotification: true,
    ),
  ];

  /// The same buttons for iOS, which registers them once, as a category.
  List<DarwinNotificationCategory> get _iosCategories => [
    DarwinNotificationCategory(
      ReminderActions.category,
      actions: [
        DarwinNotificationAction.plain(
          ReminderActions.again,
          NotificationText.actionAgain(_language),
          options: {DarwinNotificationActionOption.foreground},
        ),
        DarwinNotificationAction.plain(
          ReminderActions.snap,
          NotificationText.actionSnap(_language),
          options: {DarwinNotificationActionOption.foreground},
        ),
        DarwinNotificationAction.plain(
          ReminderActions.skip,
          NotificationText.actionSkip(_language),
        ),
      ],
    ),
  ];

  final StreamController<NotificationResponse> _responses =
      StreamController<NotificationResponse>.broadcast();

  /// Taps on a reminder or its buttons while the app is running.
  Stream<NotificationResponse> get responses => _responses.stream;

  /// The tap that launched the app from cold, if a notification did.
  Future<NotificationResponse?> launchResponse() async {
    if (!await _init()) return null;
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      return details?.didNotificationLaunchApp == true
          ? details!.notificationResponse
          : null;
    } catch (error) {
      debugPrint('launch details failed: $error');
      return null;
    }
  }

  /// "Not today": cancels the rest of today's meal reminders and the evening
  /// nudge. Shared with the background handler, which has no app to ask.
  Future<void> skipRestOfToday([DateTime? now]) async {
    if (!await _init()) return;
    await skipRestOfTodayWith(_plugin, now ?? DateTime.now());
  }

  /// [skipRestOfToday] against a given plugin instance — the background
  /// handler's, which runs in its own isolate.
  static Future<void> skipRestOfTodayWith(
    FlutterLocalNotificationsPlugin plugin,
    DateTime now,
  ) async {
    try {
      final pending = await plugin.pendingNotificationRequests();
      for (final id in ReminderPayload.skipToday([
        for (final p in pending) (id: p.id, payload: p.payload),
      ], now)) {
        await plugin.cancel(id);
      }
    } catch (error) {
      debugPrint('skip today failed: $error');
    }
  }

  Future<bool> _init() async {
    if (_ready) return true;
    try {
      await DeviceTimeZone.resolve();
      await _plugin.initialize(
        InitializationSettings(
          android: const AndroidInitializationSettings(
            '@drawable/ic_stat_meal',
          ),
          // Permission is asked for when the toggle is turned on, not at
          // launch: a permission prompt before anyone has seen the feature is
          // the one people deny.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
            notificationCategories: _iosCategories,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          // "Not today" is handled here and goes no further; the other two
          // need the app, which listens on [responses].
          if (response.actionId == ReminderActions.skip) {
            unawaited(skipRestOfToday());
            return;
          }
          _responses.add(response);
        },
        onDidReceiveBackgroundNotificationResponse: reminderActionInBackground,
      );
      _ready = true;
      return true;
    } catch (error) {
      debugPrint('reminders unavailable: $error');
      return false;
    }
  }

  /// Whether notifications are currently allowed — without prompting.
  ///
  /// Permission can be taken away after it was given, in system settings, and
  /// nothing tells the app when that happens. Without this the toggle keeps
  /// saying "on" over an OS that is dropping every notification, which is the
  /// exact state this feature is written to avoid.
  /// Creates every channel the app posts to, up front.
  ///
  /// The plugin creates a channel the first time something is shown on it —
  /// but a server push names its channel before the app has shown anything
  /// there, and Android files one with an unknown channel under
  /// "Miscellaneous", which someone muting the app's reminders cannot find.
  Future<void> ensureChannels() async {
    if (!await _init()) return;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return;
      for (final channel in NotificationChannel.values) {
        final spec = _channel(channel);
        await android.createNotificationChannel(
          AndroidNotificationChannel(
            spec.id,
            spec.name,
            description: spec.description,
          ),
        );
      }
    } catch (error) {
      debugPrint('notification channels failed: $error');
    }
  }

  Future<bool> hasPermission() async {
    if (!await _init()) return false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        return await android.areNotificationsEnabled() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios != null) {
        final granted = await ios.checkPermissions();
        return granted?.isEnabled ?? false;
      }
      return false;
    } catch (error) {
      debugPrint('permission check failed: $error');
      return false;
    }
  }

  /// Asks for permission. Returns false if it was refused or is unavailable.
  Future<bool> requestPermission() async {
    if (!await _init()) return false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios != null) {
        return await ios.requestPermissions(alert: true, sound: true) ?? false;
      }
      return false;
    } catch (error) {
      debugPrint('notification permission failed: $error');
      return false;
    }
  }

  /// Rewrites the schedule to [reminders].
  ///
  /// Cancel-then-schedule rather than diffing: there are at most three, the
  /// times move as habits move, and a stale reminder at the wrong hour is the
  /// one that gets notifications switched off for good.
  ///
  /// It schedules what it is given and works nothing out. Deciding *when* is
  /// [ReminderSchedule], which is a pure function and therefore testable
  /// exactly; this half cannot be, because it ends at a platform channel.
  /// Rewrites every scheduled reminder this app owns.
  ///
  /// One call for all three kinds on purpose: it opens with [cancelAll], so a
  /// second scheduler running alongside it would silently cancel these.
  ///
  /// **There is no `enabled` flag.** It schedules exactly what it is handed,
  /// and an empty list is how a kind is switched off — which is what keeps the
  /// three switches independent. The flag it used to take was the *meal*
  /// preference and it returned early, so switching meal reminders off also
  /// silently unscheduled the weekly weigh-in someone had turned on.
  Future<void> sync(
    List<MealReminder> reminders, {
    WeightReminder? weighIn,
    List<WaterReminder> water = const [],
    DaySummaryReminder? daySummary,
    int mealsLoggedToday = 0,
    DateTime? now,
    NotificationVoice voice = NotificationVoice.gentle,
    DateTime? recapAt,
    RamadanPlace? ramadan,
    NotificationLanguage language = NotificationLanguage.en,
  }) async {
    _language = language;
    if (!await _init()) return;
    try {
      await cancelAll();
      // Dated one-off notifications for the coming days rather than daily
      // repeats; see [ReminderHorizon] for why, and for the back-off it gives.
      final planned = ReminderHorizon.plan(
        meals: reminders,
        water: water,
        daySummary: daySummary,
        weighIn: weighIn,
        mealsLoggedToday: mealsLoggedToday,
        now: now ?? DateTime.now(),
        voice: voice,
        recapAt: recapAt,
        ramadan: ramadan,
        language: language,
      );
      for (final n in planned) {
        await _plugin.zonedSchedule(
          n.id,
          n.title,
          n.body,
          tz.TZDateTime(
            tz.local,
            n.at.year,
            n.at.month,
            n.at.day,
            n.at.hour,
            n.at.minute,
          ),
          _detailsFor(n.body, channel: n.channel),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: n.payload,
        );
      }
    } catch (error) {
      debugPrint('reminder sync failed: $error');
    }
  }

  /// Fires a reminder immediately.
  ///
  /// **The feature is otherwise untestable.** The first real reminder is hours
  /// away, so someone who has just switched them on has no way to tell the
  /// difference between working, permission silently refused, and broken — and
  /// neither does anyone trying to support them. Waiting until the evening to
  /// find out is not a diagnosis.
  ///
  /// It goes through the same channel and the same [_detailsFor] as the real
  /// ones, so a test that arrives proves the three things that actually fail:
  /// the permission is granted, the channel is not muted, and the small icon
  /// resolves. It cannot prove the *scheduling* survives an aggressive OEM
  /// battery manager, which is the one remaining failure and is a different
  /// class of problem.
  Future<ReminderTestResult> sendTest() async {
    if (!await _init()) return ReminderTestResult.unavailable;
    if (!await hasPermission()) return ReminderTestResult.noPermission;

    try {
      await _plugin.show(
        _testId,
        'Test reminder',
        'Reminders are working. Real ones arrive at your meal times.',
        _detailsFor(
          'Reminders are working. Real ones arrive at your meal times.',
        ),
      );
      return ReminderTestResult.sent;
    } catch (error) {
      debugPrint('test reminder failed: $error');
      return ReminderTestResult.unavailable;
    }
  }

  /// Clear of the meal ids, which are 100 + the slot index.
  static const int _testId = 199;

  /// Posts [body] now, on [channel].
  ///
  /// For the things that are **facts rather than figures**: a seven-day streak
  /// or two kilos from a goal is true the moment it is derived and stays true,
  /// so it can be put on the lock screen as it happens. A calorie total cannot
  /// — it changes with the next meal — which is why the daily summary is a
  /// scheduled, number-free nudge instead.
  ///
  /// [id] is derived from the feed entry's own stable id, so the same milestone
  /// cannot be posted twice: Android replaces a notification that reuses an id
  /// rather than stacking a second one.
  Future<void> post({
    required int id,
    required String title,
    required String body,
    required NotificationChannel channel,
  }) async {
    if (!await _init()) return;
    if (!await hasPermission()) return;
    try {
      await _plugin.show(id, title, body, _detailsFor(body, channel: channel));
    } catch (error) {
      debugPrint('notification post failed: $error');
    }
  }

  Future<void> cancelAll() async {
    if (!await _init()) return;
    try {
      // Every id the planner can produce, and every id the repeat-based
      // schedule used before it — so the first run after an update clears
      // those daily repeats rather than leaving them firing beside the plan.
      for (final id in ReminderHorizon.allIds) {
        await _plugin.cancel(id);
      }
    } catch (error) {
      debugPrint('reminder cancel failed: $error');
    }
  }
}

/// A reminder button pressed while the app is not running. Only "Not today"
/// arrives here — the other two open the app — and it needs nothing from the
/// app: the notifications say for themselves which are today's.
@pragma('vm:entry-point')
void reminderActionInBackground(NotificationResponse response) {
  if (response.actionId != ReminderActions.skip) return;
  unawaited(
    ReminderService.skipRestOfTodayWith(
      FlutterLocalNotificationsPlugin(),
      DateTime.now(),
    ),
  );
}
