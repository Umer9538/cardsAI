# Apple Health and Google Health Connect

What the code already does, and the console work it cannot do for itself.

Everything below is derived from the shipped configuration — `AndroidManifest.xml`,
`Runner.entitlements`, `Info.plist`, `PlatformHealthService._types` — rather than
from intent. `health_platform_test.dart` fails if any of it drifts.

---

## What this feature actually is

Carbsai **writes** its diary into the phone's own health store: Apple Health on
iOS, Google Health Connect on Android.

| Written | Type | Android permission |
|---|---|---|
| Meals — energy, carbs, protein, fat, fibre, sugar | `NUTRITION` | `WRITE_NUTRITION` |
| Water | `WATER` | `WRITE_HYDRATION` |
| Weight | `WEIGHT` | `WRITE_WEIGHT` |
| Logged exercise | `WORKOUT` | `WRITE_EXERCISE` |
| That exercise's energy | — | `WRITE_TOTAL_CALORIES_BURNED` |

It **reads nothing**. No read permission is declared, on either platform, and
`health_platform_test.dart` asserts that. Reading steps or heart rate would be a
separate feature with its own Data Safety answer, its own disclosure and its own
line in the Play declaration — so it is not quietly bundled in here.

### About watches

**Neither platform puts nutrition on a wrist by itself, and this feature does not
either.** There is no Carbsai watch app. What it does is put the diary where
every watch already looks:

- **Android / Wear OS** — Samsung Health, Fitbit, Zepp and the rest read Health
  Connect on the phone. Once Carbsai writes there, those apps have the data and
  whatever they show on the watch, they show.
- **Apple Watch** — watchOS has no built-in nutrition screen, so the Watch itself
  will not show calories however they got into Health. Third-party watch apps and
  complications that read HealthKit will.

So the honest claim is "your data is wherever your watch reads from", not
"Carbsai is on your watch". The settings screen says exactly that, in those words.
A real Carbsai watch face or complication is a separate piece of work: a watchOS
target plus a Wear OS module, neither of which exists.

---

## Google Play — required before release

### 1. Health Apps declaration

Play **requires** a declaration for any app requesting `android.permission.health.*`.
Play Console → **Policy → App content → Health apps**.

Declare the five write permissions in the table above. For each, the use case is
the same sentence and it is true:

> Carbsai is a nutrition tracker. With the user's explicit consent, it writes the
> meals, water, weight and exercise the user logged themselves into Health Connect,
> so other apps and wearables the user has chosen can read them. Carbsai does not
> read any data from Health Connect.

Points reviewers check, all of which already hold:

- **Permissions are requested in context**, when the switch in
  Settings → *Health Connect* is turned on — never at launch.
- **A privacy policy is reachable from the permission screen.**
  `HealthPolicyActivity` opens <https://carbsai.pages.dev/privacy> from both the
  Android 13 rationale action and the Android 14 permission-usage screen.
- **The policy names Health Connect**, under "Where your data goes".
- No health data is used for advertising. `AdRequest` is `const AdRequest()` and
  must stay empty — this is also Apple 5.1.3(i).

Approval is not instant. Submit it before you need it.

### 2. Data Safety

The existing answers do not change. Nothing new is **collected** — the data goes
to a store on the user's own device and is not transmitted to us. If the form
asks about sharing with other apps on the device, that is the Health Connect
declaration above, not a Data Safety collection answer.

### 3. minSdk went 24 → 26

Health Connect's client library requires it. Android 7.0 and 7.1 devices can no
longer install the app. Play will show this as a reduction in supported devices
on the next release; it is under 1% and shrinking.

---

## Apple — required before an iOS build

iOS is blocked on the unsigned Program Licence Agreement regardless, but when
that clears:

1. **Enable HealthKit on the App ID.** developer.apple.com → Certificates,
   Identifiers & Profiles → Identifiers → `com.carbsai.app` → tick **HealthKit**
   (do *not* tick Clinical Health Records). Then regenerate the provisioning
   profile — an existing profile does not pick the capability up.
2. `Runner.entitlements` is already in the repo and already wired into all three
   build configurations. Xcode will show HealthKit under Signing & Capabilities
   once the App ID carries it.
3. **App Store Connect → App Privacy**: add *Health & Fitness* under data **not**
   linked to the user and **not** used for tracking. It is stored on device.
4. **Review notes**: say the app writes to HealthKit and never reads, and that
   the switch is in Settings → Apple Health. Reviewers look for the usage strings
   to match the behaviour; both are in `Info.plist`.

One thing to expect: the HealthKit sheet on iOS lists **every** dietary type, not
the six Carbsai writes. That is the `health` plugin expanding `NUTRITION` into
HealthKit's whole nutrition family when it asks for authorisation. It looks like
a lot of switches. It is cosmetic — only the six are ever written — and changing
it means forking the plugin.

---

## Testing it

There is no way to prove this from a unit test; both halves end at a platform the
test host does not have. On a device:

1. Settings → **Health Connect** / **Apple Health** → turn the switch on. The
   platform sheet should appear. Grant it.
2. The switch stays busy for a moment: that is the 30-day backfill. Open Health
   Connect (or Apple Health → Browse → Nutrition) and the last month of meals
   should be there.
3. **The one that matters:** open a logged meal, change a portion, save. Go back
   to the health app. There must be **one** record with the new figure, not two.
   This is the iPhone failure mode — HealthKit has no upsert, so the delete has
   to land before the rewrite. `health_sync_test.dart` holds the ordering, but
   only a device proves the plugin honours it.
4. Remove a meal in Carbsai; it should disappear from the health app too.
5. Turn the switch off. Already-written data stays — that is deliberate and the
   screen says so.
6. Android, revoke the permission in system settings, reopen Carbsai: the switch
   should settle to off by itself.

Limits worth knowing before someone reports them as bugs:

- The routine pass covers **today and yesterday** (`HealthWindows.reconcile`).
  Editing a meal from three weeks ago will not reach the health store — the
  window is two days because the pass runs on every resume and a wider one would
  spend Firestore reads on every single one.
- The backfill is **30 days**, once, when the switch is first turned on.
- A write that fails is retried on the next pass, so a phone with Health Connect
  temporarily uninstalled catches up rather than losing the day.
