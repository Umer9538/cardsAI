# Nutrition-tracking pain points: South Asian / Middle Eastern users, and people with diabetes

Researched 30 November 2026. Every quote below is verbatim from a page I fetched, unless it is marked
*(search snippet)*. A search snippet is a search engine's excerpt that I could not open in full, so its
wording and context are less certain. Several key pages blocked automated fetching: diabettech.com, the
JMIR Diabetes article, PubMed abstracts, conexiant.com and diabetesatlas.org (redirect loop). None of my
searches returned a Reddit thread, so **these notes contain no Reddit quotes.** That is a real gap.

## (1) How calorie/nutrition apps fail South Asian (PK/IN/BD) and Middle Eastern/Gulf users

### Takeaway
Two complaints recur: mainstream apps cover desi and Gulf home-cooked dishes poorly, and portion and
recipe variation (oil, ghee, roti count) matter as much as the database. Little independent testing
exists. Most of the evidence is App Store copy from new "desi" AI trackers and the academic record that
Gulf food-composition data is thin. For HealthifyMe, the dominant local app, most complaints are about
refunds, EMI instalments and payment rather than food data.

### Cited Findings

**Database coverage, desi food**
- A wave of niche "desi" trackers, each positioning itself against the mainstream apps' poor coverage of desi food, supports the existence of the gap. Examples: RotiCal ("Desi Calorie Tracker", voice logging, AI estimates), Khana, MasalaFit, calog.cc (chat-based tracker "pre-loaded with Pakistani food") and Desi Fitness (calorie counts for "famous desi foods such as nihari and biryani"). — [RotiCal](https://apps.apple.com/app/id6749145284); [Khana](https://apps.apple.com/app/id6745111999); [calog.cc on Product Hunt](https://www.producthunt.com/posts/calog-cc); [Desi Fitness](https://apps.apple.com/hn/app/desi-fitness/id1587960634)
- An App Store reviewer of MasalaFit says other calorie trackers make it "very difficult to track desi dishes". Another says other apps have "many inaccuracies when it comes to Indian food" *(search snippets; listings not fetched)*. — [search results incl. Indian Calorie / MasalaFit listings](https://apps.apple.com/app/id6756403671)
- calog.cc's launch post says a search for "roti" in existing apps returns wrong results *(search snippet)*. — [Product Hunt](https://www.producthunt.com/posts/1142446)
- RotiCal's own listing concedes that "desi dish values may vary with portion size and cooking method" *(search snippet)*. — [RotiCal](https://apps.apple.com/app/id6749145284)
- A Pakistan App Store reviewer praised MyFitnessPal for including "some desi dishes", which suggests patchy coverage *(search snippet)*. — [MyFitnessPal PK store](https://apps.apple.com/pk/app/myfitnesspal/id341232718)
- Vendor blogs argue that portion size is the bigger error than the database: one roti's variation swings a home-cooked meal by about 10% and a restaurant meal by 30% or more. Generic database entries assume standardised recipes rather than home cooking. **These are vendor marketing claims (NutriScan, Nutrola), not independent tests.** Nutrola's table putting rivals at about 42–49% accuracy on thali and biryani has no visible methodology. — [NutriScan](https://nutriscan.app/blog/posts/best-app-for-indian-food-tracking-2026-21eec085b9); [Nutrola](https://nutrola.app/en/blog/why-ai-calorie-trackers-fail-at-local-food-and-which-ones-dont)

**Database coverage, Gulf/Arab food (academic)**
- Gulf researchers describe "currently available FCDB for Gulf Cooperation Council countries" as limited, say "Food Composition Tables (FCTs) for Middle Eastern foods are limited in terms of foods and nutrients", and note that GCC researchers "have used food composition databases (FCDB) from non-representative" populations. Bawajeeh et al. built a 2,016-item Arabic food-composition database for Saudi Arabia and Kuwait inside an Arabic myfood24 (J Food Compos Anal, 2021, **older than 2022**). — [White Rose eprint](https://eprints.whiterose.ac.uk/175374/)
- National tables now exist. Saudi SFDA's Saudi Food Composition Tables cover 130 Saudi dishes in Arabic and English (2026 PDF). Bahrain's 2025 food composition book covers 82 traditional dishes and 113 market products, chosen from a 24-hour recall study of 470 people. These are candidate sources for kabsa, mandi and similar dishes. — [SFDA SFCT](https://www.sfda.gov.sa/sites/default/files/2026-04/SFCT-E.pdf); [Bahrain MoH FCT 2025](https://youth.moh.gov.bh/Content/Upload/File/638913870833462746-FCT-book_2025_.pdf)
- A UAE/Kuwait food-frequency study (mid-2000s, **old**) had to build its own nutrient database because standard ones lacked local mixed dishes: "we created a new nutrient database appropriate for local foods" *(search snippet)*. — [Springer, Nutr J 2005](https://link.springer.com/doi/10.1186/1475-2891-4-18)

**AI recognition of South Asian dishes**
- IIIT Hyderabad's ICVGIP 2025 "Food Scanner" estimates per-dish calories and macros for Indian thalis from one image. It released a multi-view thali dataset (796 plates, 7,900 images, 50 dishes) and a gram-labelled weight dataset (267 plates, 41 dishes). The authors note that segmentation errors propagate downstream *(search summary; PDF not fetched)*. — [ICVGIP 2025 PDF](https://cdn.iiit.ac.in/cdn/cvit.iiit.ac.in/images/ConferencePapers/2025/ICVGIP_Food_Scanner.pdf)
- Khana (arXiv, Sept 2025): an Indian-cuisine benchmark of 80 classes and about 130K images, for recognition only, not nutrition. FoodBD (Dec 2025): a polygon-annotated Bangladeshi meal dataset with nutritional labels. — [Khana arXiv](https://arxiv.org/html/2509.06006v1); [FoodBD, PMC](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12801922/)

**Local apps: HealthifyMe**
- Trustpilot TrustScore is about 2.9 from about 526 reviews *(search snippet)*. — [Trustpilot](https://www.trustpilot.com/review/www.healthifyme.com?page=3)
- Verbatim from Trustpilot page 2:
  - "food snap for calories shows unrelated amounts." (US, 21 Oct 2025)
  - "The calibration for food amounts is not enough. Ex: 1.5 cups & 2 cups." (US, 21 Oct 2025)
  - "However, when I swiped my credit card, ₹40,000 was locked at once." (IN, 29 Dec 2025)
  - "They never refund too!" (US, 5 Mar 2026)
  - "Vague useless dietplans vere copied from ChatGPT and given even after multiple changes calls." (CA, 26 Jan 2026)
  — [Trustpilot p.2](https://www.trustpilot.com/review/www.healthifyme.com?page=2)
- Other recurring complaints in reviews *(search snippets)*:
  - Refunds were refused ("cannot refund since it is not their policy") or partial ("50% given + 750 cancellation charges").
  - Cancelling did not stop the EMI instalments, and users were told to "talk to the bank people to stop the emi".
  - Users were made to pay by card in a browser instead of Apple in-app purchase, which blocked an Apple refund.
  - The help-desk chat was disabled.
  — [Trustpilot p.3](https://www.trustpilot.com/review/www.healthifyme.com?page=3); [voxya](https://voxya.com/consumer-complaints/unable-to-stop-my-emi-inspite-of-unsubscribing-the-plan/209654); [consumercomplaints.in](https://www.consumercomplaints.in/healthifyme-request-for-refund-c3325460)

**Ramadan**
- A Gulf News guide ("Ramadan 2026: 10 best health apps… in the UAE") recommends HealthifyMe, MyFitnessPal and FatSecret. It says HealthifyMe's AI coach can plan suhoor and iftar meals, and that MyFitnessPal's database includes regional brands and dishes. It advises logging meals outside fasting hours *(search summary)*. — [Gulf News](https://gulfnews.com/lifestyle/ramadan-2026-10-best-health-apps-to-track-calories-sleep-and-workouts-in-the-uae-1.500442153)
- Malaysian DiabEase authors: "no existing mobile applications cater specifically to medication adjustments during Ramadan" (a planned pilot, not a result) *(search snippet)*. — [UiTM PDF](https://ir.uitm.edu.my/118144/1/118144.pdf)
- RCT of suhoor timing in T1D: 64.5% of the early-suhoor group and 58.1% of the late-suhoor group broke their fast because of hypoglycaemia (p = 0.18). A 2024 CGM study found Ramadan fasting could improve glucose in T2D patients not on intensive insulin *(search snippets)*. — [Thieme](https://www.thieme-connect.de/products/ejournals/html/10.1055/s-0045-1811513); [PMC11340621](https://pmc.ncbi.nlm.nih.gov/articles/PMC11340621/)

### Inferences
- The fact that several "desi" AI trackers launched in 2025–26 is itself evidence of a perceived gap. It also means the "local food" pitch is getting crowded, so "we know roti" is no longer a differentiator on its own.
- Portion units and home-cooking variance (ghee, oil, roti count, katori size) are probably a bigger error source than whether a dish name exists. An app that lets people correct portions quickly in local units likely addresses the real failure better than a larger database would.
- HealthifyMe's complaints are about money and trust (refunds, EMI, card-in-browser), not food data. In this market, transparent store billing and easy cancellation may be a competitive feature.
- Saudi and Bahraini national tables give an authoritative, citable basis for Gulf dish values.

### Gaps
- **Reddit:** no r/pakistan, r/india, r/loseit or r/IndianFood threads were returned. Verbatim community quotes need a direct Reddit search.
- **Language:** found no sourced complaint or study about missing Urdu, Hindi, Arabic or Roman Urdu support in calorie apps.
- **Portion units:** found no study on katori, plate, piece or handful units in apps, beyond vendor claims.
- **Pricing and payments:** found no data on local-currency pricing, affordability or payment-method availability (JazzCash, Easypaisa, UPI, carrier billing) for nutrition apps, beyond the HealthifyMe payment complaints. Fittr and Hosh reviews were not examined.
- **Benchmarks:** found no independent, lab-validated benchmark of calorie or carb accuracy for consumer apps or LLMs on South Asian or Gulf dishes. Specific dishes (nihari, karahi, halwa, mandi, kabsa, dates) were not audited in any source found.

## (2) What people with T1D / T2D / gestational diabetes / prediabetes complain about and need

### Takeaway
People with T1D are openly sceptical of photo carb estimates for insulin dosing, and published
evaluations back that up:
- ChatGPT-4o missed manual carb counts by more than 40 g on some adolescent T1D meals.
- Estimates vary with camera angle.
- An independent test of SNAQ found about −38.5% mean error on sandwiches.

What these users ask for instead:
- a fast starting estimate they can edit
- text lookup
- insight into fat and exercise effects
- Health Connect / Loop integration

Regulators treat anything that suggests an insulin dose as a Class II device.

### Cited Findings

**AI carb estimation accuracy**
- *J Diabetes Sci Technol* (2026), ChatGPT-4o versus manual counts on 240 meal images (Nordic cuisine), with and without a size reference. Findings: estimates sometimes differed by more than 40 g; low-carb meals were underestimated and 20–40 g meals often overestimated; the reference card gave "only modest improvements" and did not help composite meals. The authors conclude that "adolescents living with T1D should employ ChatGPT-4o for carbohydrate estimating with caution". A news write-up cites a 132.5 g manual count against a 52 g estimate, which may come from this study *(search snippets; full text not fetched)*. — [SAGE mirror, doi 10.1177/19322968261424270](https://https-sage-cnpereading-com-443.webvpn1.xju.edu.cn/doi/10.1177/19322968261424270); [Conexiant summary](https://conexiant.com/endocrinology/articles/ai-carb-estimates-from-chatgpt-a-glycemic-risk/)
- JMIR Diabetes 2026 research letter: GPT-4o and GPT-5.1 on 20 meal-image pairs photographed from different viewpoints or arrangements. Estimates for the same meal varied, and GPT-5.1 showed greater variability than GPT-4o *(search snippet; page would not render)*. — [JMIR Diabetes e102715](https://diabetes.jmir.org/2026/1/e102715)
- Diabetes Obes Metab 2026 compared ChatGPT, Gemini, Claude and DeepSeek on carb counting. "ChatGPT most accurately approximated clinicians' carbohydrate calculation", but whether the input was photos or text is unclear *(search snippet)*. — [PubMed 41969183](https://pubmed.ncbi.nlm.nih.gov/41969183/)
- ChatGPT-4 on meal photos (not diabetes-specific): poor agreement for most nutrients, but a good ability to rank meals *(search snippet)*. — [PMC11858203](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11858203/)
- Diabettech, an independent T1D blogger: SNAQ "struggles with food identification and portion sizes". On sandwiches its mean carb error was about −38.5%, worse than human performance in trials *(search snippet; site blocked fetch)*. — [Diabettech](https://www.diabettech.com/why-is-the-cheese-sandwich-the-downfall-of-ai-carb-counting/); [Diabettech on SNAQ](https://www.diabettech.com/snaq-a-diabetes-ai-to-help-you-carb-count-badly/)
- A secondhand claim says about 27,000 queries showed "deadly inconsistency" in AI carb counts. **No primary source was found, so treat it as unverified.** — [WebProNews](https://www.webpronews.com/ais-carb-counting-chaos-27000-queries-reveal-deadly-inconsistency-for-diabetics/)

**Community voices (verbatim, fetched)**
- Diabetes UK forum, "Would this kind of app be useful for T1Ds", May 2025: — [forum.diabetes.org.uk](https://forum.diabetes.org.uk/boards/goto/post?id=1442214)
  - Lucyr: "AI isn't going to be accurate enough at carb counting."
  - Standup: "I'm struggling to see how a photo would workout the weights of food."
  - Leadinglights: "Certainly I would think not reliable enough to be dictating insulin dose."
  - Proud to be erratic: AI is "often generating nonsense (looks plausible, but isn't true)". They would be "more comfortable" with an app "steering me towards reliable numbers".
  - Inka feared newly diagnosed users might follow an "incorrect or incomplete app insulin dosage suggestion", and said "I think education would benefit those people more."
  - martindt1606 wanted help with "the impact of other factors eg pre and post meal exercise or stress".
  - rebrascora doubted the app would "cope with a low carb way of eating".
  - Bruce Stephens: logging must not take more effort than doing it manually.
- Breakthrough T1D forum, "Has anyone used an app that calculates carbs using a photo?" (Sept 2025 – Aug 2026): — [forum.breakthrought1d.org](https://forum.breakthrought1d.org/t/has-anyone-used-an-app-that-calculates-carbs-using-a-photo/74964)
  - On the Dexcom G7 app's photo feature: "I had to enter the carbs manually." Another member reported that Dexcom says "carb estimating is in development".
  - On mixed dishes: "there's no way to estimate how much is in there from a picture." Even a vendor in the thread agreed: "no photo tool can see inside a burrito."
  - On timing: by the time the food is in front of you "it's too late to bolus". This argues for pre-meal text lookup: "Start the lookup with a text prompt for what the food is."
  - "what T1's could use is insight", including fat's effect on glucose.
  - "I'd like to integrate this information into the Health Connect ecosystem I use for fitness." Loop, Trio and AAPS integration were also requested.

**Existing diabetes apps**
- mySugr decommissioned its Beurer GL50 evo meter connection (the partnership ended by end of 2024). Its CGM "Glucose Insights" feature works only with Accu-Chek SmartGuide. I found no evidence that mySugr dropped a Dexcom integration. — [mySugr support](https://www.mysugr.com/support/en/why-beurer-gl50-evo-connection-being-decommissioned); [Glucose Insights](https://mysugr.com/support/en/about-mysugr-glucose-insights)
- Carb Manager: the only critiques found were from a competitor's blog (crowdsourced entries give inconsistent net carbs; the app is built around net carbs). **This is vendor bias, not independent evidence.** The app markets a "diabetic carb counter". — [Nutrola blog](https://nutrola.app/en/blog/best-carb-manager-alternatives-2026); [App Store](https://apps.apple.com/us/app/id410089731)

**Regulatory**
- FDA-cleared bolus calculators are Class II under 21 CFR 862.1358 (insulin therapy adjustment device), cleared through 510(k). Examples:
  - Insulet SmartBolus Calculator, K222239. The user "has the option of delivering the suggested dose of insulin, modifying the amount, or canceling".
  - Welldoc BlueStar CGM-informed dose calculator, K222888, prescription-only.
  — [Innolitics K222239](https://510k.innolitics.com/device/K222239); [Innolitics K222888](https://510k.innolitics.com/device/K222888); [FDA iLet press release](https://www.fda.gov/news-events/press-announcements/fda-clears-first-device-enable-automated-insulin-dosing-individuals-type-2-diabetes)
- A photo-carb app's App Store listing discloses that its "carb estimates and insulin suggestions are approximate and may be inaccurate" *(search snippet)*. — [App Store](https://apps.apple.com/app/id6758103133)

**Prevalence (IDF Diabetes Atlas, 11th ed., 2025; 2024 estimates)**
- Pakistan has the world's highest age-standardised adult (20–79) prevalence, 31.4% in 2024, projected to reach 34.2% by 2050. Adults with diabetes number 34.5M in 2024, projected to reach 70.2M by 2050. Pakistan is in IDF's MENA region. Some outlets give 26.5% or 30.8%; the 30.8% is the 2021 (10th edition) figure. — [IDF Pakistan member page](https://idf.org/fr/our-network/regions-and-members/middle-east-and-north-africa/members/pakistan/); [ProPakistani](https://propakistani.pk/2025/04/09/pakistan-tops-global-diabetes-rankings/); [NCBI 10th ed.](https://www.ncbi.nlm.nih.gov/books/NBK581940/)
- India: age-standardised prevalence of 10.5% (2024), projected to reach 12.8% by 2050. About 43% (about 38.6M) of adults with diabetes are undiagnosed. Gulf News lists about 101M cases. — [Medical Dialogues](https://medicaldialogues.in/amp/diabetes-endocrinology/news/international-diabetes-federation-releases-diabetes-atlas-11th-edition-2025-top-10-key-takeaways-from-india-146394); [Gulf News](https://gulfnews.com/world/china-india-pakistan-us-bangladesh-egypt-iran-philippines-saudi-arabia-top-20-diabetes-hotspots-1.500365153)
- Saudi Arabia has about 5M cases, 17th globally. The Kuwait figure of 24.9% in Gulf News matches the 2021 value and may be stale. Globally there are more than 500M adults with diabetes in 2024, projected to approach 900M by 2050. — [Gulf News](https://gulfnews.com/world/china-india-pakistan-us-bangladesh-egypt-iran-philippines-saudi-arabia-top-20-diabetes-hotspots-1.500365153); [IDF 11th ed.](https://idf.org/news-and-resources/resources/idf-diabetes-atlas-11th-edition-2025/)

### Inferences
- For insulin users, an AI estimate is acceptable only as an editable starting point. The communities above reject anything that reads as a dosing instruction, and a dose suggestion moves an app into FDA Class II territory. Positioning carb figures as estimates for logging, with fast correction, matches both what users ask for and the regulatory line.
- Text or "describe it" lookup before the meal fits T1D bolus timing better than photo-after-plating.
- Health Connect / Apple Health integration is an explicit ask. Reading CGM glucose would be a new feature with its own disclosures.
- Pakistan has the highest diabetes prevalence in the world and a crowded desi-tracker market. The overlap of diabetes and desi food appears underserved: no source found addressed carb counting for roti, rice and dates specifically.

### Gaps
- **Reddit:** no r/diabetes, r/diabetes_t1, r/diabetes_t2 or r/type1diabetes quotes were retrieved.
- **Gestational diabetes and prediabetes:** no sourced app complaints found.
- **Carbs, fibre and glycaemic index:** no sourced user discussion of net versus total carbs, fibre or GI/GL needs.
- **Other apps:** no direct complaint data for Glucose Buddy, One Drop, Undermyfork, Levels or Nutrisense.
- **CGM integration:** Dexcom and Libre integration status in nutrition apps was not established, beyond Dexcom G7's photo feature (carb estimate "in development").
- **Regulation:** FDA general-wellness treatment of a carb-only app (no dose output) was not confirmed. EU MDR and Gulf/Pakistan regulators were not researched.
- **Exact figures:** the 2026 JDST and JMIR papers' exact error statistics were not obtained, so see the full texts. The IDF Atlas country page itself could not be fetched; the Pakistan figures come from IDF's member page and press coverage.
