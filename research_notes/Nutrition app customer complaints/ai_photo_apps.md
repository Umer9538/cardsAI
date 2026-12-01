# Customer complaints about AI photo-based calorie/nutrition tracking apps (2024–2026)

Research date: 30 November 2026. Scope: Cal AI, SnapCalorie, Foodvisor, MyFitnessPal Meal Scan, Lose It! Snap It, BitePal, Calo, Municorn, Appediet and similar apps.

Source-quality notes, which apply throughout:
- **MyNetDiary Diet App Scorecards** are the only *systematic*, recurring analysis of 1–2 star reviews found. They count US App Store written reviews per month. MyNetDiary is a **direct competitor** and discloses this. Its ratings are recalculated from that month's written reviews and are *not* the store star average. Its theme counts are produced by an AI prompt and it mostly paraphrases rather than quotes.
- **justuseapp.com** gives verbatim App Store review text, but its sentiment and "legitimacy" scores are automated and unreliable (for example, it labels Cal AI "100% negative" although positive reviews are visible).
- **Trustpilot** samples are small (around 10–13 reviews) and the profiles are unclaimed. Trustpilot's "Calorie AI" (calorieai.io) may **not** be Cal AI. I found no confirmed Trustpilot page for Cal AI.
- Everything else here is anecdote unless it is marked as a study.

---

## 1. Accuracy: calorie and macro error, portions, hidden fats, mixed dishes, drinks

### Takeaway
The strongest systematic evidence comes from a weighed-meal test of Cal AI, MyFitnessPal, Lose It! and Appediet by NIH's NIDDK (NUTRITION 2026, July 2026). It found **systematic underestimation of about a third: 252–345 kcal per meal and about 30 g of fat**, worst on high-fat and keto meals. Researchers think hidden fats (oil, butter, cheese, cream, sauces) are the likely cause. Users mostly complain about absurd one-off errors and about misidentification. Academic benchmarks put frontier vision-LLM calorie MAPE at roughly 21–34% even on clean controlled-feeding photos.

### Cited Findings
**Systematic and academic**
- NIH/NIDDK study, presented at NUTRITION 2026 (American Society for Nutrition, 25–28 July 2026, National Harbor MD). Four apps (MyFitnessPal, Lose It!, Cal AI, Appediet) were tested on **102 standardized meal photos** from an NIH Clinical Center keto-vs-standard diet study. Ingredients were weighed to 0.1 g in a metabolic kitchen. All four apps underestimated calories by about 250–345 kcal per meal on average and fat by about 30 g. Carbohydrates were estimated most consistently. Keto (high-fat) meals were worst. A follow-up on **200+ more meals** showed the same pattern. Researchers: Aaron Hengist, Olivia Charles. — [News-Medical](https://www.news-medical.net/news/20260726/Photo-based-calorie-tracking-apps-fall-short-in-estimating-meal-nutrition.aspx)
- Per-app mean energy underestimate in the same study: **Appediet −252 kcal, MyFitnessPal −327, Lose It! −333 (95% CI 282–383), Cal AI −345**. Lose It! and Cal AI underestimated carbs by about 14 g, and all apps underestimated fat by about 30 g. Meal-to-meal consistency was poor for everything except carbs. Hengist said the underestimation is "especially pronounced for fats". The apps are thought to struggle to detect butter, cooking oil, cheese, cream and sauces. The results are conference findings and **not yet peer reviewed**. — [Newsweek](https://www.newsweek.com/popular-diet-tracking-apps-may-be-missing-hundreds-of-calories-study-finds-12252848); [Healio](https://www.healio.com/news/primary-care/20260804/ai-photobased-calorietracking-tools-underestimate-them-by-33); [ScienceDaily](https://sciencedaily.com/releases/2026/07/260726015237.htm)
- In the same study, MyFitnessPal and Lose It! were **more accurate on higher-calorie meals than on lower-calorie ones**. — [News-Medical](https://www.news-medical.net/news/20260726/Photo-based-calorie-tracking-apps-fall-short-in-estimating-meal-nutrition.aspx)
- ACETADA benchmark (arXiv 2507.07048, 2025): 806 controlled-feeding meal images from 152 adults in Perth, with dietitian-verified weighed labels. Baseline calorie MAE / MAPE by model:
  - GPT-4o: 165.8 kcal / 24.5%
  - GPT-4.1: 170.0 / 23.3%
  - Claude 3.7 Sonnet: 181.7 / 23.9%
  - Gemini 2.5 Pro: 211.0 / 34.1%
  - Qwen2.5-VL: 276 / 33.9%
  - LLaMA-3.2-Vision: 496 / 66.2%

  Adding metadata (GPS, timestamp, food names) lowered MAE by about 76 kcal on average, but only by about 12 kcal for GPT-4o. — [arXiv](https://arxiv.org/html/2507.07048v2)
- ODU study: carbohydrate MAPE was 26.8% for GPT-4.1 and 20.2% for Gemini 2.5 Flash *when given ground-truth weight*. Without the weight, Gemini 2.5 Flash rose to 39.5%. This shows that **portion and weight is the dominant error source**. — [ODU Digital Commons](https://digitalcommons.odu.edu/computerscience_fac_pubs/417) (via search summary; not opened)
- ChatGPT-5 image study (Nutrients 2025, 17(22):3613): accuracy improves significantly when ingredient and preparation context is given in addition to the photo. — [MDPI](https://www.mdpi.com/2072-6643/17/22/3613) (via search summary)
- University of Sydney (Nutrients, Aug 2024; Dr Juliana Chen) screened 800 apps and evaluated 18:
  - AI apps **overestimated beef pho by 49%** and **underestimated pearl milk tea by up to 76%**.
  - Chen: AI "often struggle[s] with mixed dishes, such as spaghetti bolognese or hamburgers", more so with Asian dishes.
  - Manual apps underestimated an Asian diet by 1,520 kJ and overestimated a Western diet by 1,040 kJ.
  - Recognition success was MyFitnessPal 97% and Fastic 92% on 22 images.

  — [University of Sydney](https://sydney.edu.au/news-opinion/news/2024/08/29/ai-food-tracking-apps-need-improvement-to-address-cultural-diversity.html)
- Older (2020): Ji et al., RCT with 72 Canadian adults, an AI photo app vs a dietitian-reviewed 3-day diary. Correlations ranged from 0.04 to 0.51 across nutrients, with significant differences on energy, protein and carbohydrate. — cited in [Fitia](https://fitia.app/learn/article/photo-calorie-apps-accuracy/) (Fitia sells a photo app). Ding et al. 2021: stews, layered bowls and hidden ingredients remained a persistent error source even with three-angle photos. — same source

**Tech press**
- The Verge, "Optimizer" column (Nov 2025), tested AI logging in Ladder, Oura Advisor, January and MyFitnessPal:
  - Ladder put a measured **355 kcal breakfast at 780 kcal**, even after manual edits with exact brands.
  - Oura called edamame, quinoa and brown rice "mashed potatoes and white rice".
  - January called BBQ sauce teriyaki and missed mushrooms.
  - Ladder logged **dal makhani as chicken soup**.
  - Conclusion: "The AI features require extensive manual corrections that negate any time savings from automated logging."

  — [Slashdot summary](https://slashdot.org/story/25/11/21/1724242/ai-nutrition-tracking-stinks), original [The Verge](https://www.theverge.com/column/825219/optimizer-ai-nutrition-tracking-wellness)

**User anecdotes (verbatim)**
- Cal AI, "VERY inaccurate.": "a stick of gum is 75 calories, 4 strawberries are 900 calories" — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- Cal AI, "Extremely inaccurate": "90% of the time the calories are inaccurate and way off." — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- Cal AI, "Not worth the money": "the pictures I take are not even close to being accurate." — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- Cal AI (Oct 2026, paraphrased by the scorecard): "a single food came back at 47,000 calories." — [MyNetDiary Oct 2026](https://www.mynetdiary.com/diet-app-scorecard-october-2026.html)
- BitePal (June 2026, scorecard paraphrase): "calories at double or half of label values" — [MyNetDiary June 2026](https://www.mynetdiary.com/diet-app-scorecard-june-2026.html)
- SnapCalorie (Trustpilot, 21 Jul 2026, 1★): "The app is incredibly inaccurate." — [Trustpilot](https://www.trustpilot.com/review/snapcalorie.com)
- SnapCalorie (Trustpilot, 5 Sep 2025, 1★): "give you *exact* nutrition information for a product that has never existed" — [Trustpilot](https://www.trustpilot.com/review/snapcalorie.com)
- Foodvisor: accuracy complaints focus on mixed dishes, smoothies and layered meals that need manual correction. — [search summary of justuseapp/PissedConsumer](https://justuseapp.com/en/app/1064020872/foodvisor-calorie-counter/reviews) (summary, not verbatim)

### Inferences
- Users notice the *visible absurdities* (900 kcal strawberries, 47,000 kcal food). The *systematic* −30% bias, which comes mostly from fat, is invisible to them and is arguably more harmful: someone can "hit target" every day and not lose weight. Users seldom name that complaint, because they cannot see it.
- Fat (oil, butter, sauce) is the most important hidden-ingredient gap. Prompts or UIs that ask "cooked in oil? sauce?" address the measured failure.
- Carbs were estimated most consistently in the NIH test. This is mildly reassuring for carb-first use, but the ODU numbers (20–40% carb MAPE) are still large for insulin dosing.

### Gaps
- No published weighed-food test of SnapCalorie, Foodvisor, Fitia, Welling, Nutrola or PlateAI was found. A claimed "PlateLens 1.1% error across 180 meals" validation surfaced only in a blog summary and could not be verified.
- No quantified study of *drinks* specifically, beyond the pearl milk tea (−76%) figure.
- No Guardian, NYT or Wired test was found in this pass.

---

## 2. Inconsistency: the same plate or photo gives different numbers

### Takeaway
This is now a top complaint for Cal AI specifically. In October 2026, scan accuracy and inconsistency overtook the paywall as Cal AI's most frequent complaint (17 of 87 reviews). The NIH study also found poor meal-to-meal consistency for everything except carbs.

### Cited Findings
- Cal AI, October 2026: "photo scans that misidentify foods, return different calorie counts for the same plate, and need manual correction". One reviewer "scanned the same plate twice and got two readings". Accuracy was the #1 complaint, at 17 of 87 reviews. — [MyNetDiary Oct 2026](https://www.mynetdiary.com/diet-app-scorecard-october-2026.html)
- Cal AI, "Poor": "results varied each time." — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- Cal AI, "Needs work": different results for the same item. — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- Calo (April 2026): complaints include "inconsistent rescans". — [MyNetDiary April 2026](https://www.mynetdiary.com/diet-app-scorecard-april-2026.html)
- NIH study: "consistency from meal to meal was poor for everything except carbohydrates". — [Newsweek](https://www.newsweek.com/popular-diet-tracking-apps-may-be-missing-hundreds-of-calories-study-finds-12252848) (search-result summary)

### Inferences
- Inconsistency is the fastest trust-killer, because a user can discover it by themselves in seconds. Caching per photo and deterministic re-display directly address the reported scenario of scanning the same plate twice. Rescans of *different* photos of one plate will still vary.

### Gaps
- No quantified test of the test-retest variance of any commercial app was found.

---

## 3. Correction friction

### Takeaway
Users complain that the "fix" flow re-runs the AI rather than letting them set numbers, that fixes do not update macros, that logged meals cannot be edited, and that manual correction erases the time saved. Explicit paywalling of *correction* was not found. What is reported as paywalled is barcode scanning and macro views.

### Cited Findings
- Cal AI, "Very bad for those who have experience tracking cals/macros.": "Doesn't work, just re runs the prompt instead of training the AI." — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- Cal AI, "Great except…": the fix feature "seems to never adjust macros or calories." — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- Cal AI, "Was excited about it but not anymore": "I just end up editing the calories and the protein and everything else manually" — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- BitePal (April 2026): "inability to edit logged meals", missing fibre tracking, and scans users had to correct manually. — [MyNetDiary April 2026](https://www.mynetdiary.com/diet-app-scorecard-april-2026.html)
- Municorn (June 2026): "inability to edit entries". — [MyNetDiary June 2026](https://www.mynetdiary.com/diet-app-scorecard-june-2026.html)
- Calo (October 2026): most users find its estimates accurate "after minor corrections", with 20 compliments vs 5 complaints on AI accuracy. This is the positive pattern: correction is accepted when it is easy. — [MyNetDiary Oct 2026](https://www.mynetdiary.com/diet-app-scorecard-october-2026.html)
- The Verge: corrections "negate any time savings". — [Slashdot/The Verge](https://slashdot.org/story/25/11/21/1724242/ai-nutrition-tracking-stinks)
- Paywalled features in adjacent apps: BitePal moved macros behind the paywall (June 2026), Lose It! paywalled "barcode scanning and now macro breakdowns", MyFitnessPal paywalled its barcode scanner, and MyNetDiary's AI meal-photo feature is paywalled. — [MyNetDiary June 2026](https://www.mynetdiary.com/diet-app-scorecard-june-2026.html); [April 2026](https://www.mynetdiary.com/diet-app-scorecard-april-2026.html)

### Inferences
- Users want direct numeric override, an edit that sticks, and editing after logging. A "describe the fix" step that re-prompts the model is perceived as broken.

### Gaps
- No source found showing correction itself behind a paywall in a named AI photo app.

---

## 4. Misidentification and non-Western foods

### Takeaway
Misidentification is common in user reviews (chicken as potato chips) and in press tests (dal makhani as chicken soup). Mixed and Asian dishes are documented as worse in academic work.

### Cited Findings
- BitePal (June 2026): "chicken identified as potato chips" — [MyNetDiary June 2026](https://www.mynetdiary.com/diet-app-scorecard-june-2026.html)
- Municorn (June 2026): "refund requests denied after the app misread foods" — [MyNetDiary June 2026](https://www.mynetdiary.com/diet-app-scorecard-june-2026.html)
- SnapCalorie (Trustpilot, 27 Feb 2026): "Detection of meals is very unreliable". SnapCalorie (Trustpilot, 18 Feb 2026): "But often it's completely wrong". — [Trustpilot](https://www.trustpilot.com/review/snapcalorie.com)
- The Verge: none of the apps "could … log ethnic foods accurately". Dal makhani was logged as chicken soup, and edamame/quinoa as mashed potato/white rice. — [Slashdot/The Verge](https://slashdot.org/story/25/11/21/1724242/ai-nutrition-tracking-stinks)
- University of Sydney 2024: AI apps detect separated Western foods better, while mixed and Asian dishes are worse (pho +49%, pearl milk tea −76%). — [University of Sydney](https://sydney.edu.au/news-opinion/news/2024/08/29/ai-food-tracking-apps-need-improvement-to-address-cultural-diversity.html)

### Inferences
- For a South Asian or Middle Eastern audience, mixed curries and rice dishes are the high-risk category. A clarifying question about the dish name and the oil used is what the evidence supports.

### Gaps
- No user-review corpus was found specifically from South Asian markets (Google Play India or Pakistan).

---

## 5. Paywall, onboarding, trials, auto-renew, refunds

### Takeaway
For Cal AI the paywall was the #1 complaint cluster until September 2026: a **long quiz that ends in a mandatory trial or subscription with no free use**. Billing, failed cancellation, and refunds handled by an AI bot are the other major one-star driver across Cal AI, BitePal, Municorn, SnapCalorie and Foodvisor.

### Cited Findings
- Cal AI, June 2026 (rating 2.42 across 125 reviews): the largest cluster was "discovering, after a long onboarding questionnaire, that the app requires a paid subscription". "scam" recurs in one-star reviews. — [MyNetDiary June 2026](https://www.mynetdiary.com/diet-app-scorecard-june-2026.html)
- Cal AI, September vs October 2026: paywall complaints fell from **20 to 11** reviews. They describe "a long questionnaire that ends at a mandatory trial or subscription". Eight reviewers reported trial charges, cancellations they could not complete, or refunds they could not get, with "refund requests left with an AI support bot". The October review average was **2.94**, against **4.8★** on the store page. — [MyNetDiary Oct 2026](https://www.mynetdiary.com/diet-app-scorecard-october-2026.html)
- Cal AI, April 2026 (1.92 across 208 reviews):
  - annual subscriptions stopping after about a month, with "no subscription found" despite payment
  - surprise post-trial charges
  - broken family-plan invites
  - crashes, freezing and login loops
  - "several reviewers flagged dangerously low calorie targets ranging from 200 to 1,100 per day" (unverified paraphrase, no review text)

  — [MyNetDiary April 2026](https://www.mynetdiary.com/diet-app-scorecard-april-2026.html)
- June 2026 scorecard: "post-cancellation charges, denied refunds, and payments routed through third-party processors" dominated one-star reviews for **BitePal, Cal AI and Municorn**. Municorn: "refund requests bounced to Apple and denied". — [MyNetDiary June 2026](https://www.mynetdiary.com/diet-app-scorecard-june-2026.html)
- Municorn: **15–45 minute onboarding** leading to a forced paywall. — [MyNetDiary April 2026](https://www.mynetdiary.com/diet-app-scorecard-april-2026.html)
- Cal AI, verbatim App Store reviews:
  - "No trial option?!!!": "you CANNOT even try CalAI out before paying."
  - "Pricing": "nothing is usable without selecting a monthly or annual plan."
  - 25 Jun 2025: "Thought I was trying the free 3-day trial but it took out a year's subscription."
  - 14 May 2025: "Once you download it, there is no way to cancel."
  - "Did not receive access to unlimited scanning after payment": "Fully paid for a years worth of unlimited today but I am unable to access the feature after updating."
  - "I wish I could get a refund for the $50 bucks I spent."

  — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- BitePal (April 2026): charges after cancellation, hidden price increases, cancellation that needs the website as well as the app, support that is "unresponsive or AI-only", and chargebacks. — [MyNetDiary April 2026](https://www.mynetdiary.com/diet-app-scorecard-april-2026.html). BitePal's Trustpilot is nonetheless **4.6 across 3,902 reviews**, with 6% one-star. Its visible low reviews concern refunds: "Very fast response but couldn't refund my money" (29 Nov 2026). — [Trustpilot](https://ca.trustpilot.com/review/bitepal.app)
- SnapCalorie (Trustpilot, 2.6 across 10 reviews, 80% one-star):
  - "Says 'FREE' - it's not." (21 Jul 2026)
  - "Not free Not accurate Just a scam" (25 Jul 2026)
  - "Snapcalorie charged my credit card 'via link' for a product we never signed up for." (14 Jan 2026)
  - a refund refused because a trial a year earlier had become a yearly plan

  — [Trustpilot](https://www.trustpilot.com/review/snapcalorie.com)
- Foodvisor: refund difficulty "even if you have had it for a couple of days", charges after cancelling, and a 14-day refund request denied. — search summary of [justuseapp](https://justuseapp.com/en/app/1064020872/foodvisor-calorie-counter/reviews) / [PissedConsumer](https://www.pissedconsumer.com/foodvisor/RT-F.html) (not opened; treat as secondary)
- Lose It! (June 2026): cancellation difficulties, surprise charges, and paywalled barcode scanning and macros. — [MyNetDiary June 2026](https://www.mynetdiary.com/diet-app-scorecard-june-2026.html)
- Review authenticity: Cal AI, BitePal, Municorn, MyFitnessPal and others were flagged for suspicious patterns: brief generic five-star reviews, pre-use five-star ratings, and bimodal distributions. — [MyNetDiary April 2026](https://www.mynetdiary.com/diet-app-scorecard-april-2026.html)

### Inferences
- A paywall placed before any scan is the single biggest *avoidable* one-star driver for Cal AI-style apps. Letting someone scan before paying, and making cancellation and refunds obvious, removes most of this category.
- An AI-only support bot for refunds is a distinct, named grievance.

### Gaps
- No exact Google Play complaint breakdowns were found. The data is App Store (US) centric.

---

## 6. Speed, failures, crashes, scan limits

### Takeaway
Speed is rarely named as a complaint. Failures are: processing errors after payment, freezes, login loops, and paid features not unlocking.

### Cited Findings
- Cal AI, "Took my money and now won't function": "CalAI gave an error in processing the photo." — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- Cal AI, "Can't Even Get Started": "It registers my taps, but nothing happens." Cal AI, "Issues constantly": "90% of the functions currently do not work." — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)
- Cal AI (June 2026): failed Apple Health writes and freezing. — [MyNetDiary June 2026](https://www.mynetdiary.com/diet-app-scorecard-june-2026.html)
- SnapCalorie (Trustpilot, 20 Apr 2026): "slow, unreliable - waste of money" — [Trustpilot](https://www.trustpilot.com/review/snapcalorie.com)
- Calorie AI (calorieai.io; identity with Cal AI unconfirmed): worked for six days, then lost logged meals and miscalculated calories, and the support email did not work. — [Trustpilot](https://pl.trustpilot.com/review/calorieai.io)

### Gaps
- No latency measurements of commercial apps were found. Complaints about scan limits on free tiers were not surfaced in this pass.

---

## 7. Trust, and why users stop trusting the numbers; what they want instead

### Takeaway
Trust breaks on three things: (a) absurd single estimates, (b) the same food giving two numbers, and (c) corrections that do not stick. Praise clusters on "easy photo logging" combined with easy correction (Calo), and on weight-loss results. Users and experts ask for weighed, verified databases behind the AI, for context prompts (ingredients, oil, preparation), and for honest free trials.

### Cited Findings
- Cal AI's top praise is "Easy photo logging; weight-loss results", with reported losses of 12–76 lb, alongside its 2.94 complaint score. — [MyNetDiary Oct 2026](https://www.mynetdiary.com/diet-app-scorecard-october-2026.html)
- Calo is praised when estimates are accurate "after minor corrections". — [MyNetDiary Oct 2026](https://www.mynetdiary.com/diet-app-scorecard-october-2026.html)
- NIH researchers suggest combining photo features with traditional diet-quality measures. — [search summary of HealthDay/NIH coverage](https://www.medicinenet.com/how_accurate_are_photo_based_calorie_apps/news.htm)
- Context improves accuracy, in both ChatGPT-5 and ACETADA. — [MDPI](https://www.mdpi.com/2072-6643/17/22/3613); [arXiv](https://arxiv.org/html/2507.07048v2)
- University of Sydney recommends involving dietitians in app development, diverse training images, expanded composition databases, and teaching users to take good photos. — [University of Sydney](https://sydney.edu.au/news-opinion/news/2024/08/29/ai-food-tracking-apps-need-improvement-to-address-cultural-diversity.html)
- An experienced tracker (Cal AI review title): "Very bad for those who have experience tracking cals/macros." Experienced users defect first. — [justuseapp](https://justuseapp.com/en/app/6480417616/cal-ai-calorie-tracker/reviews)

### Inferences
Ranking of 1–2 star complaint frequency, from the MyNetDiary monthly counts and justuseapp samples (App Store US only):
1. Paywall after onboarding, or no free use.
2. Billing, cancellation and refunds.
3. Inaccurate or inconsistent scans (rising; #1 for Cal AI by October 2026).
4. Bugs and crashes.
5. Correction or editing failures.

Low calorie targets are a rarer but severe safety complaint.

### Gaps
- The Reddit threads (r/CalAI, r/loseit, r/CICO) were not reached by search in this pass, so there are no verbatim Reddit quotes.
- No App Store data from Welling, Fitia, Nutrola or PlateAI. Welling has a Trustpilot page ([ca.trustpilot.com/review/welling.ai](https://ca.trustpilot.com/review/welling.ai)) that was not opened.
- No Google Play review analysis was found.
