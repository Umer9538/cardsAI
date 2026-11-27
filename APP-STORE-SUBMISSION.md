# CarbsAI — App Store Connect submission

The App Store twin of `PLAY-SUBMISSION.md`. Every answer is derived from the
build, not from intent. Credentials live in the gitignored
`ios/SIGNING-CREDENTIALS.md`, never here.

App record: **CarbsAI: AI Calorie Counter** · bundle `com.carbsai.app` ·
iPhone only · version 1.0.0.

---

## 1. Search metadata — the fields Apple indexes

| Field | Value | Chars |
|---|---|---|
| Name | `CarbsAI: AI Calorie Counter` | 27/30 |
| Subtitle | `Desi Food & Macro Tracker` | 25/30 |
| Keywords (English U.S.) | `biryani,roti,daal,curry,karahi,halal,pakistani,indian,photo,scan,protein,carbs,weight,loss,diet,log` | 99/100 |
| Keywords (English U.K.) | `nutrition,meal,planner,barcode,keto,paratha,chai,samosa,nihari,pulao,dal,naan,gym,water,fibre,plan` | 98/100 |
| Promotional text | `Snap it or say it. CarbsAI logs biryani, daal and roti, and every estimate can be corrected in one tap, free.` | 109/170 |

Why these, from `LAUNCH-PLAN.md` §5 and a re-check of current guidance:

- **No word appears twice across name, subtitle and keywords.** Apple combines
  the three fields, so a repeat buys nothing and costs characters.
- **Commas, no spaces; singular forms only.** Plurals and the words "app",
  "free" and the category name are reported as indexed automatically.
- **The dish names are the strategy.** "Calorie counter" is 79/100 difficulty
  on US iOS and takes roughly 17–26k reviews to enter. "Biryani calories" does
  not. Rank first where the leaders are absent, then widen.
- **Add the English (U.K.) localisation and give it the second keyword set.**
  Several ASO sources report that a storefront indexes more than one locale's
  keyword field. Apple does not document this, so treat it as a free bet: it
  costs one extra localisation and cannot hurt.
- **Screenshot captions are reported to be indexed since mid-2025.** Reported
  by Appfigures, not confirmed by Apple. So the three captions in
  `LAUNCH-PLAN.md` §5 stay written for people, and each carries one real
  search phrase: biryani, describe, macros.
- The description is **not** indexed on iOS. Reuse the Play description from
  `PLAY-SUBMISSION.md` unchanged; it is written to convert, which is its job
  here.

**What decides rank after launch is not metadata.** Both stores weight
ratings, retention and conversion, and neither publishes the weights. The
metadata above gets the app *eligible* for a search; the first 100 ratings and
whether people come back on day two decide where it sits. Nothing in this file
can promise a position.

**One Play-side change this implies.** `PLAY-SUBMISSION.md` still carries the
generic short description. The wedge version is
`Snap it or say it. AI calorie counter that knows biryani, daal and roti.`
(72/80). On Play the short description and the full description *are* indexed,
so the dish names belong there too.

---

## 2. App Privacy answers

Must agree with `ios/Runner/PrivacyInfo.xcprivacy` and the hosted policy.

**Data used to track you: none.** Adverts are off in this build, nothing
requests ATT, and `NSPrivacyTracking` is false.

| Data type | Collected | Linked to user | Purpose |
|---|---|---|---|
| Contact info → Name, Email | Yes | Yes | App functionality |
| Health & Fitness → Health | Yes | Yes | App functionality |
| User content → Photos | Yes | Yes | App functionality |
| User content → Other user content | Yes | Yes | App functionality |
| Identifiers → User ID | Yes | Yes | App functionality |
| Identifiers → Device ID | Yes | No | App functionality |
| Purchases → Purchase history | Yes | Yes | App functionality |
| Diagnostics → Crash data | Yes | No | App functionality |

> **Two rows are not yet in the privacy manifest:** User ID (the Firebase uid)
> and Purchase history (the subscription record). Declare them in App Store
> Connect now; add them to `PrivacyInfo.xcprivacy` in the next build so the
> three sources agree. Flip the tracking answers in the same release that
> sets `ADS_ENABLED=true`.

---

## 3. Review notes — paste into App Review Information

```
SIGN-IN
Use the demo account in the sign-in fields below. No verification step.

HEALTHKIT
CarbsAI writes to Apple Health and never reads from it. With the switch at
Settings > Apple Health turned on, it writes what the user logs: dietary
energy, carbohydrate, protein, fat, fibre and sugar for meals, plus water,
body weight and workouts. The switch is off by default and permission is
requested only when the user turns it on. Turning it off stops writing and
does not delete existing samples, which the screen states.

AI
A meal photo or description is sent to our AI provider to estimate nutrition.
The app discloses this in-app, before the first transfer. Figures are
estimates; every one is user-editable and the app makes no accuracy claim.

NOT MEDICAL
General wellness only. Not a medical device and gives no medical advice.
```

Demo account: the one in `PLAY-SUBMISSION.md` → Sign-in details. **Verified
working on 27 November 2026** against Firebase Auth.

---

## 4. Other answers

| Item | Answer |
|---|---|
| Category | Health & Fitness (secondary: Food & Drink) |
| Export compliance | None needed: `ITSAppUsesNonExemptEncryption = false` |
| Content rights | Dish photos are CC0 / CC BY, credited in-app |
| Age rating | Answer the questionnaire honestly: no mature content; "health or wellness topics" yes |
| Sign in with Apple | Not required: no third-party sign-in is offered |
| iPad | Not supported: `TARGETED_DEVICE_FAMILY = 1` |
| Privacy policy URL | `https://carbsai.pages.dev/privacy` |

---

## 5. What blocks App Review (not TestFlight)

1. **Subscription products.** The paywall is reachable and `monthly` /
   `annual` do not exist, so a purchase fails. A reviewer taps Subscribe; a
   failing purchase is a 2.1 rejection. Create both, attach them to version
   1.0.0, sign the Paid Applications Agreement, set `APPLE_SHARED_SECRET` on
   the Worker.
2. **The hosted privacy policy is stale.** It does not mention Apple Health.
   See `DEPLOY-LEGAL-PAGES.md`.
3. **Screenshots** at 6.9" and 6.5", per `LAUNCH-PLAN.md` §5.

Internal TestFlight needs none of these.
