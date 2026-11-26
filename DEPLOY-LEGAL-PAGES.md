# Deploy the legal pages — handover to the backend team

**One action: publish the existing `site/` directory to Cloudflare Pages.** No
content to write, no code to change. The pages are already generated, already
correct and already committed.

**It is blocking a store submission.** Details in §2.

---

## 1. What is wrong right now

`https://carbsai.pages.dev/privacy` is serving an older build. The app now
writes the user's diary into Apple Health and Google Health Connect, and the
live policy does not mention either.

Verified today:

```
                        live    repo
Apple Health              0       2
Health Connect            0       2
"switch that on"          0       1
```

The corrected pages were generated and committed in **`9bcf81c`** and pushed.
They were never deployed.

### The two paragraphs the live page is missing

> • **Apple Health or Google Health Connect, but only if you switch that on in
> Settings.** Carbs AI then writes the meals, drinks, weight and exercise you log
> into your phone's own health store, so your watch and your other health apps
> can see them. This stays on your device — it is not sent to us or to anyone
> else — and we never read your health data back. What happens to it afterwards
> is governed by Apple's or Google's terms and by whichever apps you have given
> access to that store.

> Anything already written to Apple Health or Google Health Connect is not
> covered by that: it is your data, held by your phone, and we have no way to
> reach it once it is there. Remove it in the Health or Health Connect app,
> where you can see exactly what is being removed.

---

## 2. Why this blocks the release

Three separate checks land on that one URL.

| | |
|---|---|
| **Play's Health apps declaration** | Google reads the privacy policy when approving the five `android.permission.health.WRITE_*` permissions. A policy silent on health data, filed in support of health permissions, is a refused declaration — and approval is not instant, so a refusal costs days. |
| **Health Connect's own permission screen** | `HealthPolicyActivity.kt` opens this exact URL from Android's rationale and permission-usage actions. A reviewer tapping "privacy policy" *inside Health Connect* currently lands on a page that never mentions Health Connect. |
| **The Data safety form** | It will declare health info as collected. A form that says one thing while the linked policy says nothing is the mismatch reviewers look for. |

Nothing else in the submission can proceed past the declaration, so this is
first in the queue, not alongside.

---

## 3. How to deploy

The pages are static HTML with inlined CSS. No build step, no dependencies, no
environment variables.

```bash
git pull                       # make sure you have 9bcf81c or later
npx wrangler pages deploy site --project-name=<the carbsai pages project>
```

`site/` contains exactly five files:

```
site/index.html
site/privacy.html
site/terms.html
site/delete-account.html
site/robots.txt
```

Deploy the **directory**, not individual files — `delete-account.html` is the
URL Play requires under Data safety and must stay reachable.

---

## 4. Do not hand-edit the HTML

**`site/*.html` is generated. It is not source.**

The source is `lib/features/settings/presentation/legal_content.dart`, which is
compiled into the app so the in-app policy screen and the hosted page are the
same words. `tool/emit_legal.dart` renders one into the other:

```bash
dart run tool/emit_legal.dart      # -> wrote site/ — 4 pages, 104 paragraphs
```

Editing the HTML directly breaks that in a way nothing catches: the hosted page
and the policy inside the app start saying different things, the next person to
run the emitter silently reverts the edit, and the app ships a policy that
disagrees with the one the store reviewed.

**To change the wording:** edit `legal_content.dart`, re-run the emitter, commit
both, redeploy. `legal_content_test.dart` asserts the required disclosures are
present and that dead integrations stay gone, so a wrong edit fails the suite
rather than reaching the store.

---

## 5. How to check it worked

```bash
curl -s https://carbsai.pages.dev/privacy | grep -c "Health Connect"   # expect 2
curl -s https://carbsai.pages.dev/privacy | grep -c "Apple Health"     # expect 2

for p in privacy terms delete-account; do
  curl -s -o /dev/null -w "$p %{http_code}\n" "https://carbsai.pages.dev/$p"
done                                                                   # expect 200 x3
```

All three must pass before the Health apps declaration is filed.

---

## 6. One open question for whoever owns the listing

**There is no support page.** `https://carbsai.pages.dev/support` returns HTTP
200, but only because Cloudflare serves `index.html` for every unknown path —
the page it returns is titled "Carbs AI — Legal". There is no `support.html` in
`site/`.

Play requires a support **email**, not a website, and `lumylabsco@gmail.com`
satisfies that. So nothing is blocked. But if `carbsai.pages.dev/support` is
entered in the listing's support-website field, it resolves to the legal
homepage, which reads worse than leaving the field empty.

Two options: leave the field blank and give the email only, or add a real
support page to the emitter so the URL means something. The second is a small
change to `tool/emit_legal.dart` and `legal_content.dart` — ask and it can be
done in the same commit.
