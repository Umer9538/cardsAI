# Home-screen widget — console setup

The widget (calories left today, and a camera button) is built for both
platforms. Android needs nothing more. **iOS needs an App Group registered
before a device or App Store build will sign**; the simulator builds without it.

## iOS (Apple Developer → Certificates, Identifiers & Profiles)

1. **Identifiers → App Groups → +**: `group.com.carbsai.app`.
2. **Identifiers → `com.carbsai.app`** → enable **App Groups** → select
   `group.com.carbsai.app` → Save.
3. **Identifiers → +** → App IDs → App → bundle id
   **`com.carbsai.app.CarbsWidget`** → enable **App Groups** with the same
   group → Register.
4. Open `ios/Runner.xcworkspace` once, select the **CarbsWidgetExtension**
   target → Signing & Capabilities, and let automatic signing fetch the
   profile (team FHJSUXZKG3). Release builds then sign both.

Until step 2 is done, an archive fails with *"Provisioning profile doesn't
include the com.apple.security.application-groups entitlement"*.

## What is where

| | iOS | Android |
|---|---|---|
| Code | `ios/CarbsWidget/CarbsWidget.swift` (WidgetKit, small + medium) | `android/app/src/main/kotlin/com/carbsai/app/CarbsWidgetProvider.kt` |
| Layout | SwiftUI in the same file | `res/layout/carbs_widget.xml` |
| Data | App Group `UserDefaults` | `HomeWidgetPreferences` |
| Written by | `HomeWidgetBridge.publish` (Dart), on every diary change | same |

Keys: `day` (`yyyy-MM-dd`), `eaten`, `target`, `meals`. A `day` that is not
today reads as a fresh day on both platforms, so the morning never shows
yesterday's total. Taps: the body opens the app, the camera button opens the
camera (`carbsai://widget/snap?homeWidget`).

The extension's version comes from `Flutter/Generated.xcconfig` through
`CarbsWidget.xcconfig`, so it always matches the app — App Store Connect
rejects an extension whose version differs.
