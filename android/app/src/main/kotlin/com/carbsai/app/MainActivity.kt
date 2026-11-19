package com.carbsai.app

import io.flutter.embedding.android.FlutterFragmentActivity

/**
 * `FlutterFragmentActivity`, not `FlutterActivity`, and that is a requirement
 * rather than a preference.
 *
 * Health Connect asks for its permissions through `registerForActivityResult`,
 * which only exists on a `ComponentActivity`. `FlutterActivity` is not one, so
 * the `health` plugin's cast fails and the permission sheet never appears —
 * silently, on Android 14 and later, which is every phone that ships Health
 * Connect as part of the system.
 *
 * Nothing else in the app depends on this class being a fragment activity, so
 * if the health feature is ever removed this can go back.
 */
class MainActivity : FlutterFragmentActivity()
