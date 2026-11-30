# Push notifications — setup

Two kinds of notification reach this app.

**Local** — scheduled on the phone, no server involved: meal reminders timed to when
the person actually eats, the evening "anything else to log?" nudge (only on a day
with fewer than two meals), water, and the weekly weigh-in. They are planned seven
days ahead and re-planned on every open (`ReminderHorizon`), so someone who stops
using the app gets a week of reminders and then quiet. Nothing below is needed for
these; they already work.

**Server push** — sent by the Worker's hourly job (`workers/src/push.ts`), for the
two things a phone cannot do for itself:

| Message | When | Follows the switch |
|---|---|---|
| Weekly report — "5 of 7 days this week had a full picture." | Sunday 19:00, the person's local time. Not sent for a week with none. | Progress Summary |
| Win-back — "Your diary is where you left it…" | 18:00 local, 3 days and then 10 days after the app was last opened. Then nothing. | Meal Reminders |

No weight, no calorie figure, no streak, no exclamation mark — all tested. A device
is registered only after its owner allows notifications, and removed on sign-out,
when notifications are switched off, or when the account is deleted.

The code is complete. These steps are what it needs from the accounts.

## 1. Apple — Push Notifications on the App ID

Apple Developer → Certificates, IDs & Profiles → Identifiers → `com.carbsai.app` →
tick **Push Notifications** → Save. (It can also be switched on through the App Store
Connect API key in `ios/SIGNING-CREDENTIALS.md`, as Sign in with Apple was.)

The entitlement (`aps-environment`) is already in `ios/Runner/Runner.entitlements`.
"development" is correct there for App Store builds too: Xcode writes "production"
when it exports with a distribution profile.

## 2. Apple — an APNs key, uploaded to Firebase

Firebase delivers to iPhones through Apple's push service, and needs a key to do it.

1. Apple Developer → **Keys** → **+** → name it `Carbs AI APNs` → tick **Apple Push
   Notifications service (APNs)** → Continue → Register → **Download** the `.p8`.
   Apple lets you download it **once**. Note the **Key ID**; the **Team ID** is at the
   top right of the developer site.
2. Firebase console → project `carbsai-8cca8` → ⚙ Project settings → **Cloud
   Messaging** → Apple app configuration → `com.carbsai.app` → **APNs Authentication
   Key** → Upload the `.p8`, with its Key ID and Team ID.

Keep the `.p8` out of the repository — `*.p8` is already gitignored — and somewhere
safe: it is the only copy.

Android needs nothing here: Firebase Cloud Messaging is already part of the Firebase
project, and `google-services.json` carries what the app needs.

## 3. Firestore — rules and the index

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

- **Rules**: a `users/{uid}/devices/{token}` block. Without it every device write is
  refused, and — because the offline cache accepts the write anyway — the app looks
  fine while the server never hears of the phone.
- **Index**: a collection-group index on `devices.offsetMinutes`. The hourly job asks
  "which devices is it 19:00 for?" across all users; without this index that query
  fails at run time. It takes a few minutes to build after deploy.

## 4. The Worker

```bash
cd workers && npx wrangler deploy
```

This adds the hourly schedule (`5 * * * *`) beside the existing Sunday catalogue sync.
Nothing new to configure: the Worker already holds the Firebase service account, whose
token already carries the `firebase.messaging` scope. `npx wrangler tail` shows one
line per run — `push run {"weekly":…,"winback":…,"removed":…}`.

## 5. The privacy policy and the store forms

- The policy in the app now says what is stored (the push token, the time-zone offset,
  the date last opened), why, and who delivers it. `site/` is regenerated; the live
  website needs the same paragraph (see `DEPLOY-LEGAL-PAGES.md`).
- **Play Console → Data safety**: add **Device or other IDs**, collected, for **App
  functionality**, not shared, deletable.
- **App Store Connect → App Privacy**: Apple does not count a push token as a
  tracking identifier; check that no new category applies when the answers are next
  reviewed.

## 6. Checking it works

1. Install a build signed in with a real account, allow notifications, open the app.
   A document appears at `users/{uid}/devices/{token}`.
2. Firebase console → **Messaging** → **New campaign** → **Send test message** → paste
   the token from that document. It should arrive within seconds.
3. To see the real job without waiting for Sunday, set the device document's
   `offsetMinutes` so that it is 19:xx there at the next five-past (or set
   `lastSeenDay` three days back and aim for 18:xx), and watch `wrangler tail`.

## Limits that are deliberate

- At most three server messages in any week: one report, and the two win-back
  messages only ever once per absence.
- iOS interruption level is **passive** for the report and **active** for win-back —
  never time-sensitive, which Apple reserves for something that matters within the
  hour.
- Firestore cost: the hourly query reads only the devices whose local hour matches —
  about a twenty-fourth of them — plus, on Sunday evenings, each user's last eight days
  of meals.
