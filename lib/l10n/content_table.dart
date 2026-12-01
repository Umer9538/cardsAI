// Urdu and Arabic for the app's own content: the diet catalogue, the taste
// quiz's dishes, the activities, the home measures, the demonstration and every
// message a repository or the Worker can show. Keyed by the English, which is
// what the data and the server carry; `content_table_test` checks that every
// catalogue string, dish, activity and error has a row.
//
// `[urdu, arabic]`. Edit here, never at a use site.
const Map<String, List<String>> contentTable = {
  // ── Diet plans ───────────────────────────────────────────────────────────
  "Mediterranean Lifestyle": ["بحیرہ روم طرزِ زندگی", "نمط حياة البحر المتوسط"],
  "Keto Kickstart": ["کیٹو آغاز", "انطلاقة الكيتو"],
  "Low-Carb Fat Burner": [
    "کم کاربز، چربی گھٹائیں",
    "منخفض الكربوهيدرات لحرق الدهون",
  ],
  "Vegan Vitality": ["ویگن توانائی", "حيوية نباتية"],
  "Detox Cleanse Plan": ["ہلکا ری سیٹ پلان", "خطة التنقية الخفيفة"],
  "Paleo Power Plan": ["پیلیو پاور پلان", "خطة باليو"],
  "Indian Vegetarian Weight Loss": [
    "دیسی سبزی خور وزن میں کمی",
    "إنقاص الوزن النباتي الهندي",
  ],
  "Olive oil, fish, vegetables and whole grains — the pattern with the deepest evidence base behind it.": [
    "زیتون کا تیل، مچھلی، سبزیاں اور ثابت اناج — وہ طریقہ جس کے پیچھے سب سے مضبوط تحقیق ہے۔",
    "زيت الزيتون والسمك والخضار والحبوب الكاملة — النمط الذي تقف خلفه أقوى الأدلة.",
  ],
  "Olive oil, fish, vegetables and whole grains.": [
    "زیتون کا تیل، مچھلی، سبزیاں اور ثابت اناج۔",
    "زيت الزيتون والسمك والخضار والحبوب الكاملة.",
  ],
  "Very low carb, high fat. Built to get you into ketosis and keep you there.": [
    "بہت کم کاربز، زیادہ چکنائی۔ آپ کو کیٹوسس میں لانے اور وہیں رکھنے کے لیے بنایا گیا۔",
    "كربوهيدرات قليلة جدًا ودهون عالية. مصممة لتدخلك في الكيتوزية وتبقيك فيها.",
  ],
  "Moderate protein, low carb, calorie-controlled.": [
    "معتدل پروٹین، کم کاربز، محدود کیلوریز۔",
    "بروتين معتدل، كربوهيدرات قليلة، سعرات محسوبة.",
  ],
  "Entirely plant-based, with the protein actually accounted for.": [
    "مکمل طور پر پودوں پر مبنی، اور پروٹین کا پورا حساب رکھا گیا ہے۔",
    "نباتي بالكامل، مع حساب البروتين فعلًا.",
  ],
  "A short, light reset built around whole foods.": [
    "قدرتی غذاؤں پر مبنی ایک مختصر، ہلکا ری سیٹ۔",
    "إعادة ضبط قصيرة وخفيفة مبنية على الأطعمة الكاملة.",
  ],
  "Meat, fish, eggs, vegetables, nuts. No grains, no dairy, no refined sugar.": [
    "گوشت، مچھلی، انڈے، سبزیاں، میوے۔ نہ اناج، نہ دودھ کی چیزیں، نہ صاف شدہ چینی۔",
    "لحم، سمك، بيض، خضار، مكسرات. بلا حبوب ولا ألبان ولا سكر مكرر.",
  ],
  "Dal, paneer and vegetables, portioned for a deficit.": [
    "دال، پنیر اور سبزیاں، کمی کے حساب سے مقدار میں۔",
    "عدس وجبن بانير وخضار، بكميات تناسب العجز.",
  ],
  "Heart health, long-term maintenance": [
    "دل کی صحت، طویل مدتی برقرار",
    "صحة القلب، الحفاظ طويل الأمد",
  ],
  "Fat loss, appetite control": [
    "چربی میں کمی، بھوک پر قابو",
    "خسارة الدهون، التحكم بالشهية",
  ],
  "Fat loss, steadier energy": [
    "چربی میں کمی، مستحکم توانائی",
    "خسارة الدهون، طاقة أثبت",
  ],
  "Plant-based eating, cholesterol": [
    "پودوں پر مبنی کھانا، کولیسٹرول",
    "أكل نباتي، الكوليسترول",
  ],
  "A reset week, more vegetables": [
    "ری سیٹ کا ہفتہ، زیادہ سبزیاں",
    "أسبوع إعادة ضبط، خضار أكثر",
  ],
  "Whole foods, fewer processed carbs": [
    "قدرتی غذا، کم پراسیسڈ کاربز",
    "أطعمة كاملة، كربوهيدرات مصنعة أقل",
  ],
  "Weight loss on a desi diet": [
    "دیسی کھانے پر وزن میں کمی",
    "إنقاص الوزن على الطعام الهندي",
  ],
  // Eat / keep low
  "Olive oil": ["زیتون کا تیل", "زيت الزيتون"],
  "Oily fish": ["چکنی مچھلی", "سمك دهني"],
  "Vegetables": ["سبزیاں", "خضار"],
  "Whole grains": ["ثابت اناج", "حبوب كاملة"],
  "Legumes": ["دالیں اور لوبیا", "بقوليات"],
  "Nuts": ["میوے", "مكسرات"],
  "Red meat": ["سرخ گوشت", "لحم أحمر"],
  "Butter": ["مکھن", "زبدة"],
  "Refined sugar": ["صاف شدہ چینی", "سكر مكرر"],
  "Eggs": ["انڈے", "بيض"],
  "Avocado": ["ایووکاڈو", "أفوكادو"],
  "Cheese": ["پنیر", "جبن"],
  "Leafy greens": ["سبز پتوں والی سبزیاں", "خضار ورقية"],
  "Bread and rice": ["روٹی اور چاول", "خبز وأرز"],
  "Fruit": ["پھل", "فواكه"],
  "Sugar": ["چینی", "سكر"],
  "Starchy vegetables": ["نشاستہ دار سبزیاں", "خضار نشوية"],
  "Lean meat": ["کم چکنائی والا گوشت", "لحم قليل الدهن"],
  "Fish": ["مچھلی", "سمك"],
  "Non-starchy vegetables": ["غیر نشاستہ دار سبزیاں", "خضار غير نشوية"],
  "Greek yoghurt": ["یونانی دہی", "زبادي يوناني"],
  "Bread": ["روٹی", "خبز"],
  "Pasta": ["پاستا", "معكرونة"],
  "Sugary drinks": ["میٹھے مشروبات", "مشروبات سكرية"],
  "Potatoes": ["آلو", "بطاطس"],
  "Tofu and tempeh": ["ٹوفو اور ٹیمپے", "توفو وتمبيه"],
  "Nuts and seeds": ["میوے اور بیج", "مكسرات وبذور"],
  "All animal products": ["جانوروں سے بنی ہر چیز", "كل المنتجات الحيوانية"],
  "Water": ["پانی", "ماء"],
  "Herbal tea": ["ہربل چائے", "شاي أعشاب"],
  "Alcohol": ["شراب", "كحول"],
  "Fried food": ["تلی ہوئی چیزیں", "أطعمة مقلية"],
  "Added sugar": ["اضافی چینی", "سكر مضاف"],
  "Processed meat": ["پراسیسڈ گوشت", "لحوم مصنعة"],
  "Meat and fish": ["گوشت اور مچھلی", "لحم وسمك"],
  "Grains": ["اناج", "حبوب"],
  "Dairy": ["دودھ کی چیزیں", "ألبان"],
  "Processed food": ["پراسیسڈ غذا", "أطعمة مصنعة"],
  "Daal": ["دال", "عدس"],
  "Paneer": ["پنیر", "جبن بانير"],
  "Roti": ["روٹی", "روتي"],
  "Curd": ["دہی", "لبن زبادي"],
  "Fried snacks": ["تلے ہوئے اسنیکس", "وجبات خفيفة مقلية"],
  "Sweets": ["مٹھائیاں", "حلويات"],
  "Extra ghee": ["اضافی گھی", "سمن زائد"],
  "White rice at every meal": ["ہر کھانے میں سفید چاول", "أرز أبيض في كل وجبة"],
  // A day on the plan
  "Greek yoghurt, walnuts and honey": [
    "یونانی دہی، اخروٹ اور شہد",
    "زبادي يوناني وجوز وعسل",
  ],
  "Chickpea and tomato salad with olive oil": [
    "چنے اور ٹماٹر کا سلاد، زیتون کے تیل کے ساتھ",
    "سلطة حمص وطماطم بزيت الزيتون",
  ],
  "Grilled sardines, bulgur and greens": [
    "گرل سارڈین، دلیہ اور سبزیاں",
    "سردين مشوي وبرغل وخضار",
  ],
  "Orange and almonds": ["مالٹا اور بادام", "برتقال ولوز"],
  "Eggs fried in butter with avocado": [
    "مکھن میں تلے انڈے اور ایووکاڈو",
    "بيض مقلي بالزبدة مع أفوكادو",
  ],
  "Salmon with buttered broccoli": [
    "سالمن اور مکھن والی بروکلی",
    "سلمون مع بروكلي بالزبدة",
  ],
  "Ribeye and salad with olive oil": [
    "رِب آئی اسٹیک اور سلاد، زیتون کے تیل کے ساتھ",
    "ريب آي وسلطة بزيت الزيتون",
  ],
  "Cheddar and olives": ["چیڈر اور زیتون", "شيدر وزيتون"],
  "Omelette with spinach and feta": [
    "پالک اور فیٹا کا آملیٹ",
    "أومليت بالسبانخ والفيتا",
  ],
  "Chicken breast with roasted vegetables": [
    "چکن بریسٹ اور بھنی سبزیاں",
    "صدر دجاج مع خضار مشوية",
  ],
  "Beef mince with cauliflower rice": [
    "بیف قیمہ اور گوبھی کے چاول",
    "لحم بقري مفروم مع أرز القرنبيط",
  ],
  "Oats with soy milk and peanut butter": [
    "سویا دودھ اور پینٹ بٹر کے ساتھ جئی",
    "شوفان بحليب الصويا وزبدة الفول السوداني",
  ],
  "Lentil daal with brown rice": [
    "مسور کی دال اور براؤن چاول",
    "عدس مع أرز بني",
  ],
  "Tofu stir-fry with vegetables": [
    "سبزیوں کے ساتھ ٹوفو اسٹر فرائی",
    "توفو مقلي سريعًا مع خضار",
  ],
  "Hummus with carrot sticks": ["حمص اور گاجر کے ٹکڑے", "حمص مع أصابع الجزر"],
  "Fruit and yoghurt bowl": ["پھل اور دہی کا پیالہ", "وعاء فواكه وزبادي"],
  "Vegetable soup with wholemeal bread": [
    "سبزیوں کا سوپ اور آٹے کی ڈبل روٹی",
    "شوربة خضار مع خبز أسمر",
  ],
  "Baked white fish with vegetables": [
    "بیک کی ہوئی سفید مچھلی اور سبزیاں",
    "سمك أبيض مخبوز مع خضار",
  ],
  "Apple and green tea": ["سیب اور سبز چائے", "تفاح وشاي أخضر"],
  "Eggs with mushrooms and tomato": [
    "کھمبیوں اور ٹماٹر کے ساتھ انڈے",
    "بيض مع فطر وطماطم",
  ],
  "Chicken salad with avocado": [
    "ایووکاڈو کے ساتھ چکن سلاد",
    "سلطة دجاج مع أفوكادو",
  ],
  "Steak with sweet potato": ["اسٹیک اور شکرقندی", "ستيك مع بطاطا حلوة"],
  "Banana and cashews": ["کیلا اور کاجو", "موز وكاجو"],
  "Vegetable poha with curd": [
    "سبزی والا پوہا اور دہی",
    "بوها بالخضار مع لبن زبادي",
  ],
  "Daal, two roti and salad": [
    "دال، دو روٹی اور سلاد",
    "عدس ورغيفا روتي وسلطة",
  ],
  "Palak paneer with one roti": [
    "پالک پنیر اور ایک روٹی",
    "سبانخ بالجبن مع رغيف روتي",
  ],
  "Roasted chana": ["بھنے چنے", "حمص محمص"],
  "Greek yoghurt, plain, 200 g": [
    "یونانی دہی، سادہ، 200 گرام",
    "زبادي يوناني سادة، 200 غ",
  ],
  "Greek yoghurt, plain, 170 g": [
    "یونانی دہی، سادہ، 170 گرام",
    "زبادي يوناني سادة، 170 غ",
  ],
  "Greek yoghurt, plain, 150 g": [
    "یونانی دہی، سادہ، 150 گرام",
    "زبادي يوناني سادة، 150 غ",
  ],
  "Walnuts, 20 g": ["اخروٹ، 20 گرام", "جوز، 20 غ"],
  "Chickpeas, cooked, 150 g": ["پکے چنے، 150 گرام", "حمص مطبوخ، 150 غ"],
  "Olive oil, 1 tbsp": [
    "زیتون کا تیل، 1 کھانے کا چمچ",
    "زيت زيتون، ملعقة كبيرة",
  ],
  "Olive oil, 1 tsp": ["زیتون کا تیل، 1 چائے کا چمچ", "زيت زيتون، ملعقة صغيرة"],
  "Tomato and cucumber, 150 g": [
    "ٹماٹر اور کھیرا، 150 گرام",
    "طماطم وخيار، 150 غ",
  ],
  "Sardines, grilled, 120 g": ["گرل سارڈین، 120 گرام", "سردين مشوي، 120 غ"],
  "Bulgur, cooked, 180 g": ["پکا دلیہ (بلغر)، 180 گرام", "برغل مطبوخ، 180 غ"],
  "Spinach, sautéed, 100 g": ["بھنی پالک، 100 گرام", "سبانخ مقلي، 100 غ"],
  "Orange, 1 medium": ["مالٹا، 1 درمیانہ", "برتقالة متوسطة"],
  "Almonds, 15 g": ["بادام، 15 گرام", "لوز، 15 غ"],
  "Eggs, 3 large": ["انڈے، 3 بڑے", "بيض، 3 كبيرة"],
  "Butter, 10 g": ["مکھن، 10 گرام", "زبدة، 10 غ"],
  "Avocado, half": ["ایووکاڈو، آدھا", "نصف أفوكادو"],
  "Salmon, baked, 150 g": ["بیک سالمن، 150 گرام", "سلمون مخبوز، 150 غ"],
  "Broccoli, 150 g": ["بروکلی، 150 گرام", "بروكلي، 150 غ"],
  "Ribeye steak, 180 g": ["رِب آئی اسٹیک، 180 گرام", "ستيك ريب آي، 180 غ"],
  "Mixed leaves, 80 g": ["ملے جلے پتے، 80 گرام", "أوراق خضراء مشكلة، 80 غ"],
  "Mixed leaves, 100 g": ["ملے جلے پتے، 100 گرام", "أوراق خضراء مشكلة، 100 غ"],
  "Cheddar, 40 g": ["چیڈر، 40 گرام", "شيدر، 40 غ"],
  "Olives, 30 g": ["زیتون، 30 گرام", "زيتون، 30 غ"],
  "Spinach, 60 g": ["پالک، 60 گرام", "سبانخ، 60 غ"],
  "Feta, 30 g": ["فیٹا، 30 گرام", "فيتا، 30 غ"],
  "Chicken breast, grilled, 180 g": [
    "گرل چکن بریسٹ، 180 گرام",
    "صدر دجاج مشوي، 180 غ",
  ],
  "Chicken breast, grilled, 150 g": [
    "گرل چکن بریسٹ، 150 گرام",
    "صدر دجاج مشوي، 150 غ",
  ],
  "Courgette and pepper, roasted, 200 g": [
    "بھنی توری اور شملہ مرچ، 200 گرام",
    "كوسا وفلفل مشوي، 200 غ",
  ],
  "Beef mince, 5% fat, 150 g": [
    "بیف قیمہ، 5% چکنائی، 150 گرام",
    "لحم بقري مفروم، 5% دهون، 150 غ",
  ],
  "Cauliflower rice, 200 g": ["گوبھی کے چاول، 200 گرام", "أرز القرنبيط، 200 غ"],
  "Oats, 80 g dry": ["جئی، 80 گرام خشک", "شوفان، 80 غ جاف"],
  "Soy milk, 200 ml": ["سویا دودھ، 200 ملی لیٹر", "حليب الصويا، 200 مل"],
  "Peanut butter, 20 g": ["پینٹ بٹر، 20 گرام", "زبدة الفول السوداني، 20 غ"],
  "Red lentil daal, 250 g": ["مسور کی دال، 250 گرام", "عدس أحمر، 250 غ"],
  "Brown rice, cooked, 180 g": [
    "پکے براؤن چاول، 180 گرام",
    "أرز بني مطبوخ، 180 غ",
  ],
  "Firm tofu, 200 g": ["سخت ٹوفو، 200 گرام", "توفو صلب، 200 غ"],
  "Mixed stir-fry vegetables, 250 g": [
    "ملی جلی اسٹر فرائی سبزیاں، 250 گرام",
    "خضار مشكلة مقلية، 250 غ",
  ],
  "Sesame oil, 1 tsp": ["تل کا تیل، 1 چائے کا چمچ", "زيت سمسم، ملعقة صغيرة"],
  "Hummus, 60 g": ["حمص، 60 گرام", "حمص، 60 غ"],
  "Carrot, 100 g": ["گاجر، 100 گرام", "جزر، 100 غ"],
  "Berries, 150 g": ["بیریز، 150 گرام", "توت، 150 غ"],
  "Chia seeds, 15 g": ["چیا کے بیج، 15 گرام", "بذور الشيا، 15 غ"],
  "Vegetable soup, 350 g": ["سبزیوں کا سوپ، 350 گرام", "شوربة خضار، 350 غ"],
  "Wholemeal bread, 2 slices": [
    "آٹے کی ڈبل روٹی، 2 سلائس",
    "خبز أسمر، شريحتان",
  ],
  "Cod, baked, 180 g": ["بیک کوڈ مچھلی، 180 گرام", "سمك القد مخبوز، 180 غ"],
  "Roasted root vegetables, 250 g": [
    "بھنی جڑ والی سبزیاں، 250 گرام",
    "خضار جذرية مشوية، 250 غ",
  ],
  "Apple, 1 medium": ["سیب، 1 درمیانہ", "تفاحة متوسطة"],
  "Mushrooms and tomato, 150 g": [
    "کھمبیاں اور ٹماٹر، 150 گرام",
    "فطر وطماطم، 150 غ",
  ],
  "Sirloin steak, 180 g": ["سرلوئن اسٹیک، 180 گرام", "ستيك سيرلوين، 180 غ"],
  "Sweet potato, baked, 200 g": [
    "بیک شکرقندی، 200 گرام",
    "بطاطا حلوة مخبوزة، 200 غ",
  ],
  "Banana, 1 medium": ["کیلا، 1 درمیانہ", "موزة متوسطة"],
  "Cashews, 25 g": ["کاجو، 25 گرام", "كاجو، 25 غ"],
  "Poha, 150 g": ["پوہا، 150 گرام", "بوها، 150 غ"],
  "Curd, 100 g": ["دہی، 100 گرام", "لبن زبادي، 100 غ"],
  "Toor daal, 200 g": ["ارہر کی دال، 200 گرام", "عدس التور، 200 غ"],
  "Roti, 2 medium": ["روٹی، 2 درمیانی", "روتي، رغيفان متوسطان"],
  "Roti, 1 medium": ["روٹی، 1 درمیانی", "روتي، رغيف متوسط"],
  "Kachumber salad, 100 g": ["کچومر سلاد، 100 گرام", "سلطة كاتشومبر، 100 غ"],
  "Palak paneer, 200 g": ["پالک پنیر، 200 گرام", "سبانخ بالجبن، 200 غ"],
  "Roasted chana, 40 g": ["بھنے چنے، 40 گرام", "حمص محمص، 40 غ"],

  // The cooking fat the result screen's "+ Oil or ghee" adds (CookingFat).
  "Oil or ghee, 1 tbsp": [
    "تیل یا گھی، 1 کھانے کا چمچ",
    "زيت أو سمن، 1 ملعقة كبيرة",
  ],
  "Oil or ghee, 2 tbsp": [
    "تیل یا گھی، 2 کھانے کا چمچ",
    "زيت أو سمن، 2 ملاعق كبيرة",
  ],
  "Oil or ghee, 3 tbsp": [
    "تیل یا گھی، 3 کھانے کا چمچ",
    "زيت أو سمن، 3 ملاعق كبيرة",
  ],
  "Oil or ghee, 4 tbsp": [
    "تیل یا گھی، 4 کھانے کا چمچ",
    "زيت أو سمن، 4 ملاعق كبيرة",
  ],
  "Oil or ghee, 5 tbsp": [
    "تیل یا گھی، 5 کھانے کا چمچ",
    "زيت أو سمن، 5 ملاعق كبيرة",
  ],
  "Oil or ghee, 6 tbsp": [
    "تیل یا گھی، 6 کھانے کا چمچ",
    "زيت أو سمن، 6 ملاعق كبيرة",
  ],

  // The sample diary and scan the local backend shows.
  "Grilled Chicken Strips": ["گرل چکن کے ٹکڑے", "شرائح دجاج مشوية"],
  "Naan Bread": ["نان", "خبز نان"],
  "Sautéed Bell Peppers (Red & Yellow)": [
    "بھنی شملہ مرچ (لال اور پیلی)",
    "فلفل رومي مقلي (أحمر وأصفر)",
  ],
  "Baked Salmon & Greens": ["بیک سالمن اور سبزیاں", "سلمون مخبوز مع خضار"],
  "Porridge with Berries": ["بیریز کے ساتھ دلیہ", "عصيدة بالتوت"],

  // ── Taste quiz dishes ────────────────────────────────────────────────────
  "Chicken karahi": ["چکن کڑاہی", "دجاج كراهي"],
  "Dal tadka": ["دال تڑکا", "عدس بالتدكة"],
  "Chicken biryani": ["چکن بریانی", "برياني دجاج"],
  "Aloo paratha": ["آلو پراٹھا", "براتا بالبطاطس"],
  "Greek salad": ["یونانی سلاد", "سلطة يونانية"],
  "Grilled salmon": ["گرل سالمن", "سلمون مشوي"],
  "Hummus & pita": ["حمص اور پیٹا", "حمص وخبز"],
  "Shakshuka": ["شکشوکہ", "شكشوكة"],
  "Chicken stir-fry": ["چکن اسٹر فرائی", "دجاج مقلي سريعًا"],
  "Salmon sushi": ["سالمن سوشی", "سوشي سلمون"],
  "Ramen": ["رامن", "رامن"],
  "Tofu rice bowl": ["ٹوفو چاول کا پیالہ", "وعاء أرز بالتوفو"],
  "Grilled chicken & veg": ["گرل چکن اور سبزیاں", "دجاج مشوي وخضار"],
  "Avocado toast": ["ایووکاڈو ٹوسٹ", "توست بالأفوكادو"],
  "Oats & berries": ["جئی اور بیریز", "شوفان وتوت"],
  "Burger & fries": ["برگر اور فرائز", "برغر وبطاطس مقلية"],
  "Chicken burrito": ["چکن بریٹو", "بوريتو دجاج"],
  "Chicken taco bowl": ["چکن ٹاکو باؤل", "وعاء تاكو بالدجاج"],
  "Chicken shawarma": ["چکن شوارما", "شاورما دجاج"],
  "Falafel wrap": ["فلافل رول", "لفافة فلافل"],
  // What a built plan's chips say about the taste it was built for.
  "Loves heat": ["تیز مرچ پسند", "يحب الحار"],
  "Keeps it mild": ["ہلکا مصالحہ", "يفضّل الخفيف"],
  "Rice over bread": ["روٹی سے زیادہ چاول", "الأرز قبل الخبز"],
  "Bread over rice": ["چاول سے زیادہ روٹی", "الخبز قبل الأرز"],
  "Meat-forward": ["گوشت زیادہ", "اللحم أولًا"],
  "Plant-forward": ["سبزیاں زیادہ", "النبات أولًا"],
  "Big breakfasts": ["بھرپور ناشتہ", "فطور كبير"],
  "Light breakfasts": ["ہلکا ناشتہ", "فطور خفيف"],
  "Skips breakfast": ["ناشتہ نہیں کرتے", "يتخطى الفطور"],
  "Cooked meals": ["پکا ہوا کھانا", "وجبات مطبوخة"],
  "Assembled, not cooked": ["جوڑ کر، پکائے بغیر", "تُجمَّع بلا طبخ"],
  "Weight loss": ["وزن میں کمی", "إنقاص الوزن"],
  "Building muscle": ["پٹھے بنانا", "بناء العضلات"],
  "Weight gain": ["وزن بڑھانا", "زيادة الوزن"],
  "Eating better": ["بہتر کھانا", "أكل أفضل"],
  "Maintenance": ["برقرار رکھنا", "الحفاظ"],
  "South Asian": ["جنوبی ایشیائی", "جنوب آسيوي"],
  "Mediterranean": ["بحیرہ روم", "متوسطي"],
  "East Asian": ["مشرقی ایشیائی", "شرق آسيوي"],
  "Western": ["مغربی", "غربي"],
  "Mexican & Latin": ["میکسیکن اور لاطینی", "مكسيكي ولاتيني"],
  "Middle Eastern": ["مشرقِ وسطیٰ", "شرق أوسطي"],
  "Under 15 min": ["15 منٹ سے کم", "أقل من 15 دقيقة"],
  "15–30 min": ["15–30 منٹ", "15–30 دقيقة"],
  "Mostly eating out": ["زیادہ تر باہر کھانا", "الأكل خارجًا غالبًا"],
  "beef": ["بیف", "لحم البقر"],
  "pork": ["سور کا گوشت", "لحم الخنزير"],
  "dairy": ["دودھ کی چیزیں", "الألبان"],
  "gluten": ["گلوٹن", "الغلوتين"],
  "nuts": ["میوے", "المكسرات"],
  "eggs": ["انڈے", "البيض"],
  "seafood": ["سمندری غذا", "المأكولات البحرية"],
  "Balanced day": ["متوازن دن", "يوم متوازن"],

  // ── The demonstration before sign-up ─────────────────────────────────────
  "Grilled beef": ["گرل بیف", "لحم بقري مشوي"],
  "Roast potatoes": ["بھنے آلو", "بطاطس محمرة"],
  "Peppers and herbs": ["شملہ مرچ اور جڑی بوٹیاں", "فلفل وأعشاب"],

  // ── Activities ───────────────────────────────────────────────────────────
  "Walking": ["چہل قدمی", "مشي"],
  "Running": ["دوڑ", "جري"],
  "Cycling": ["سائیکلنگ", "ركوب الدراجة"],
  "Gym / weights": ["جم / وزن", "نادي / أثقال"],
  "Swimming": ["تیراکی", "سباحة"],
  "Football": ["فٹ بال", "كرة القدم"],
  "Cricket": ["کرکٹ", "كريكيت"],
  "Yoga": ["یوگا", "يوغا"],
  "Housework": ["گھر کا کام", "أعمال منزلية"],
  "Other": ["دیگر", "أخرى"],

  // ── Home measures: the unit after the count ──────────────────────────────
  "roti": ["روٹی", "رغيف روتي"],
  "rotis": ["روٹیاں", "أرغفة روتي"],
  "paratha": ["پراٹھا", "براتا"],
  "parathas": ["پراٹھے", "براتا"],
  "naan": ["نان", "نان"],
  "naans": ["نان", "نان"],
  "puri": ["پوری", "بوري"],
  "puris": ["پوریاں", "بوري"],
  "khubz": ["خبز", "رغيف خبز"],
  "khubz loaves": ["خبز", "أرغفة خبز"],
  "cup": ["کپ", "كوب"],
  "cups": ["کپ", "أكواب"],
  "date": ["کھجور", "تمرة"],
  "dates": ["کھجوریں", "تمرات"],
  "glass": ["گلاس", "كأس"],
  "glasses": ["گلاس", "كؤوس"],
  "katori": ["کٹوری", "وعاء صغير"],
  "katoris": ["کٹوریاں", "أوعية صغيرة"],
  "bowl": ["پیالہ", "وعاء"],
  "bowls": ["پیالے", "أوعية"],
  "piece": ["ٹکڑا", "قطعة"],
  "pieces": ["ٹکڑے", "قطع"],

  "serving": ["سرونگ", "حصة"],
  "servings": ["سرونگز", "حصص"],
  "plate": ["پلیٹ", "طبق"],
  "plates": ["پلیٹیں", "أطباق"],
  "slice": ["سلائس", "شريحة"],
  "slices": ["سلائس", "شرائح"],
  "tbsp": ["کھانے کا چمچ", "ملعقة كبيرة"],
  "tsp": ["چائے کا چمچ", "ملعقة صغيرة"],

  // ── Where a suggested reminder time comes from (MealClock) ───────────────
  "most places": ["زیادہ تر جگہوں", "معظم الأماكن"],
  "Northern Europe": ["شمالی یورپ", "شمال أوروبا"],
  "North America": ["شمالی امریکہ", "أمريكا الشمالية"],
  "the UK, Ireland and Australasia": [
    "برطانیہ، آئرلینڈ اور آسٹریلیشیا",
    "بريطانيا وأيرلندا وأستراليا",
  ],
  "German-speaking Europe": [
    "جرمن بولنے والے یورپ",
    "أوروبا الناطقة بالألمانية",
  ],
  "Central and Eastern Europe": ["وسطی اور مشرقی یورپ", "وسط وشرق أوروبا"],
  "the Mediterranean": ["بحیرہ روم کے علاقے", "منطقة البحر المتوسط"],
  "Spain": ["اسپین", "إسبانيا"],
  "Latin America": ["لاطینی امریکہ", "أمريكا اللاتينية"],
  "Brazil": ["برازیل", "البرازيل"],
  "South Asia": ["جنوبی ایشیا", "جنوب آسيا"],
  "the Middle East and North Africa": [
    "مشرقِ وسطیٰ اور شمالی افریقہ",
    "الشرق الأوسط وشمال أفريقيا",
  ],
  "Iran and Central Asia": ["ایران اور وسطی ایشیا", "إيران وآسيا الوسطى"],
  "East Asia": ["مشرقی ایشیا", "شرق آسيا"],
  "Southeast Asia": ["جنوب مشرقی ایشیا", "جنوب شرق آسيا"],
  "Sub-Saharan Africa": ["صحارا کے جنوب کا افریقہ", "أفريقيا جنوب الصحراء"],

  // ── Messages from the app and the server ─────────────────────────────────
  "That photo could not be read. Try taking it again.": [
    "یہ تصویر پڑھی نہیں جا سکی۔ دوبارہ لے کر دیکھیں۔",
    "تعذّرت قراءة هذه الصورة. حاول التقاطها مجددًا.",
  ],
  "That product is not in the food database yet. Try a photo or describe it instead.": [
    "یہ پروڈکٹ ابھی فوڈ ڈیٹا بیس میں نہیں ہے۔ اس کی تصویر لیں یا لکھ کر بتائیں۔",
    "هذا المنتج غير موجود في قاعدة بيانات الأطعمة بعد. التقط صورة أو صِفه بدلًا من ذلك.",
  ],
  "There is nothing to log yet.": [
    "ابھی درج کرنے کو کچھ نہیں ہے۔",
    "لا يوجد ما يُسجَّل بعد.",
  ],
  "There is no food to log from that one.": [
    "اس میں درج کرنے کو کوئی کھانا نہیں ملا۔",
    "لا يوجد طعام لتسجيله من هذه.",
  ],
  "No camera available on this device.": [
    "اس ڈیوائس پر کوئی کیمرا نہیں ہے۔",
    "لا توجد كاميرا على هذا الجهاز.",
  ],
  "Camera access is restricted on this device.": [
    "اس ڈیوائس پر کیمرے تک رسائی محدود ہے۔",
    "الوصول إلى الكاميرا مقيّد على هذا الجهاز.",
  ],
  "The camera could not be started.": [
    "کیمرا شروع نہیں ہو سکا۔",
    "تعذّر تشغيل الكاميرا.",
  ],
  "The camera is not ready yet.": [
    "کیمرا ابھی تیار نہیں۔",
    "الكاميرا ليست جاهزة بعد.",
  ],
  "Choose a plan first.": ["پہلے ایک پلان چنیں۔", "اختر خطة أولًا."],
  "Enter your name.": ["اپنا نام درج کریں۔", "أدخل اسمك."],
  "Enter the 6-digit code.": [
    "6 ہندسوں والا کوڈ درج کریں۔",
    "أدخل الرمز المكوّن من 6 أرقام.",
  ],
  "Use at least 6 characters.": [
    "کم از کم 6 حروف استعمال کریں۔",
    "استخدم 6 أحرف على الأقل.",
  ],
  "Choose a password you have not used here before.": [
    "ایسا پاس ورڈ چنیں جو یہاں پہلے استعمال نہ کیا ہو۔",
    "اختر كلمة مرور لم تستخدمها هنا من قبل.",
  ],
  "Enter a valid email address.": [
    "درست ای میل پتہ درج کریں۔",
    "أدخل بريدًا إلكترونيًا صحيحًا.",
  ],
  "Password must be at least 6 characters.": [
    "پاس ورڈ کم از کم 6 حروف کا ہو۔",
    "يجب أن تتكون كلمة المرور من 6 أحرف على الأقل.",
  ],
  "Answer a few questions about yourself first, so the plan has a target to hit.": [
    "پہلے اپنے بارے میں چند سوالوں کے جواب دیں، تاکہ پلان کے پاس کوئی ہدف ہو۔",
    "أجب عن بعض الأسئلة عن نفسك أولًا، ليكون للخطة هدف تبلغه.",
  ],
  "Describe what you ate.": ["بتائیں آپ نے کیا کھایا۔", "صِف ما أكلته."],
  "Your meal was saved, but the photo could not be uploaded.": [
    "آپ کا کھانا محفوظ ہو گیا، لیکن تصویر اپ لوڈ نہیں ہو سکی۔",
    "حُفظت وجبتك، لكن تعذّر رفع الصورة.",
  ],
  "Barcode scanning is not available yet.": [
    "بارکوڈ اسکیننگ ابھی دستیاب نہیں۔",
    "مسح الباركود غير متاح بعد.",
  ],
  "That photo is no longer available. Take another.": [
    "یہ تصویر اب دستیاب نہیں۔ دوسری لیں۔",
    "هذه الصورة لم تعد متاحة. التقط أخرى.",
  ],
  "Google sign-in did not finish. Please try again, or use your email.": [
    "Google سے سائن ان مکمل نہیں ہوا۔ دوبارہ کوشش کریں، یا اپنی ای میل استعمال کریں۔",
    "لم يكتمل تسجيل الدخول عبر Google. حاول مجددًا أو استخدم بريدك.",
  ],
  "Sign in with Apple is available on iPhone.": [
    "Apple سے سائن ان iPhone پر دستیاب ہے۔",
    "تسجيل الدخول عبر Apple متاح على iPhone.",
  ],
  "You need to be signed in to change your password.": [
    "پاس ورڈ بدلنے کے لیے سائن ان ہونا ضروری ہے۔",
    "يجب تسجيل الدخول لتغيير كلمة المرور.",
  ],
  "Your account could not be fully deleted. Nothing has been removed from your account. Please try again.": [
    "آپ کا اکاؤنٹ مکمل طور پر حذف نہیں ہو سکا۔ اکاؤنٹ سے کچھ نہیں ہٹایا گیا۔ دوبارہ کوشش کریں۔",
    "تعذّر حذف حسابك بالكامل. لم يُحذف شيء من حسابك. حاول مجددًا.",
  ],
  "Please sign in again, then delete your account.": [
    "دوبارہ سائن ان کریں، پھر اپنا اکاؤنٹ حذف کریں۔",
    "سجّل الدخول مجددًا، ثم احذف حسابك.",
  ],
  "You need to be signed in.": ["سائن ان ہونا ضروری ہے۔", "يجب تسجيل الدخول."],
  "That does not look like a product barcode.": [
    "یہ کسی پروڈکٹ کا بارکوڈ نہیں لگتا۔",
    "لا يبدو هذا باركود منتج.",
  ],
  "The food database is busy. Try again in a moment.": [
    "فوڈ ڈیٹا بیس مصروف ہے۔ تھوڑی دیر میں دوبارہ کوشش کریں۔",
    "قاعدة بيانات الأطعمة مشغولة. حاول بعد لحظة.",
  ],
  "The food database is unavailable right now.": [
    "فوڈ ڈیٹا بیس ابھی دستیاب نہیں۔",
    "قاعدة بيانات الأطعمة غير متاحة الآن.",
  ],
  "Could not reach the food database. Check your connection.": [
    "فوڈ ڈیٹا بیس تک رسائی نہیں ہو سکی۔ اپنا کنکشن چیک کریں۔",
    "تعذّر الوصول إلى قاعدة بيانات الأطعمة. تحقق من اتصالك.",
  ],
  "Purchases are not available on this device.": [
    "اس ڈیوائس پر خریداری دستیاب نہیں۔",
    "الشراء غير متاح على هذا الجهاز.",
  ],
  "That plan is not available right now.": [
    "یہ پلان ابھی دستیاب نہیں۔",
    "هذه الخطة غير متاحة الآن.",
  ],
  "That purchase could not be started.": [
    "یہ خریداری شروع نہیں ہو سکی۔",
    "تعذّر بدء عملية الشراء.",
  ],
  "That purchase did not complete.": [
    "یہ خریداری مکمل نہیں ہوئی۔",
    "لم تكتمل عملية الشراء.",
  ],
  "Manage or cancel your subscription in your App Store or Google Play account settings.": [
    "اپنی سبسکرپشن App Store یا Google Play اکاؤنٹ کی سیٹنگز میں سنبھالیں یا منسوخ کریں۔",
    "أدِر اشتراكك أو ألغِه من إعدادات حسابك في App Store أو Google Play.",
  ],
  "Purchase cancelled.": ["خریداری منسوخ ہو گئی۔", "أُلغيت عملية الشراء."],
  "We could not reach the server to confirm that purchase. It will be completed the next time you open the app, or refunded.": [
    "اس خریداری کی تصدیق کے لیے سرور تک رسائی نہیں ہو سکی۔ اگلی بار ایپ کھولنے پر یہ مکمل ہو جائے گی، یا رقم واپس ہو جائے گی۔",
    "تعذّر الوصول إلى الخادم لتأكيد الشراء. سيكتمل عند فتح التطبيق في المرة القادمة، أو يُسترد المبلغ.",
  ],
  "Sign in and try again.": [
    "سائن ان کریں اور دوبارہ کوشش کریں۔",
    "سجّل الدخول وحاول مجددًا.",
  ],
  "We could not reach the server. Check your connection and try again.": [
    "سرور تک رسائی نہیں ہو سکی۔ اپنا کنکشن چیک کر کے دوبارہ کوشش کریں۔",
    "تعذّر الوصول إلى الخادم. تحقق من اتصالك وحاول مجددًا.",
  ],
  "That feature is not available yet. Please try again later.": [
    "یہ فیچر ابھی دستیاب نہیں۔ بعد میں کوشش کریں۔",
    "هذه الميزة غير متاحة بعد. حاول لاحقًا.",
  ],
  "That took too long. Please try again.": [
    "اس میں بہت دیر لگ گئی۔ دوبارہ کوشش کریں۔",
    "استغرق ذلك وقتًا طويلًا. حاول مجددًا.",
  ],
  "Something went wrong. Please try again.": [
    "کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔",
    "حدث خطأ ما. حاول مجددًا.",
  ],
  "That email address is not valid.": [
    "یہ ای میل پتہ درست نہیں۔",
    "عنوان البريد هذا غير صالح.",
  ],
  "This account has been disabled.": [
    "یہ اکاؤنٹ غیر فعال کر دیا گیا ہے۔",
    "تم تعطيل هذا الحساب.",
  ],
  "That email or password is not right.": [
    "ای میل یا پاس ورڈ درست نہیں۔",
    "البريد أو كلمة المرور غير صحيحة.",
  ],
  "There is already an account with that email.": [
    "اس ای میل سے پہلے ہی ایک اکاؤنٹ موجود ہے۔",
    "يوجد حساب بهذا البريد بالفعل.",
  ],
  "Please sign in again before making this change.": [
    "یہ تبدیلی کرنے سے پہلے دوبارہ سائن ان کریں۔",
    "سجّل الدخول مجددًا قبل إجراء هذا التغيير.",
  ],
  "Too many attempts. Wait a moment and try again.": [
    "بہت زیادہ کوششیں۔ تھوڑا رک کر دوبارہ کوشش کریں۔",
    "محاولات كثيرة. انتظر قليلًا وحاول مجددًا.",
  ],
  "No connection. Check your network and try again.": [
    "کنکشن نہیں۔ اپنا نیٹ ورک چیک کر کے دوبارہ کوشش کریں۔",
    "لا يوجد اتصال. تحقق من الشبكة وحاول مجددًا.",
  ],
  "An account with this email already exists. Log in with your email and password.": [
    "اس ای میل سے اکاؤنٹ پہلے سے موجود ہے۔ اپنی ای میل اور پاس ورڈ سے لاگ ان کریں۔",
    "يوجد حساب بهذا البريد. سجّل الدخول ببريدك وكلمة المرور.",
  ],
  "Sign in to scan a meal.": [
    "کھانا اسکین کرنے کے لیے سائن ان کریں۔",
    "سجّل الدخول لمسح وجبة.",
  ],
  "You have used all your scans for this month.": [
    "آپ اس مہینے کے سارے اسکین استعمال کر چکے ہیں۔",
    "استخدمت كل عمليات المسح لهذا الشهر.",
  ],
  "That took too long. Try again, or describe your meal.": [
    "اس میں بہت دیر لگ گئی۔ دوبارہ کوشش کریں، یا اپنا کھانا لکھ کر بتائیں۔",
    "استغرق ذلك وقتًا طويلًا. حاول مجددًا أو صِف وجبتك.",
  ],
  "No connection to the analyser. Check your network and try again.": [
    "تجزیہ کار سے رابطہ نہیں۔ اپنا نیٹ ورک چیک کر کے دوبارہ کوشش کریں۔",
    "لا يوجد اتصال بالمحلل. تحقق من الشبكة وحاول مجددًا.",
  ],
  "We could not read that one. Try again, or describe your meal.": [
    "ہم اسے پڑھ نہیں سکے۔ دوبارہ کوشش کریں، یا اپنا کھانا لکھ کر بتائیں۔",
    "لم نتمكن من قراءتها. حاول مجددًا أو صِف وجبتك.",
  ],
  "That is all the plans for today. Come back tomorrow.": [
    "آج کے پلان ختم ہو گئے۔ کل دوبارہ آئیں۔",
    "انتهت خطط اليوم. عُد غدًا.",
  ],
  "Sign in to build a plan.": [
    "پلان بنانے کے لیے سائن ان کریں۔",
    "سجّل الدخول لبناء خطة.",
  ],
  "We could not reach the planner. Check your connection and try again.": [
    "پلانر تک رسائی نہیں ہو سکی۔ اپنا کنکشن چیک کر کے دوبارہ کوشش کریں۔",
    "تعذّر الوصول إلى المخطِّط. تحقق من اتصالك وحاول مجددًا.",
  ],
  "The plan could not be built. Try again in a moment.": [
    "پلان نہیں بن سکا۔ تھوڑی دیر میں دوبارہ کوشش کریں۔",
    "تعذّر بناء الخطة. حاول بعد لحظة.",
  ],
  // The Worker's own messages.
  "Finish setting up your profile first.": [
    "پہلے اپنی پروفائل مکمل کریں۔",
    "أكمل إعداد ملفك أولًا.",
  ],
  "Food search is busy. Try again shortly.": [
    "فوڈ سرچ مصروف ہے۔ تھوڑی دیر میں کوشش کریں۔",
    "البحث عن الأطعمة مشغول. حاول بعد قليل.",
  ],
  "Food search is not configured yet.": [
    "فوڈ سرچ ابھی ترتیب نہیں دی گئی۔",
    "البحث عن الأطعمة غير مُعَدّ بعد.",
  ],
  "Food search is unavailable. Try again.": [
    "فوڈ سرچ دستیاب نہیں۔ دوبارہ کوشش کریں۔",
    "البحث عن الأطعمة غير متاح. حاول مجددًا.",
  ],
  "Give it a moment before watching another.": [
    "اگلا دیکھنے سے پہلے تھوڑا رکیں۔",
    "انتظر قليلًا قبل مشاهدة آخر.",
  ],
  "Give the last one a moment to finish.": [
    "پچھلے کو مکمل ہونے دیں۔",
    "امنح السابق لحظة ليكتمل.",
  ],
  "Not allowed.": ["اجازت نہیں۔", "غير مسموح."],
  "Only images can be uploaded.": [
    "صرف تصاویر اپ لوڈ کی جا سکتی ہیں۔",
    "يمكن رفع الصور فقط.",
  ],
  "Photo storage is not configured yet.": [
    "تصاویر کا اسٹوریج ابھی ترتیب نہیں دیا گیا۔",
    "تخزين الصور غير مُعَدّ بعد.",
  ],
  "Purchases are not available yet. Please try again later.": [
    "خریداری ابھی دستیاب نہیں۔ بعد میں کوشش کریں۔",
    "الشراء غير متاح بعد. حاول لاحقًا.",
  ],
  "Send either a photo or a description.": [
    "تصویر بھیجیں یا تفصیل لکھیں۔",
    "أرسل صورة أو وصفًا.",
  ],
  "Sign in first.": ["پہلے سائن ان کریں۔", "سجّل الدخول أولًا."],
  "That account no longer exists.": [
    "یہ اکاؤنٹ اب موجود نہیں۔",
    "هذا الحساب لم يعد موجودًا.",
  ],
  "That code has expired. Ask for a new one.": [
    "یہ کوڈ ختم ہو چکا ہے۔ نیا منگوائیں۔",
    "انتهت صلاحية الرمز. اطلب رمزًا جديدًا.",
  ],
  "That could not be turned into a plan. Try describing what you eat differently.":
      [
        "اس سے پلان نہیں بن سکا۔ اپنا کھانا کسی اور طرح بیان کر کے دیکھیں۔",
        "تعذّر تحويل ذلك إلى خطة. جرّب وصف ما تأكله بطريقة أخرى.",
      ],
  "That image is too large. It should be downsized before upload.": [
    "یہ تصویر بہت بڑی ہے۔ اپ لوڈ سے پہلے اسے چھوٹا کرنا چاہیے۔",
    "هذه الصورة كبيرة جدًا. يجب تصغيرها قبل الرفع.",
  ],
  "That is a lot of searching. Give it a few minutes.": [
    "بہت زیادہ تلاش ہو گئی۔ چند منٹ رکیں۔",
    "بحث كثير. انتظر بضع دقائق.",
  ],
  "That is all the bonus scans for today. Come back tomorrow, or upgrade for more.":
      [
        "آج کے بونس اسکین ختم ہو گئے۔ کل آئیں، یا مزید کے لیے اپ گریڈ کریں۔",
        "انتهت عمليات المسح الإضافية لليوم. عُد غدًا أو رقِّ اشتراكك للمزيد.",
      ],
  "That meal id is not valid.": [
    "یہ کھانے کی شناخت درست نہیں۔",
    "معرّف الوجبة غير صالح.",
  ],
  "That one took too long to work out. Try a closer photo.": [
    "اسے سمجھنے میں بہت دیر لگی۔ قریب سے تصویر لیں۔",
    "استغرق تحليلها وقتًا طويلًا. جرّب صورة أقرب.",
  ],
  "That photo could not be analysed. Try another, or describe your meal.": [
    "اس تصویر کا تجزیہ نہیں ہو سکا۔ دوسری لیں، یا اپنا کھانا لکھ کر بتائیں۔",
    "تعذّر تحليل هذه الصورة. جرّب أخرى أو صِف وجبتك.",
  ],
  "That photo could not be read. Try another one, or describe your meal.": [
    "یہ تصویر پڑھی نہیں جا سکی۔ دوسری لیں، یا اپنا کھانا لکھ کر بتائیں۔",
    "تعذّرت قراءة هذه الصورة. جرّب أخرى أو صِف وجبتك.",
  ],
  "That photo is empty.": ["یہ تصویر خالی ہے۔", "هذه الصورة فارغة."],
  "That plan is not available.": [
    "یہ پلان دستیاب نہیں۔",
    "هذه الخطة غير متاحة.",
  ],
  "That purchase could not be verified.": [
    "اس خریداری کی تصدیق نہیں ہو سکی۔",
    "تعذّر التحقق من عملية الشراء.",
  ],
  "That purchase has no active term.": [
    "اس خریداری کی کوئی فعال مدت نہیں۔",
    "لا توجد مدة نشطة لهذه العملية.",
  ],
  "That purchase is missing its receipt.": [
    "اس خریداری کی رسید موجود نہیں۔",
    "إيصال عملية الشراء مفقود.",
  ],
  "That receipt holds no subscription.": [
    "اس رسید میں کوئی سبسکرپشن نہیں۔",
    "لا يحتوي هذا الإيصال على اشتراك.",
  ],
  "That subscription has expired.": [
    "یہ سبسکرپشن ختم ہو چکی ہے۔",
    "انتهى هذا الاشتراك.",
  ],
  "That subscription is not active.": [
    "یہ سبسکرپشن فعال نہیں۔",
    "هذا الاشتراك غير نشط.",
  ],
  "The analyser is busy. Try again in a moment.": [
    "تجزیہ کار مصروف ہے۔ تھوڑی دیر میں دوبارہ کوشش کریں۔",
    "المحلل مشغول. حاول بعد لحظة.",
  ],
  "The analyser is not configured correctly. Please contact support.": [
    "تجزیہ کار درست ترتیب میں نہیں۔ براہ کرم سپورٹ سے رابطہ کریں۔",
    "المحلل غير مُعَدّ بشكل صحيح. تواصل مع الدعم.",
  ],
  "The analyser returned a bad response.": [
    "تجزیہ کار نے غلط جواب دیا۔",
    "أعاد المحلل استجابة غير صالحة.",
  ],
  "The analyser returned nothing.": [
    "تجزیہ کار نے کچھ واپس نہیں کیا۔",
    "لم يُعِد المحلل شيئًا.",
  ],
  "The plan came back incomplete. Try again.": [
    "پلان نامکمل آیا۔ دوبارہ کوشش کریں۔",
    "عادت الخطة ناقصة. حاول مجددًا.",
  ],
  "The plan came back malformed. Try again.": [
    "پلان خراب حالت میں آیا۔ دوبارہ کوشش کریں۔",
    "عادت الخطة بصيغة خاطئة. حاول مجددًا.",
  ],
  "The plan request was not understood.": [
    "پلان کی درخواست سمجھ نہیں آئی۔",
    "لم يُفهم طلب الخطة.",
  ],
  "The planner returned nothing. Try again.": [
    "پلانر نے کچھ واپس نہیں کیا۔ دوبارہ کوشش کریں۔",
    "لم يُعِد المخطِّط شيئًا. حاول مجددًا.",
  ],
  "The service is at capacity for today. Please try again tomorrow.": [
    "آج سروس اپنی حد تک پہنچ گئی ہے۔ کل دوبارہ کوشش کریں۔",
    "بلغت الخدمة طاقتها لليوم. حاول غدًا.",
  ],
  "The service is briefly unavailable. Try again in a few minutes.": [
    "سروس کچھ دیر کے لیے دستیاب نہیں۔ چند منٹ میں دوبارہ کوشش کریں۔",
    "الخدمة غير متاحة لفترة قصيرة. حاول بعد بضع دقائق.",
  ],
  "This account has no email address.": [
    "اس اکاؤنٹ کا کوئی ای میل پتہ نہیں۔",
    "لا يملك هذا الحساب بريدًا إلكترونيًا.",
  ],
  "This request could not be verified.": [
    "اس درخواست کی تصدیق نہیں ہو سکی۔",
    "تعذّر التحقق من هذا الطلب.",
  ],
  "Too many codes requested. Try again in an hour.": [
    "بہت زیادہ کوڈ منگوائے گئے۔ ایک گھنٹے بعد کوشش کریں۔",
    "طلبت رموزًا كثيرة. حاول بعد ساعة.",
  ],
  "Too many wrong codes. Ask for a new one.": [
    "بہت زیادہ غلط کوڈ۔ نیا منگوائیں۔",
    "رموز خاطئة كثيرة. اطلب رمزًا جديدًا.",
  ],
  "We could not reach the App Store to confirm that purchase. Please try again.": [
    "خریداری کی تصدیق کے لیے App Store تک رسائی نہیں ہو سکی۔ دوبارہ کوشش کریں۔",
    "تعذّر الوصول إلى App Store لتأكيد الشراء. حاول مجددًا.",
  ],
  "We could not reach the Play Store to confirm that purchase. Please try again.": [
    "خریداری کی تصدیق کے لیے Play Store تک رسائی نہیں ہو سکی۔ دوبارہ کوشش کریں۔",
    "تعذّر الوصول إلى Play Store لتأكيد الشراء. حاول مجددًا.",
  ],
  "We could not send that email. Check the address and try again.": [
    "ای میل نہیں بھیجی جا سکی۔ پتہ چیک کر کے دوبارہ کوشش کریں۔",
    "تعذّر إرسال البريد. تحقق من العنوان وحاول مجددًا.",
  ],
  "That did not work. Try again in a moment.": [
    "یہ کام نہیں ہوا۔ تھوڑی دیر میں دوبارہ کوشش کریں۔",
    "لم ينجح ذلك. حاول بعد لحظة.",
  ],
  "We could not add those scans. Try again in a moment.": [
    "یہ اسکین شامل نہیں ہو سکے۔ تھوڑی دیر میں دوبارہ کوشش کریں۔",
    "تعذّرت إضافة عمليات المسح. حاول بعد لحظة.",
  ],
  "That did not go through. Please try again.": [
    "یہ مکمل نہیں ہوا۔ دوبارہ کوشش کریں۔",
    "لم يتم ذلك. حاول مجددًا.",
  ],
  "No such route.": ["ایسا کوئی راستہ نہیں۔", "لا يوجد مسار كهذا."],
};
