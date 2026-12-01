import '../models/models.dart';
import 'notification_voice.dart';

/// The language scheduled notifications are written in.
///
/// Notifications are planned by pure code with no `BuildContext` — they are
/// handed to the OS days ahead — so they cannot use `context.l10n`. The app's
/// language is resolved once by the coordinator (`MealReminders`) and passed
/// down; English is [VoiceCopy], unchanged, and Urdu and Arabic are here,
/// holding the same rules: no number, no guilt, no exclamation mark, and a
/// meal reminder that says which meal or what to do.
enum NotificationLanguage {
  en,
  ur,
  ar;

  /// From a language code; anything not offered is English.
  static NotificationLanguage parse(String? code) => switch (code) {
    'ur' => ur,
    'ar' => ar,
    _ => en,
  };
}

/// Notification words in any of the three languages.
abstract final class NotificationText {
  static String mealTitle(MealSlot slot, NotificationLanguage lang) =>
      switch (lang) {
        NotificationLanguage.en => switch (slot) {
          MealSlot.breakfast => 'Breakfast',
          MealSlot.lunch => 'Lunch',
          MealSlot.dinner => 'Dinner',
          MealSlot.snack => 'Snack',
        },
        NotificationLanguage.ur => switch (slot) {
          MealSlot.breakfast => 'ناشتہ',
          MealSlot.lunch => 'دوپہر کا کھانا',
          MealSlot.dinner => 'رات کا کھانا',
          MealSlot.snack => 'ہلکا پھلکا',
        },
        NotificationLanguage.ar => switch (slot) {
          MealSlot.breakfast => 'الفطور',
          MealSlot.lunch => 'الغداء',
          MealSlot.dinner => 'العشاء',
          MealSlot.snack => 'وجبة خفيفة',
        },
      };

  static String water(NotificationLanguage lang) =>
      _pick(lang, 'Water', 'پانی', 'الماء');
  static String weighInTitle(NotificationLanguage lang) =>
      _pick(lang, 'Weekly weigh-in', 'ہفتہ وار وزن', 'الوزن الأسبوعي');
  static String eveningTitle(NotificationLanguage lang) =>
      _pick(lang, 'Today so far', 'آج اب تک', 'اليوم حتى الآن');
  static String recapTitle(NotificationLanguage lang) =>
      _pick(lang, 'Plate Recap', 'پلیٹ ریکیپ', 'ملخص الأطباق');
  static String suhoorTitle(NotificationLanguage lang) =>
      _pick(lang, 'Suhoor', 'سحری', 'السحور');
  static String iftarTitle(NotificationLanguage lang) =>
      _pick(lang, 'Iftar', 'افطار', 'الإفطار');

  /// The meal reminder's three buttons.
  static String actionAgain(NotificationLanguage lang) =>
      _pick(lang, 'Same as last time', 'پچھلی بار جیسا', 'مثل المرة السابقة');
  static String actionSnap(NotificationLanguage lang) =>
      _pick(lang, 'Snap it', 'تصویر لیں', 'صوّره');
  static String actionSkip(NotificationLanguage lang) =>
      _pick(lang, 'Not today', 'آج نہیں', 'ليس اليوم');

  static String monthName(int month, NotificationLanguage lang) =>
      switch (lang) {
        NotificationLanguage.en => const [
          'January', 'February', 'March', 'April', 'May', 'June', 'July',
          'August', 'September', 'October', 'November', 'December',
        ],
        NotificationLanguage.ur => const [
          'جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون', 'جولائی',
          'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر',
        ],
        NotificationLanguage.ar => const [
          'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو',
          'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
        ],
      }[month - 1];

  /// A meal reminder's body, rotating by day like [VoiceCopy.meal].
  static String meal(
    MealSlot slot,
    NotificationVoice voice,
    DateTime on,
    NotificationLanguage lang,
  ) {
    if (lang == NotificationLanguage.en) return VoiceCopy.meal(slot, voice, on);
    final lines = mealLines(slot, voice, lang);
    return lines[on.difference(DateTime(on.year)).inDays % lines.length];
  }

  static List<String> mealLines(
    MealSlot slot,
    NotificationVoice voice,
    NotificationLanguage lang,
  ) => switch (lang) {
    NotificationLanguage.en => VoiceCopy.mealLines(slot, voice),
    NotificationLanguage.ur => _urMeal[voice]![slot]!,
    NotificationLanguage.ar => _arMeal[voice]![slot]!,
  };

  static String evening(NotificationVoice voice, NotificationLanguage lang) =>
      switch (lang) {
        NotificationLanguage.en => VoiceCopy.evening(voice),
        NotificationLanguage.ur => _byVoice(
          voice,
          'آج کا کچھ اور درج کرنا ہے؟ پورا دن سب سے زیادہ بتاتا ہے۔',
          'آج کی ڈائری میں ایک پلیٹ کی جگہ ابھی باقی ہے۔',
          'آج کا کچھ اور؟',
        ),
        NotificationLanguage.ar => _byVoice(
          voice,
          'هل بقي شيء من اليوم لتسجّله؟ اليوم الكامل يخبرك أكثر.',
          'في يوميات اليوم مكان لطبق آخر. الأفوكادو يستمع.',
          'شيء آخر من اليوم؟',
        ),
      };

  static String waterBody(NotificationVoice voice, NotificationLanguage lang) =>
      switch (lang) {
        NotificationLanguage.en => VoiceCopy.water(voice),
        NotificationLanguage.ur => _byVoice(
          voice,
          'ایک گلاس پانی کا وقت۔',
          'پانی۔ سب سے پرانا مشروب۔ ایک گلاس بنتا ہے۔',
          'پانی۔',
        ),
        NotificationLanguage.ar => _byVoice(
          voice,
          'حان وقت كوب ماء.',
          'الماء. المشروب الأصلي. يستحق كوبًا.',
          'ماء.',
        ),
      };

  static String weighIn(NotificationVoice voice, NotificationLanguage lang) =>
      switch (lang) {
        NotificationLanguage.en => VoiceCopy.weighIn(voice),
        NotificationLanguage.ur => _byVoice(
          voice,
          'رجحان جاری رکھنے کے لیے وزن کر لیں۔',
          'ترازو کا وقت۔ ایک عدد، فیصلہ نہیں۔',
          'وزن۔',
        ),
        NotificationLanguage.ar => _byVoice(
          voice,
          'قِف على الميزان ليستمر منحناك.',
          'وقت الميزان. رقم، لا حُكم.',
          'الوزن.',
        ),
      };

  static String recap(
    NotificationVoice voice,
    String month,
    NotificationLanguage lang,
  ) => switch (lang) {
    NotificationLanguage.en => VoiceCopy.recap(voice, month),
    NotificationLanguage.ur => _byVoice(
      voice,
      'آپ کی $month کی پلیٹیں، ایک فریم میں۔',
      'پورے $month کی پلیٹیں ایک گیلری میں۔ ایک نظر دیکھیں۔',
      '$month، ایک پلیٹ پر۔',
    ),
    NotificationLanguage.ar => _byVoice(
      voice,
      'أطباقك في $month، في إطار واحد.',
      'شهر من أطباق $month دخل معرضًا. ألقِ نظرة.',
      '$month، في طبق.',
    ),
  };

  static String suhoor(NotificationVoice voice, NotificationLanguage lang) =>
      switch (lang) {
        NotificationLanguage.en => VoiceCopy.suhoor(voice),
        NotificationLanguage.ur => _byVoice(
          voice,
          'سحری کا وقت۔ کچھ ایسا جو دن بھر ساتھ دے۔',
          'سحری۔ ایوکاڈو بھی جاگ رہا ہے، کچھ زیادہ خوش نہیں۔',
          'سحری۔',
        ),
        NotificationLanguage.ar => _byVoice(
          voice,
          'وقت السحور. شيء يكفيك حتى المغرب.',
          'السحور. الأفوكادو مستيقظ أيضًا، وليس سعيدًا بذلك.',
          'السحور.',
        ),
      };

  static String iftar(NotificationVoice voice, NotificationLanguage lang) =>
      switch (lang) {
        NotificationLanguage.en => VoiceCopy.iftar(voice),
        NotificationLanguage.ur => _byVoice(
          voice,
          'افطار مبارک۔ موقع ملے تو اپنی پلیٹ کی تصویر لیں۔',
          'کھجوریں کھائی جا چکیں۔ اب پلیٹ کی باری۔ تصویر بنتی ہے۔',
          'افطار درج کریں۔',
        ),
        NotificationLanguage.ar => _byVoice(
          voice,
          'إفطارًا مباركًا. صوّر طبقك حين تستطيع.',
          'أُكلت التمرات. الطبق هو التالي. يستحق صورة.',
          'سجّل إفطارك.',
        ),
      };

  static String _pick(NotificationLanguage lang, String en, String ur, String ar) =>
      switch (lang) {
        NotificationLanguage.en => en,
        NotificationLanguage.ur => ur,
        NotificationLanguage.ar => ar,
      };

  static String _byVoice(
    NotificationVoice voice,
    String gentle,
    String deadpan,
    String minimal,
  ) => switch (voice) {
    NotificationVoice.gentle => gentle,
    NotificationVoice.deadpan => deadpan,
    NotificationVoice.minimal => minimal,
  };

  static const _urMeal = <NotificationVoice, Map<MealSlot, List<String>>>{
    NotificationVoice.gentle: {
      MealSlot.breakfast: [
        'پلیٹ خالی ہونے سے پہلے تصویر لے لیں۔',
        'ابھی ایک تصویر، اور ناشتہ درج۔',
      ],
      MealSlot.lunch: [
        'دوپہر کا کھانا ختم ہونے سے پہلے تصویر لے لیں۔',
        'ابھی ایک تصویر، اور دوپہر کا کھانا درج۔',
      ],
      MealSlot.dinner: [
        'جب تک کھانا پلیٹ میں ہے، تصویر لے لیں۔',
        'ابھی ایک تصویر، اور رات کا کھانا درج۔',
      ],
      MealSlot.snack: ['ابھی ایک تصویر، اور یہ درج۔'],
    },
    NotificationVoice.deadpan: {
      MealSlot.breakfast: [
        'ناشتہ ہوا ہے؟ ایک تصویر ثبوت ہوگی۔',
        'ایوکاڈو ناشتہ دیکھنا چاہتا ہے۔ سائنس کے لیے۔',
      ],
      MealSlot.lunch: [
        'دوپہر کے کھانے کا وقت۔ کل والا پیالہ؟',
        'کیمرہ آپ کے دوپہر کے کھانے سے ملنا چاہتا ہے۔',
      ],
      MealSlot.dinner: [
        'رات کا کھانا: تصویر نہیں تو ہوا ہی نہیں۔',
        'ایوکاڈو رات کے کھانے کا انتظار نہ کرنے کا ناٹک کر رہا ہے۔',
      ],
      MealSlot.snack: ['ہلکا پھلکا نظر آیا۔ ایک تصویر اور درج۔'],
    },
    NotificationVoice.minimal: {
      MealSlot.breakfast: ['ناشتہ۔ تصویر لیں۔'],
      MealSlot.lunch: ['دوپہر کا کھانا۔ تصویر لیں۔'],
      MealSlot.dinner: ['رات کا کھانا۔ تصویر لیں۔'],
      MealSlot.snack: ['ہلکا پھلکا۔ تصویر لیں۔'],
    },
  };

  static const _arMeal = <NotificationVoice, Map<MealSlot, List<String>>>{
    NotificationVoice.gentle: {
      MealSlot.breakfast: [
        'التقط صورة قبل أن يفرغ الطبق.',
        'صورة واحدة الآن، ويُسجَّل الفطور.',
      ],
      MealSlot.lunch: [
        'صوّر غداءك قبل أن يختفي.',
        'صورة واحدة الآن، ويُسجَّل الغداء.',
      ],
      MealSlot.dinner: [
        'صوّر العشاء ما دام في الطبق.',
        'صورة واحدة الآن، ويُسجَّل العشاء.',
      ],
      MealSlot.snack: ['صورة واحدة الآن، وتُسجَّل.'],
    },
    NotificationVoice.deadpan: {
      MealSlot.breakfast: [
        'الفطور موجود، على ما يُقال. صورة تثبت ذلك.',
        'الأفوكادو يريد رؤية الفطور. لأغراض علمية.',
      ],
      MealSlot.lunch: [
        'حان وقت الغداء. نفس الطبق كالأمس؟',
        'الكاميرا تودّ التعرّف على غدائك.',
      ],
      MealSlot.dinner: [
        'العشاء: إمّا صورة، أو لم يحدث.',
        'الأفوكادو يتظاهر بأنه لا ينتظر العشاء.',
      ],
      MealSlot.snack: ['رُصدت وجبة خفيفة. صورة واحدة وتُسجَّل.'],
    },
    NotificationVoice.minimal: {
      MealSlot.breakfast: ['الفطور. صوّره.'],
      MealSlot.lunch: ['الغداء. صوّره.'],
      MealSlot.dinner: ['العشاء. صوّره.'],
      MealSlot.snack: ['وجبة خفيفة. صوّرها.'],
    },
  };
}
