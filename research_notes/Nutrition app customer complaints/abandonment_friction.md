# Why People Abandon Calorie/Nutrition Tracking, and the Day-to-Day Friction of Logging

Scope note: compiled 30 Nov 2026 from web search + full-text fetches. **Reddit (r/loseit, r/CICO, r/MacroFactor, etc.) could not be reached at all — the search tool refuses reddit.com and fetching was not possible — so no Reddit verbatim quotes are included.** Community material below is limited to the MyFitnessPal/FatSecret/CalorieCount forum analysis inside Cordeiro et al., a social-media analysis (UCL/Loughborough), and forum snippets. Treat the community-quote coverage as thin.

## 1. Academic evidence on abandonment and adherence (retention curves, reasons for quitting)

### Takeaway
Abandonment is the norm, and it happens fast: in trials, fewer than half of participants are still tracking by ~week 9–10, and in the wild only ~2.6% of a photo food app's 190k downloaders became active users. The top stated reason for quitting health apps is data-entry time; in food journaling specifically, effort/tedium and forgetting dominate, with a sizeable minority quitting simply because they "got what they needed".

### Cited Findings
- **Krebs & Duncan (2015), national US survey, n=1,604:** of 934 who had downloaded a health app, 45.7% had stopped using some. Reasons: too much time to enter data **44.5%**, loss of interest **40.5%**, hidden costs **36.1%**, too confusing **32.8%**, plus unwanted data sharing. Fitness and nutrition were the most-used categories. — [JMIR mHealth uHealth 2015;3(4):e101](https://mhealth.jmir.org/2015/4/e101)
- **Cordeiro et al. (CHI 2015) "Barriers and Negative Nudges":** survey of 141 food journalers — 47 active, **94 lapsed (~67%)** — plus 5,526 posts in 627 threads from MyFitnessPal, FatSecret and CalorieCount forums. — [PMC4755274](https://pmc.ncbi.nlm.nih.gov/articles/PMC4755274)
  - Respondents described journaling as "too much effort" (31), "time-consuming" (27), "tedious" (16). — [PMC4755274](https://pmc.ncbi.nlm.nih.gov/articles/PMC4755274)
  - Of the 94 lapsed: ~23% (22) stopped because they had **got enough benefit**; ~13% (12) journal periodically rather than continuously. — [PMC4755274](https://pmc.ncbi.nlm.nih.gov/articles/PMC4755274)
  - **Forgetting is the most-cited reason for missed entries**; missed entries skew totals, which itself leads to abandonment. — [PMC4755274](https://pmc.ncbi.nlm.nih.gov/articles/PMC4755274)
  - Lead author's design conclusion (Fogarty): "Instead of attempting to capture the elusive 'everything,' the results suggest creating a diversity of journal designs to support specific goals." — [UW CSE news, 2015](https://news.cs.washington.edu/2015/04/16/barriers-and-negative-nudges-uw-cse-research-team-led-by-james-fogarty-co-authors-new-study-of-mobile-food-journaling/)
- **Helander et al. (2014), The Eatery (photo food app), n=189,770 downloaders:** only **2.58% (4,895)** were classified as active users; the active users may already have been healthy eaters. — [JMIR 2014;16(4):e109](https://jmir.org/2014/4/e109)  (Press coverage restates this as "only 3% of 190,000 downloads still used after a week" — [Big Think](https://bigthink.com/surprising-science/why-so-many-people-quit-food-logging-apps-in-the-first-week/); the paper's own definition of "active" should be preferred.)
- **Turner-McGrievy et al. (2019), two 6-month remote trials, 91 completers:** mean tracking 87.7 of 168 days (~3.6 days/week); App group 4.1 days/wk, Bite Counter 3.6, **Photo 2.4**. Photo-group eating occasions logged fell from ~40.1 in weeks 1–4 to 10.4 in weeks 13–16 and 6.9 in the final 4 weeks. The last week in which at least half of participants met criteria: **week 9 for any tracking, week 10 for ≥2 eating occasions/day**. — [PMC6856872](https://pmc.ncbi.nlm.nih.gov/articles/PMC6856872)
  - Best adherence definition: **days with at least two eating occasions tracked** (R²=0.27, P<0.001); each such day ≈ 0.09 kg more loss. Other definitions: any-tracking days R²=0.25; total eating occasions 0.21; days until tracking ceased 0.21. — [PMC6856872](https://pmc.ncbi.nlm.nih.gov/articles/PMC6856872)
  - The authors say self-monitoring "decline[s] quickly", and midpoint assessments did not reverse it; they recommend early/adaptive intervention. — [PMC6856872](https://pmc.ncbi.nlm.nih.gov/articles/PMC6856872)
- **DIET Mobile trial (Turner-McGrievy 2017, n=81):** days tracked 90.7 (app) vs 68.4 (Bite Counter), not significantly different; weight loss correlated with days tracked (r=−0.33). — [Turner-McGrievy 2017 PDF](https://cecas.clemson.edu/~ahoover/bite-counter/Turner-McGrievy-2017.pdf)
- **Patel et al. (2019), MyFitnessPal, 12 weeks, n=105:** median diet-tracking days/week was 1.9 (Sequential), 5.3 (Simultaneous), 2.9 (App-only). — [JMIR mHealth 2019;7(2):e12209 / PubMed 30816851](https://pubmed.ncbi.nlm.nih.gov/30816851/)
- **Patel et al. (2022), simplified vs detailed logging, 3-month pilot:** logging only high-calorie "red zone" foods on a checklist → food logged on a **median 97% of days vs 49%** for full logging in Fitbit, with **equal weight loss** (−3.3 vs −3.4 kg). — [JMIR Formative Research 2022, e42191](https://formative.jmir.org/2022/12/e42191/PDF)
- **Industry retention benchmarks (Day-30, Health & Fitness):** 3.9% iOS / 3.4% Android ([Braze, AppsFlyer-based](https://www.braze.com/resources/articles/mobile-app-retention)); ~3% (AppsFlyer) vs 8% (Adjust, from 27% Day-1) ([Business of Apps](https://businessofapps.com/data/health-fitness-app-benchmarks)). Definitions differ (classic Day-N vs rolling) and vendor methods are not always stated.

### Inferences
- The retention curve is front-loaded: the critical window is roughly the first 2–10 weeks; interventions that only kick in at "midpoint" are too late.
- Quitting is not always failure: ~1 in 4 lapsed journalers stopped because they had learned what they needed. A product could treat "graduation" / periodic tracking as a supported mode rather than churn.
- Lowering the bar (log fewer things, but log daily) can preserve outcomes while doubling adherence (Patel 2022). "Two eating occasions a day" is a defensible, evidence-backed minimum target.

### Gaps
- Lieffers & Hanning: I could not locate a 2012 review by that pair through search; only a later (2019) fruit/vegetable app review by the group and a Chen/Lieffers/Hanning/Allman-Farinelli survey noting that self-monitoring in existing apps was "burdensome" ([PMC5392206 listing](https://pmc.ncbi.nlm.nih.gov/articles/PMC5392206)). Exact findings not verified.
- No large-scale published commercial retention curve for MyFitnessPal/Lose It! was found in this pass.

## 2. Logging time and burden (time per log, fraction of meals logged, mixed dishes, eating out, weekends, social eating)

### Takeaway
Successful loggers spend ~23 min/day in month one falling to ~15 min/day by month six; frequency, not detail, predicts success. Difficulty is wildly uneven by food type — packaged food is easy, home-cooked and party food are hard — which nudges people toward easy-to-log (often less healthy) food. Photo logging is expected to be easier but in a field study was harder and less sustained.

### Cited Findings
- **Harvey et al. (2019, *Obesity*, n=142):** participants who lost ≥10% spent **23.2 min/day** logging in month 1, falling to **14.6 min/day** by month 6. Neither time spent nor detail level predicted success; frequency did. Harvey: "Those who self-monitored three or more time per day, and were consistent day after day, were the most successful." The time drop was attributed to growing efficiency and the program's autocomplete. — [PubMed 30801989](https://pubmed.ncbi.nlm.nih.gov/30801989/); [UVM news](https://www.uvm.edu/uvmnews/news/most-effective-weight-loss-strategy-really-hard)
- **Difficulty imbalance (Cordeiro 2015, 7-point ease scale):** packaged food **6.5**, fast food **6.3**, home-cooked **4.6**, food at parties **2.9**. Authors flag this as a negative nudge: users may avoid healthier, harder-to-log foods. — [PMC4755274](https://pmc.ncbi.nlm.nih.gov/articles/PMC4755274)
- **Unknowns:** uncertainty about ingredients, preparation (27 mentions) and portion size (39) undermine entries; database problems include inaccurate entries, missing common foods and user-generated duplicates. Restaurant, buffet, party and friends' food is hard; delayed logging leads to forgotten items. — [PMC4755274](https://pmc.ncbi.nlm.nih.gov/articles/PMC4755274)
- **Social eating / stigma:** users avoided logging around others, avoided asking hosts about ingredients, and sometimes avoided social eating altogether. — [PMC4755274](https://pmc.ncbi.nlm.nih.gov/articles/PMC4755274)
- **Weekends:** a MyFitnessPal forum member describes "missing a weekend here or there, or missing entire meals on certain days" as typical. — [MyFitnessPal Community](https://community.myfitnesspal.com/en/discussions/tagged/food-logging/p4) (snippet via search; thread text not retrievable)
- **Photo vs text — Silverman, Barasch, Diehl & Zauberman (2022, *J. Assoc. Consumer Research*), "Harder Than You Think":** people predicted photo logging would be easier, but in a week-long field study photo loggers found it **more difficult, logged less of what they ate, and were less likely to continue**; Yale coverage says photo users were less consistent, more likely to stop, and less satisfied. — [JACR](https://www.journals.uchicago.edu/doi/10.1086/720444); [Yale News, Sept 2022](https://news.yale.edu/2022/09/15/when-counting-calories-words-are-more-valuable-pictures) (page returned 404 on fetch; content via search snippet). Whether assignment was randomized was not confirmed.
- **Photo arm in Turner-McGrievy 2019** tracked the fewest days (2.4/wk vs 4.1 for app). — [PMC6856872](https://pmc.ncbi.nlm.nih.gov/articles/PMC6856872)
- **Image-based assessment cannot capture meals already eaten**; tailored prompting improved adherence to image-based dietary assessment in a randomized crossover trial (n=30). — [Lee et al., JMIR mHealth 2024;12:e52074](https://mhealth.jmir.org/2024/1/e52074)

### Inferences
- An AI photo pipeline removes the database-search step but does not remove the *remembering* step; and photos are impossible after the fact, so a text/"describe it" fallback and "already ate it" path matter.
- The ease gap (packaged 6.5 vs party 2.9) is where an estimator adds the most value: the hardest-to-log situations are exactly where AI estimation from a description/photo beats database search.
- Autocomplete/recents were credited with the time falling from 23 to 15 minutes — supports investing in recall features.

### Gaps
- No reliable published figure for "fraction of meals logged" in commercial apps; only trial measures (days/week, occasions).
- No 2023–2026 RCT directly comparing AI photo logging to text logging on burden/adherence was found.

## 3. Motivation: guilt, shame, "red numbers", streaks, notifications, plateaus, unrealistic targets

### Takeaway
Guilt and shame are a recurring, documented cause of disengagement — triggered by over-target feedback, reminders after a lapse, and social comparison. A correlational literature links tracker use to eating-disorder symptoms, though an RCT did not find increased risk. Some apps (MacroFactor) now market explicitly "no red numbers, no shaming".

### Cited Findings
- **Guilt/shame/obsession (Cordeiro 2015):** some users felt guilty, avoided logging "unhealthy" foods, or became preoccupied with calories; one linked it to disordered eating. Embarrassment led some to hide or privatise diaries. Social features: support helped, but **no comments, friends quitting, or lagging peers** hurt. — [PMC4755274](https://pmc.ncbi.nlm.nih.gov/articles/PMC4755274)
- **Alhajri et al. (2026, JMIR mHealth, qualitative, weight & glycaemic apps):** relapse was "frequently experienced as emotional disengagement, characterized by guilt, shame, identity threat, and loss of meaning"; reminders and feedback "not only support accountability but also trigger guilt and shame among users when goals are not met." — [JMIR mHealth 2026;e94792](https://mhealth.jmir.org/2026/1/e94792)
- **Honary et al. (2019, JMIR review):** concerns include social isolation from personal regimens, "fear of receiving negative responses when targets are not achieved", feeling controlled by the app, and guilt formation from persuasive design. — [JMIR mHealth 2019;e14239](https://mhealth.jmir.org/2019/6/e14239)
- **UCL/Loughborough analysis (British Journal of Health Psychology, reported Nov 2025):** ~60,000 posts on X, ~13,000 with negative keywords, more than half mentioning MyFitnessPal; themes of "guilt, irritation and shame", users "starving too often", and one user post: "you'll end up with a deficit that's unachievable, unsustainable and very unhealthy." Researchers: apps "may have the counterproductive effect of ultimately reducing users' motivation." — [Athletech News](https://athletechnews.com/popular-fitness-apps-may-reduce-motivation-study/)
- **Eating-disorder signal:** Simpson & Mazzeo (2017), 493 college students — tracker users showed higher eating concern and dietary restraint controlling for BMI ([PubMed 28214452](https://pubmed.ncbi.nlm.nih.gov/28214452/)); Levinson et al. (2017) ED clinic sample, n=105 — ~75% used MyFitnessPal and **73% of those felt it contributed to their eating disorder** ([PubMed 28843591](https://pubmed.ncbi.nlm.nih.gov/28843591/)); men who used MFP had higher ED symptoms than non-users (2019, [PubMed 30772765](https://pubmed.ncbi.nlm.nih.gov/30772765/)). **Contradicted by** an RCT in undergraduate women where assignment to app self-monitoring did not change ED risk ([PMC8485346](https://pmc.ncbi.nlm.nih.gov/articles/PMC8485346)). Evidence is largely correlational.
- **"Adherence-neutral" design (MacroFactor):** no shame-based visuals when someone eats a "bad" food or exceeds targets, and no coaching that tries to make users "compensate"; adjustments are based "on what you actually did, not what you were 'supposed' to do." App Store copy: no "warnings, red numbers, or shaming" when over target. — [MacroFactor smart coach page](https://macrofactorapp.com/?p=4998); [App Store listing](https://apps.apple.com/app/id1553503471). A third-party (competitor-authored) review claims it also avoids "streak-shaming" — [GainFrame](https://gainframe.app/blog/macrofactor-review/); no first-party MacroFactor statement on streaks was found.
- **Plateau / not losing:** MyFitnessPal forum threads titled "Why isn't the scale moving?" and "Not losing - don't know why" exist in volume — [MFP Community](https://community.myfitnesspal.com/en/discussion/comment/48231031), [MFP Community](https://community.myfitnesspal.com/en/discussion/comment/42189704) (thread text not retrievable).
- **Social features declining:** MyFitnessPal retired its Newsfeed in June 2024 for low usage; logging streak and shared meals remain. — [MFP Support](https://support.myfitnesspal.com/hc/en-us/articles/26953529858317-Retiring-the-Newsfeed-feature-by-the-end-of-June-2024)

### Inferences
- Reminders sent after a lapse risk being read as reproach; the copy and timing of "you missed a day" messages should be framed as an invitation, not a report card.
- Neutral (uncoloured) over-target feedback and plans computed from actual behaviour are a market-validated response to shame complaints.
- Unrealistic deficits ("starving too often") are a motivation killer in their own right — target floors and deficit caps double as retention features.

### Gaps
- No peer-reviewed study isolating **streak mechanics** (strict vs forgiving streaks) in diet apps was found.
- No quantitative study of which notification types users find annoying vs helpful in diet apps was found in this pass; evidence is qualitative (Alhajri 2026, Honary 2019) and the tailored-vs-generic prompting trial (Lee 2024).
- No direct academic source for "maintenance-phase" abandonment.

## 4. Onboarding: long quizzes, paywall at the end, drop-off

### Takeaway
Day 0 is where subscription decisions happen (82% of trial starts on install day, cross-category), which is why category apps put the paywall at the end of onboarding. Health & Fitness median trial-to-paid is ~40%. No sourced data was found on quiz length vs completion specifically.

### Cited Findings
- **82% of trial starts occur on the install day** (cross-category, RevenueCat 2025). — [RevenueCat State of Subscription Apps 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)
- Health & Fitness median trial-to-paid **39.9%**, top decile **68.3%** (secondary report citing RevenueCat). — [Athletech News](https://athletechnews.com/?p=124212)
- Health & Fitness favours 5–9-day trials; trials ≤4 days convert worse (median 25.5%) than 17+ day trials (42.5%) (cross-category). Health & Fitness has high revenue per install but also unusually high refund rates. — [RevenueCat 2026](https://www.revenuecat.com/state-of-subscription-apps-2026/)
- Krebs & Duncan: **hidden costs (36.1%)** were the third most common reason for abandoning a health app. — [JMIR 2015](https://mhealth.jmir.org/2015/4/e101)

### Inferences
- A surprise paywall after a long quiz maps onto the "hidden costs" abandonment reason; transparent pricing earlier reduces that specific complaint.

### Gaps
- No sourced funnel data on onboarding-quiz length vs drop-off for nutrition apps (vendor claims exist but were not verified).

## 5. What keeps people tracking long-term (features)

### Takeaway
Evidence favours anything that lowers per-entry effort and keeps frequency up: autocomplete/recents (credited with cutting logging time ~37%), simplified "log less but daily" modes, tailored prompts, and support/encouragement. Direct user testimony on saved meals/copy-meal/adaptive TDEE could not be gathered because Reddit was inaccessible.

### Cited Findings
- Autocomplete after a few letters was credited for logging time falling from 23.2 to 14.6 min/day. — [UVM news](https://www.uvm.edu/uvmnews/news/most-effective-weight-loss-strategy-really-hard); [PubMed 30801989](https://pubmed.ncbi.nlm.nih.gov/30801989/)
- Simplified logging (red-zone checklist) doubled days logged (97% vs 49%) with equal weight loss. — [JMIR Formative 2022](https://formative.jmir.org/2022/12/e42191/PDF)
- Logging consistently (≥3 times/day, day after day) predicted success more than detail. — [UVM news](https://www.uvm.edu/uvmnews/news/most-effective-weight-loss-strategy-really-hard)
- Encouragement and mutual support helped habits (Cordeiro). — [PMC4755274](https://pmc.ncbi.nlm.nih.gov/articles/PMC4755274)
- Adaptive coaching that adjusts from actual intake/weight without punishing misses (MacroFactor "adherence neutral"). — [MacroFactor](https://macrofactorapp.com/?p=4998)
- Forum users report regain when they stop: "when they stop counting now, their weight creeps back on" (paraphrase from HealthUnlocked Weight Loss Support) — [HealthUnlocked](https://healthunlocked.com/weight-loss-support/posts/136184924/down-but-not-out-quite); others describe being "tired of counting but worried about regaining" — [HealthUnlocked Healthy Eating](https://healthunlocked.com/healthyeating/posts/145049067/not-counting-calories). (Search-tool paraphrases, not confirmed verbatim.)

### Inferences
- Recents/saved meals/"log again" are the practical form of the autocomplete effect and target the forgetting + effort barriers simultaneously.
- Supporting periodic or "lite" tracking (e.g. maintenance mode) could retain the ~23% who quit because they "got enough benefit".

### Gaps
- **No verbatim Reddit quotes** (r/loseit, r/CICO, r/MacroFactor) — the domain is blocked to this tool. A human should collect these directly.
- MyFitnessPal community thread "Anybody else get tired of counting calories?" exists ([link](https://community.myfitnesspal.com/en/discussion/comment/42896010)) but its post text could not be retrieved.
- No study measuring the retention effect of specific features (quick add, copy meal, weekly averages, adaptive TDEE, forgiving streaks) was found.
