// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get activityDelete => 'حذف کریں';

  @override
  String get activityEdit => 'ورزش میں ترمیم کریں';

  @override
  String get activityEmpty => 'آج کچھ درج نہیں ہوا۔';

  @override
  String get activityEstimateNote =>
      'یہ آپ کے وزن اور ورزش کے دورانیے سے لگایا گیا اندازہ ہے۔ اسے آپ کے کیلوریز بجٹ میں شامل نہیں کیا جاتا۔';

  @override
  String get activityEstimatedEnergy => 'اندازاً توانائی';

  @override
  String get activityLoadFailed => 'آج کی ورزش لوڈ نہیں ہو سکی۔';

  @override
  String get activityLog => 'ورزش درج کریں';

  @override
  String activityMinutes(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String get activityMinutesLabel => 'منٹ';

  @override
  String activityRowSpoken(String name, int minutes, int kcal) {
    return '$name، $minutes منٹ، $kcal کلو کیلوریز';
  }

  @override
  String get activityTitle => 'ورزش';

  @override
  String activityTotal(int minutes, int kcal) {
    return '$minutes منٹ · $kcal کیلوریز';
  }

  @override
  String get analysisCalorieTrends => 'کیلوریز کے رجحانات';

  @override
  String get analysisCarbs => 'کاربز';

  @override
  String get analysisConsistencyHalf => 'اس مدت کا اچھا خاصا آدھا حصہ درج ہے۔';

  @override
  String get analysisConsistencyLow =>
      'زیادہ تر دنوں میں کچھ کھانے درج نہیں، اس لیے اوپر کی اوسط کم ہے۔';

  @override
  String get analysisConsistencyMost =>
      'زیادہ تر دن مکمل درج ہیں۔ اسی سے یہ نمبر قابلِ اعتماد بنتے ہیں۔';

  @override
  String get analysisConsistencyNone => 'ابھی کوئی دن مکمل درج نہیں ہوا۔';

  @override
  String analysisDaysOverBudget(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن $kcal کیلوریز سے زیادہ',
      one: '1 دن $kcal کیلوریز سے زیادہ',
    );
    return '$_temp0';
  }

  @override
  String analysisDaysUnderGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن ہدف سے کم',
      one: '1 دن ہدف سے کم',
    );
    return '$_temp0';
  }

  @override
  String get analysisFats => 'چکنائی';

  @override
  String get analysisFullPicture => 'مکمل درج شدہ دن';

  @override
  String analysisHeroBody(int calories, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days درج شدہ دنوں میں روزانہ $calories کیلوریز۔',
      one: '1 درج شدہ دن میں روزانہ $calories کیلوریز۔',
    );
    return '$_temp0';
  }

  @override
  String get analysisHeroEmpty =>
      'رجحانات دیکھیں۔ پیٹرن پہچانیں۔ اپنے اہداف حاصل کریں۔';

  @override
  String get analysisHeroTitle => 'آپ کی غذائیت کا تجزیہ';

  @override
  String get analysisHowLogged => 'آپ نے کیسے درج کیا';

  @override
  String get analysisMacroClose => 'آپ کی تقسیم آپ کے پلان کے قریب ہے۔';

  @override
  String get analysisMacroDistribution => 'میکرو کی تقسیم';

  @override
  String get analysisMacroEmpty =>
      'اپنی تقسیم دیکھنے کے لیے چند کھانے درج کریں۔';

  @override
  String analysisMacroOver(int points, String macro) {
    return '$macro میں آپ اپنے پلان سے $points پوائنٹس زیادہ ہیں۔';
  }

  @override
  String get analysisMacroSplit => 'اس مدت میں آپ کے میکرو کی تقسیم۔';

  @override
  String analysisMacroUnder(int points, String macro) {
    return '$macro میں آپ اپنے پلان سے $points پوائنٹس کم ہیں۔';
  }

  @override
  String get analysisNoDataPeriod => 'اس مدت میں ابھی کچھ درج نہیں ہوا۔';

  @override
  String get analysisNoDataWindow => 'اس مدت میں ابھی کچھ درج نہیں ہوا۔';

  @override
  String get analysisNounCarbs => 'کاربز';

  @override
  String get analysisNounFat => 'چکنائی';

  @override
  String get analysisNounProtein => 'پروٹین';

  @override
  String analysisOfWindow(int window) {
    return '$window میں سے';
  }

  @override
  String get analysisPeriodDaily => 'روزانہ';

  @override
  String get analysisPeriodMonthly => 'ماہانہ';

  @override
  String get analysisPeriodWeekly => 'ہفتہ وار';

  @override
  String analysisPeriodsOverBudget(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مدتیں $kcal کیلوریز سے زیادہ',
      one: '1 مدت $kcal کیلوریز سے زیادہ',
    );
    return '$_temp0';
  }

  @override
  String analysisPeriodsUnderGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مدتیں ہدف سے کم',
      one: '1 مدت ہدف سے کم',
    );
    return '$_temp0';
  }

  @override
  String get analysisProtein => 'پروٹین';

  @override
  String get analysisSlotBreakfast => 'ناشتہ';

  @override
  String get analysisSlotDinner => 'رات کا کھانا';

  @override
  String get analysisSlotLunch => 'دوپہر کا کھانا';

  @override
  String get analysisSlotSnack => 'ہلکا پھلکا';

  @override
  String get analysisSourceBarcode => 'بارکوڈ';

  @override
  String get analysisSourceDescribed => 'بیان کردہ';

  @override
  String get analysisSourcePhoto => 'تصویر';

  @override
  String get analysisSourceSearch => 'تلاش';

  @override
  String get analysisTitle => 'تجزیہ';

  @override
  String get analysisWhereFrom => 'یہ کہاں سے آتا ہے';

  @override
  String get authBackToLogin => 'لاگ ان پر واپس جائیں';

  @override
  String authButtonWorking(String label) {
    return '$label، جاری ہے';
  }

  @override
  String authCodeSent(String email) {
    return 'کوڈ $email پر بھیج دیا گیا۔';
  }

  @override
  String get authConfirmPassword => 'پاس ورڈ کی تصدیق';

  @override
  String get authConfirmPasswordHint => 'پاس ورڈ دوبارہ درج کریں';

  @override
  String get authConfirmPasswordPrompt => 'براہ کرم پاس ورڈ کی تصدیق کریں';

  @override
  String get authContinueApple => 'Apple کے ساتھ جاری رکھیں';

  @override
  String get authContinueGoogle => 'Google کے ساتھ جاری رکھیں';

  @override
  String get authCreateAccount => 'اپنا اکاؤنٹ بنائیں';

  @override
  String get authEmail => 'ای میل';

  @override
  String get authEmailHint => 'ای میل درج کریں';

  @override
  String get authEnterAPassword => 'براہ کرم پاس ورڈ درج کریں';

  @override
  String get authEnterEmail => 'براہ کرم اپنا ای میل درج کریں';

  @override
  String get authEnterFullName => 'براہ کرم اپنا پورا نام درج کریں';

  @override
  String get authEnterNewPassword => 'براہ کرم نیا پاس ورڈ درج کریں';

  @override
  String get authEnterPassword => 'براہ کرم اپنا پاس ورڈ درج کریں';

  @override
  String get authForgotPasswordLink => 'پاس ورڈ بھول گئے؟';

  @override
  String get authForgotSubtitle =>
      'کوئی بات نہیں! اپنا ای میل درج کریں، ہم\nآپ کو ری سیٹ لنک بھیج دیں گے۔';

  @override
  String get authForgotTitle => 'اپنا پاس ورڈ بھول گئے؟';

  @override
  String get authFullName => 'پورا نام';

  @override
  String get authFullNameHint => 'پورا نام درج کریں';

  @override
  String get authGenericError => 'کچھ غلط ہو گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get authHaveAccount => 'پہلے سے اکاؤنٹ ہے؟ ';

  @override
  String get authHidePassword => 'پاس ورڈ چھپائیں';

  @override
  String get authLogIn => 'لاگ ان';

  @override
  String get authNewPassword => 'نیا پاس ورڈ';

  @override
  String get authNewPasswordHint => 'نیا پاس ورڈ درج کریں';

  @override
  String get authNoAccount => 'اکاؤنٹ نہیں ہے؟ ';

  @override
  String get authNoCode => 'کوڈ نہیں ملا؟';

  @override
  String get authOr => 'یا';

  @override
  String get authPassword => 'پاس ورڈ';

  @override
  String get authPasswordChanged => 'پاس ورڈ تبدیل ہو گیا';

  @override
  String get authPasswordChangedBody =>
      'آپ کا پاس ورڈ اپ ڈیٹ ہو گیا! اب آپ نئی تفصیلات سے لاگ ان کر سکتے ہیں۔';

  @override
  String get authPasswordHint => 'پاس ورڈ درج کریں';

  @override
  String get authPasswordsDontMatch => 'پاس ورڈ آپس میں نہیں ملتے';

  @override
  String get authResendCode => 'کوڈ دوبارہ بھیجیں';

  @override
  String get authResetPassword => 'پاس ورڈ ری سیٹ کریں';

  @override
  String get authResetSubtitle =>
      'اپنے اکاؤنٹ تک دوبارہ رسائی کے لیے\nنیا پاس ورڈ درج کریں۔';

  @override
  String get authResetTitle => 'اپنا پاس ورڈ ری سیٹ کریں';

  @override
  String get authRuleCommon => 'عام استعمال ہونے والا پاس ورڈ نہیں';

  @override
  String get authRuleCommonError =>
      'یہ پاس ورڈ بہت عام ہے — کوئی ایسا چنیں جس کا اندازہ لگانا مشکل ہو';

  @override
  String authRuleLength(int count) {
    return 'کم از کم $count حروف';
  }

  @override
  String authRuleLengthError(int count) {
    return 'کم از کم $count حروف استعمال کریں';
  }

  @override
  String get authRulePersonal => 'آپ کا نام یا ای میل شامل نہیں';

  @override
  String get authRulePersonalError =>
      'پاس ورڈ میں اپنا نام یا ای میل استعمال نہ کریں';

  @override
  String get authSendResetLink => 'ری سیٹ لنک بھیجیں';

  @override
  String get authShowPassword => 'پاس ورڈ دکھائیں';

  @override
  String get authSignUp => 'سائن اپ';

  @override
  String get authStrengthFair => 'مناسب';

  @override
  String get authStrengthGood => 'اچھا';

  @override
  String get authStrengthStrong => 'مضبوط';

  @override
  String get authStrengthTooWeak => 'بہت کمزور';

  @override
  String get authStrengthWeak => 'کمزور';

  @override
  String get authTagline => 'بہتر کھائیں۔ پھر سے درست راہ پر آئیں۔';

  @override
  String get authVerify => 'تصدیق کریں';

  @override
  String authVerifySubtitle(String email) {
    return 'ہمارا بھیجا ہوا کوڈ درج کریں\n$email';
  }

  @override
  String get authVerifyTitle => 'اپنے ای میل کی تصدیق کریں';

  @override
  String get authWelcomeBack => 'Carbs AI میں دوبارہ خوش آمدید';

  @override
  String get back => 'واپس';

  @override
  String get barcodeCameraDenied =>
      'بارکوڈ پڑھنے کے لیے Carbs AI کو کیمرے تک رسائی چاہیے۔ آپ اسے ترتیبات میں آن کر سکتے ہیں۔';

  @override
  String get barcodeDigitsOnly => 'صرف ہندسے۔';

  @override
  String get barcodeEntryHint => 'لکیروں کے نیچے چھپے ہندسے۔';

  @override
  String get barcodeEntryTitle => 'بارکوڈ درج کریں';

  @override
  String get barcodeInvalid => 'یہ درست بارکوڈ نہیں — ہندسے دوبارہ دیکھیں۔';

  @override
  String get barcodeLengths => 'بارکوڈ 8، 12، 13 یا 14 ہندسوں کا ہوتا ہے۔';

  @override
  String get barcodeLookUp => 'تلاش کریں';

  @override
  String get barcodePointCamera => 'کیمرہ پروڈکٹ کے بارکوڈ کی طرف کریں۔';

  @override
  String get barcodeScannerFailed =>
      'اسکینر شروع نہیں ہو سکا۔ اس کے بجائے تصویر آزمائیں۔';

  @override
  String get barcodeStarting => 'ریڈر شروع ہو رہا ہے…';

  @override
  String get barcodeTypeNumber => 'نمبر لکھیں';

  @override
  String get barcodeUnsupported => 'یہ ڈیوائس بارکوڈ اسکین نہیں کر سکتی۔';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get continueLabel => 'جاری رکھیں';

  @override
  String get describeAnalyse => 'تجزیہ کریں';

  @override
  String get describeEmpty => 'بتائیں کہ آپ نے کیا کھایا۔';

  @override
  String get describeExample1 =>
      'پیپرونی پیزا کے دو سلائس اور رینچ کے ساتھ سائیڈ سلاد';

  @override
  String get describeExample2 => 'بڑی فلیٹ وائٹ کافی اور ایک بلیو بیری مفن';

  @override
  String get describeExample3 => 'چکن بوریٹو، چاول کے بغیر، اضافی گواکامولی';

  @override
  String get describeExamplesHeading => 'کچھ اس طرح آزمائیں';

  @override
  String get describeHint => 'مثلاً مکھن والے ٹوسٹ پر دو انڈے';

  @override
  String get describeIntro =>
      'اپنے الفاظ میں بتائیں کہ آپ نے کیا کھایا۔ جتنی زیادہ تفصیل — کتنا، کیسے پکا، اوپر کیا تھا — اتنا درست اندازہ۔';

  @override
  String get describeTitle => 'بیان کریں';

  @override
  String get dietAddToMine => 'میری ڈائٹ میں شامل کریں';

  @override
  String get dietAddedToday => 'آج میں شامل ہو گیا';

  @override
  String get dietBuildCardBody =>
      '50 سیکنڈ کا کوئز — جو اچھا لگے اس پر ٹیپ کریں';

  @override
  String get dietBuildCardTitle => 'اپنے ذائقے کے مطابق پلان بنائیں';

  @override
  String get dietBuiltForYou => 'آپ کے لیے تیار کردہ';

  @override
  String dietDayCaption(String calories) {
    return 'لکھے گئے حساب سے تقریباً $calories — حصے اپنے دن کے مطابق کم یا زیادہ کریں۔';
  }

  @override
  String get dietDayTitle => 'اس پلان پر ایک دن';

  @override
  String get dietEat => 'کھائیں';

  @override
  String get dietEmptyBody =>
      'ٹریکنگ کو اور آسان بنانے کے لیے ایک ذاتی ڈائٹ شروع کریں۔';

  @override
  String get dietEmptyTitle => 'ابھی کوئی ڈائٹ پلان نہیں۔';

  @override
  String get dietGoal => 'ہدف';

  @override
  String get dietHeroBody => 'آپ کے اہداف اور طرزِ زندگی کے مطابق ذاتی پلان۔';

  @override
  String get dietHeroTitle => 'ڈائٹ پلان دیکھیں';

  @override
  String get dietHowItWorks => 'یہ کیسے کام کرتا ہے';

  @override
  String get dietKeepLow => 'کم رکھیں';

  @override
  String get dietLogFailed => 'یہ درج نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get dietLogThisMeal => 'یہ کھانا درج کریں';

  @override
  String get dietMacroCalories => 'کیلوریز';

  @override
  String get dietMacroCarbs => 'کاربز';

  @override
  String get dietMacroFat => 'چکنائی';

  @override
  String get dietMacroProtein => 'پروٹین';

  @override
  String dietMealLogged(String title) {
    return '$title درج ہو گیا۔';
  }

  @override
  String get dietRebuildSemantics => 'انہی جوابات سے ایک مختلف پلان بنائیں';

  @override
  String get dietRemoveFromMine => 'میری ڈائٹ سے ہٹائیں';

  @override
  String get dietSlotBreakfast => 'ناشتہ';

  @override
  String get dietSlotDinner => 'رات کا کھانا';

  @override
  String get dietSlotLunch => 'دوپہر کا کھانا';

  @override
  String get dietSlotSnack => 'ہلکا پھلکا';

  @override
  String get dietSomethingElse => 'کچھ اور';

  @override
  String get dietSomethingElseBody => 'وہی جوابات، ایک نیا دن';

  @override
  String get dietTabAll => 'تمام ڈائٹس';

  @override
  String get dietTabMine => 'میری ڈائٹس';

  @override
  String get dietTitle => 'ڈائٹس';

  @override
  String get done => 'ہو گیا';

  @override
  String get editCalories => 'کیلوریز';

  @override
  String get editCarbs => 'کاربز (g)';

  @override
  String get editFat => 'چکنائی (g)';

  @override
  String get editFood => 'کھانا';

  @override
  String editMeasureSemantics(String measure, int grams) {
    return '$measure، $grams گرام';
  }

  @override
  String get editOptional => 'اختیاری';

  @override
  String get editProtein => 'پروٹین (g)';

  @override
  String get editRescaleNote => 'وزن بدلنے سے نیچے کے اعداد بھی بدل جاتے ہیں۔';

  @override
  String get editSubtitle =>
      'اسکین نے جو غلط لکھا اسے بدل دیں۔ آپ کی ترمیم کے بعد یہاں کچھ بھی اندازہ نہیں رہتا۔';

  @override
  String get editTitle => 'یہ آئٹم درست کریں';

  @override
  String get editWeight => 'وزن (g)';

  @override
  String get favoritesEmptyBody =>
      'اپنی پسندیدہ چیزوں تک فوری رسائی سے درج کرنا اور بھی تیز ہو جاتا ہے۔';

  @override
  String get favoritesEmptyTitle => 'ابھی کوئی پسندیدہ نہیں۔';

  @override
  String get favoritesTitle => 'پسندیدہ';

  @override
  String get healthChecking => 'جانچ ہو رہی ہے…';

  @override
  String healthCorrections(String store) {
    return 'درستیاں بھی ساتھ جاتی ہیں۔ یہاں کوئی مقدار درست کریں تو $store میں عدد بدل دیا جاتا ہے، اس میں جمع نہیں ہوتا۔ یہاں کوئی کھانا ہٹائیں تو وہ $store سے بھی ہٹ جاتا ہے۔';
  }

  @override
  String get healthGetConnect => 'Health Connect حاصل کریں';

  @override
  String healthGlucoseBody(String store) {
    return 'اگر کوئی CGM یا میٹر ایپ $store میں لکھتی ہے تو ہر کھانا آپ کا گلوکوز اس سے ذرا پہلے اور اس کے بعد تین گھنٹوں میں سب سے زیادہ دکھاتا ہے۔ آپ کے فون پر پڑھا جاتا ہے، کبھی اپ لوڈ نہیں ہوتا۔ یہ طبی مشورہ نہیں ہے۔';
  }

  @override
  String healthGlucoseDenied(String store) {
    return 'Carbsai کو گلوکوز پڑھنے کی اجازت نہیں ملی۔ آپ یہ $store ایپ میں تبدیل کر سکتے ہیں۔';
  }

  @override
  String get healthGlucoseToggle => 'کھانے کے بعد گلوکوز';

  @override
  String get healthNeedsUpdate => 'اس فون پر Health Connect پرانا ہو چکا ہے۔';

  @override
  String get healthNotInstalled =>
      'اس فون پر ابھی Health Connect نہیں ہے۔ یہ Google کی مفت ایپ ہے، اور Android صحت کا ڈیٹا اسی میں رکھتا ہے۔';

  @override
  String healthOffBody(String store) {
    return 'کچھ نیا نہیں لکھا جاتا۔ جو پہلے سے $store میں ہے وہ وہیں رہتا ہے — یہ آپ کا ڈیٹا ہے، آپ کی ہیلتھ ایپ میں، اور یہ ایپ اسے حذف نہیں کر سکتی۔ اسے خود $store میں ہٹائیں، جہاں آپ ٹھیک ٹھیک دیکھ سکتے ہیں کہ کیا ہٹ رہا ہے۔';
  }

  @override
  String get healthOffHeading => 'اسے بند کرنا';

  @override
  String healthPermissionDenied(String store) {
    return 'Carbsai کو $store میں لکھنے کی اجازت نہیں ملی۔ آپ یہ $store ایپ میں تبدیل کر سکتے ہیں۔';
  }

  @override
  String get healthReadsNothing =>
      'Carbsai آپ کے ہیلتھ ڈیٹا سے کچھ نہیں پڑھتا جب تک آپ کھانے کے بعد گلوکوز آن نہ کریں، اور تب بھی صرف خون میں گلوکوز۔ یہاں لکھا یا پڑھا گیا کچھ بھی آپ کے فون سے باہر نہیں جاتا۔';

  @override
  String get healthStatusOff => 'بند۔ آپ کی ڈائری Carbsai میں ہی رہتی ہے۔';

  @override
  String healthStatusOn(String store) {
    return 'آپ کی ڈائری $store میں کاپی ہو رہی ہے۔';
  }

  @override
  String get healthUnsupported =>
      'اس ڈیوائس پر لکھنے کے لیے کوئی ہیلتھ اسٹور نہیں ہے۔';

  @override
  String get healthUpdateConnect => 'Health Connect اپ ڈیٹ کریں';

  @override
  String get healthWatchAppsAndroid =>
      'Samsung Health، Fitbit، Zepp اور Wear OS کے دوسرے ٹریکرز';

  @override
  String get healthWatchAppsIos =>
      'Apple Watch کی وہ ایپس اور کمپلیکیشنز جو Health پڑھتی ہیں';

  @override
  String healthWatchBody(String store, String apps) {
    return 'گھڑیاں Carbsai کے بجائے $store سے پڑھتی ہیں، اس لیے آپ جو بھی پہنیں وہ ڈیٹا وہیں سے لیتی ہے: $apps۔ Carbsai کی اپنی کوئی واچ ایپ ابھی نہیں ہے۔';
  }

  @override
  String get healthWatchHeading => 'گھڑی پر دیکھنا';

  @override
  String get healthWhatBody =>
      'آپ کا درج کیا ہوا ہر کھانا، اس کی کیلوریز، کاربز، پروٹین، چکنائی، فائبر اور چینی کے ساتھ۔ پانی، آپ کا وزن، اور ہاتھ سے درج کی گئی ہر ورزش۔ اس کے علاوہ کچھ نہیں — نہ آپ کی تصاویر، نہ آپ کے پلان، نہ وہ جو آپ نے کوئز میں لکھا۔';

  @override
  String get healthWhatHeading => 'کیا لکھا جاتا ہے';

  @override
  String healthWriteTo(String store) {
    return '$store میں لکھیں';
  }

  @override
  String get homeCalories => 'کیلوریز';

  @override
  String get homeCaloriesLeft => 'باقی';

  @override
  String get homeCaloriesOver => 'زیادہ';

  @override
  String get homeCameraNotReady =>
      'کیمرہ ابھی تیار نہیں۔ تھوڑی دیر میں دوبارہ کوشش کریں۔';

  @override
  String get homeCarbs => 'کاربز';

  @override
  String get homeCountCalories => 'اپنی روزانہ کیلوریز گنیں';

  @override
  String get homeDayFri => 'جمعہ';

  @override
  String get homeDayMon => 'پیر';

  @override
  String get homeDaySat => 'ہفتہ';

  @override
  String get homeDaySun => 'اتوار';

  @override
  String get homeDayThu => 'جمعرات';

  @override
  String get homeDayTue => 'منگل';

  @override
  String get homeDayWed => 'بدھ';

  @override
  String get homeDeleteAccountFailed =>
      'آپ کا اکاؤنٹ حذف نہیں ہو سکا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get homeDietPlan => 'ڈائٹ پلان';

  @override
  String get homeFat => 'چکنائی';

  @override
  String get homeFibre => 'فائبر';

  @override
  String get homeGoPremium => 'پریمیم لیں';

  @override
  String get homeGoodAfternoon => 'سہ پہر بخیر';

  @override
  String get homeGoodEvening => 'شام بخیر';

  @override
  String get homeGoodMorning => 'صبح بخیر';

  @override
  String homeLoggedMeal(String name) {
    return 'درج ہو گیا: $name۔';
  }

  @override
  String get homeMealsEmpty =>
      'ابھی کچھ درج نہیں ہوا۔ کھانا شامل کرنے کے لیے اسکین بٹن دبائیں۔';

  @override
  String get homeNothingToRepeat =>
      'دہرانے کے لیے ابھی کچھ نہیں۔ اس بار تصویر لے لیں۔';

  @override
  String homeNotificationUnread(String text) {
    return 'نہ پڑھی گئی۔ $text';
  }

  @override
  String get homeNotifications => 'اطلاعات';

  @override
  String get homeNotificationsEmpty => 'ابھی کوئی اطلاع نہیں۔';

  @override
  String get homeNotificationsEmptyBody =>
      'آپ کی صحت مند عادتیں درست سمت میں ہیں، جاری رکھیں!';

  @override
  String get homeProtein => 'پروٹین';

  @override
  String homeRemoveMealBodyThatDay(String name) {
    return '$name اُس دن کے مجموعے سے نکال دیا جائے گا۔';
  }

  @override
  String homeRemoveMealBodyToday(String name) {
    return '$name آج کے مجموعے سے نکال دیا جائے گا۔';
  }

  @override
  String get homeRemoveMealKeep => 'رہنے دیں';

  @override
  String get homeRemoveMealRemove => 'ہٹائیں';

  @override
  String get homeRemoveMealTitle => 'یہ کھانا ہٹا دیں؟';

  @override
  String get homeRestoreActive => 'آپ کی سبسکرپشن دوبارہ فعال ہو گئی ہے۔';

  @override
  String get homeRestoreChecking => 'پچھلی خریداریاں تلاش کی جا رہی ہیں…';

  @override
  String get homeRestoreNone => 'اس اکاؤنٹ پر کوئی پچھلی خریداری نہیں ملی۔';

  @override
  String get homeRestoreUnreachable =>
      'اسٹور سے رابطہ نہیں ہو سکا۔ تھوڑی دیر میں دوبارہ کوشش کریں۔';

  @override
  String homeSavedToFavourites(String name) {
    return '$name پسندیدہ میں محفوظ ہو گیا۔';
  }

  @override
  String homeStreak(int count) {
    return '$count دن کا تسلسل';
  }

  @override
  String get homeToday => 'آج';

  @override
  String homeUnreadSpoken(String label, int count) {
    return '$label، $count نہ پڑھی گئیں';
  }

  @override
  String get homeYesterday => 'کل';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNote =>
      'ڈیٹا بیس اور AI سے آنے والے کھانوں کے نام انگریزی میں ہی رہیں گے۔';

  @override
  String get languageSetting => 'زبان';

  @override
  String get languageSystem => 'فون کی زبان';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get mealLogAgain => 'دوبارہ درج کریں';

  @override
  String get mealLogFailed => 'یہ درج نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get mealSaveFailed => 'یہ محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get mealSlotBreakfast => 'ناشتہ';

  @override
  String get mealSlotDinner => 'رات کا کھانا';

  @override
  String get mealSlotLunch => 'دوپہر کا کھانا';

  @override
  String get mealSlotSnack => 'ہلکا پھلکا';

  @override
  String get moreDelete => 'حذف کریں';

  @override
  String get moreDeleteAccount => 'اکاؤنٹ حذف کریں';

  @override
  String get moreDeleteBody =>
      'اپنا ڈیٹا مستقل طور پر ہٹائیں اور اپنا Carbs AI اکاؤنٹ بند کریں۔';

  @override
  String get moreDeleteTitle => 'کیا آپ واقعی \nاکاؤنٹ حذف کرنا چاہتے ہیں؟';

  @override
  String get moreEmailSupport => 'سپورٹ کو ای میل کریں';

  @override
  String get moreHelp => 'مدد';

  @override
  String get morePrivacy => 'پرائیویسی پالیسی';

  @override
  String get moreTerms => 'شرائط و ضوابط';

  @override
  String moreWriteTo(String email) {
    return '$email پر لکھیں';
  }

  @override
  String get navAnalysis => 'تجزیہ';

  @override
  String get navDiets => 'ڈائٹ پلانز';

  @override
  String get navHome => 'ہوم';

  @override
  String get navScan => 'کھانا اسکین کریں';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get notifBreakfast => 'ناشتہ';

  @override
  String get notifDinner => 'رات کا کھانا';

  @override
  String get notifFriday => 'جمعہ';

  @override
  String get notifGoalMilestones => 'ہدف کے سنگ میل کی اطلاعات';

  @override
  String get notifLunch => 'دوپہر کا کھانا';

  @override
  String get notifMealReminders => 'کھانے کی یاد دہانیاں';

  @override
  String get notifMonday => 'پیر';

  @override
  String get notifOff => 'بند';

  @override
  String notifPickHelp(String meal) {
    return '$meal کی یاد دلائیں';
  }

  @override
  String get notifPlanSuggestions => 'نئے پلان کی تجاویز';

  @override
  String get notifProgressSummary => 'پیش رفت کا خلاصہ';

  @override
  String get notifRamadan => 'رمضان';

  @override
  String notifRamadanOff(String city) {
    return 'کھانے کی یاد دہانیوں کی جگہ سحری اور افطار، $city کے سورج کے اوقات کے مطابق۔';
  }

  @override
  String notifRamadanOn(String city) {
    return '$city کے لیے سحری فجر سے ایک گھنٹہ پہلے اور افطار غروبِ آفتاب کے بعد۔ روزے کے دوران پانی کی یاد دہانیاں نہیں۔ عید پر اسے بند کر دیں۔';
  }

  @override
  String get notifRamadanUnavailable => 'اس ٹائم زون میں ابھی دستیاب نہیں۔';

  @override
  String get notifSaturday => 'ہفتہ';

  @override
  String get notifSendTest => 'آزمائشی یاد دہانی بھیجیں';

  @override
  String notifSlotReminder(String meal) {
    return '$meal کی یاد دہانی';
  }

  @override
  String get notifSnack => 'ہلکا پھلکا';

  @override
  String get notifSourceChosen => 'یہ آپ نے طے کیا';

  @override
  String get notifSourceObserved => 'آپ کے عام کھانے کے وقت سے';

  @override
  String notifSourceSuggested(String region) {
    return '$region کے لیے تجویز کردہ';
  }

  @override
  String get notifSunday => 'اتوار';

  @override
  String get notifTestNoPermission =>
      'Android نے Carbs AI کی اطلاعات روک رکھی ہیں۔ انہیں سسٹم کی ترتیبات میں آن کریں، پھر دوبارہ کوشش کریں۔';

  @override
  String get notifTestSent => 'بھیج دی گئی — اپنی اطلاعات دیکھیں۔';

  @override
  String get notifTestUnavailable =>
      'اس ڈیوائس پر یاد دہانیاں شروع نہیں ہو سکیں۔';

  @override
  String get notifThursday => 'جمعرات';

  @override
  String get notifTimesIntro =>
      'یاد دہانیاں آپ کے عام طور پر کھانے کے تھوڑی دیر بعد آتی ہیں۔ وقت بدلنے کے لیے اس پر ٹیپ کریں — ورنہ آپ کی ڈائری اسے طے کرتی ہے۔';

  @override
  String get notifTuesday => 'منگل';

  @override
  String get notifUseDiaryTimes => 'میری ڈائری کے اوقات استعمال کریں';

  @override
  String get notifVoiceDeadpan => 'خشک مزاح';

  @override
  String get notifVoiceDeadpanBody => 'ایواکاڈو کی طرف سے خشک مزاح۔';

  @override
  String get notifVoiceGentle => 'نرم';

  @override
  String get notifVoiceGentleBody => 'دوستانہ اور مختصر۔';

  @override
  String get notifVoiceMinimal => 'مختصر';

  @override
  String get notifVoiceMinimalBody => 'صرف ضروری بات۔';

  @override
  String get notifVoiceTitle => 'اطلاعات کا انداز';

  @override
  String get notifWater => 'پانی کی یاد دہانیاں';

  @override
  String get notifWaterBody =>
      'آپ کے کھانے کے عام اوقات میں پھیلی ہوئی، کبھی ایک گھنٹے سے کم وقفے پر نہیں۔';

  @override
  String notifWaterChip(int count) {
    return 'روزانہ پانی کی $count یاد دہانیاں';
  }

  @override
  String get notifWaterPerDay => 'روزانہ';

  @override
  String get notifWednesday => 'بدھ';

  @override
  String get notifWeighIn => 'ہفتہ وار وزن';

  @override
  String get notifWeighInBody =>
      'ہوم پر رجحان ہفتے میں ایک ریڈنگ سے بنتا ہے — روزانہ وزن اتنا بدلتا ہے کہ اس کا کوئی مطلب نہیں نکلتا۔';

  @override
  String get onboardingDemoEstimatedTotal => 'اندازاً کل';

  @override
  String get onboardingDemoExampleMeal => 'نمونے کا کھانا';

  @override
  String get onboardingDemoStep1Body =>
      'یا الفاظ میں بتائیں۔ دونوں طریقے چلتے ہیں۔';

  @override
  String get onboardingDemoStep1Title => 'اپنی پلیٹ کی تصویر لیں';

  @override
  String get onboardingDemoStep2Body =>
      'یہ ہر کھانا پہچان کر مقدار کا اندازہ لگاتا ہے۔';

  @override
  String get onboardingDemoStep2Title => 'CarbsAI اسے پڑھتا ہے';

  @override
  String get onboardingDemoStep3Body => 'ہر کھانے کی کیلوریز اور میکروز۔';

  @override
  String get onboardingDemoStep3Title => 'ہر چیز، اپنے اعداد کے ساتھ';

  @override
  String get onboardingDemoStep4Body => 'اندازہ درست کرنا ہمیشہ مفت ہے۔';

  @override
  String get onboardingDemoStep4Title => 'غلط ہے؟ ایک ٹیپ میں درست کریں';

  @override
  String get onboardingGetStarted => 'شروع کریں';

  @override
  String get onboardingGetStartedTwoLine => 'شروع\nکریں';

  @override
  String get onboardingNext => 'اگلا';

  @override
  String get onboardingPage1Body =>
      'اپنے کھانوں پر نظر رکھیں، غذائی اجزاء جانیں، اور AI کی مدد سے صحت کے اہداف حاصل کریں۔';

  @override
  String get onboardingPage1Title => 'آپ کا سمارٹ غذائی ساتھی';

  @override
  String get onboardingPage2Body =>
      'کیلوریز، میکروز، پانی اور ورزش درج کریں —\nسب ایک ہی جگہ۔';

  @override
  String get onboardingPage2Title => 'ہر اہم چیز کا حساب رکھیں';

  @override
  String get onboardingPage3Body =>
      'ہم صحت بخش کھانے چننے اور مزیدار، غذائیت بھرے کھانوں کا لطف لینے میں آپ کی مدد کرتے ہیں۔';

  @override
  String get onboardingPage3Title => 'آپ کا صحت کا سفر\nیہیں سے شروع';

  @override
  String get onboardingSplashEating => 'کھانا';

  @override
  String get onboardingSplashHealthy => 'صحت مند';

  @override
  String get onboardingSplashMadeEasy => 'اب آسان!';

  @override
  String get premiumAnnual => 'سالانہ';

  @override
  String get premiumAnnualPlan => 'سالانہ پلان';

  @override
  String get premiumCongrats => 'مبارک ہو!';

  @override
  String premiumCongratsBody(String plan) {
    return '$plan پریمیم پلان پر اپ گریڈ کرنے کی مبارکباد! اپنی نئی سہولیات سے لطف اٹھائیں۔';
  }

  @override
  String get premiumExplore => 'پریمیم پلان دیکھیں';

  @override
  String get premiumFeatureLogging => 'تصویر، بارکوڈ اور تحریر سے اندراج';

  @override
  String get premiumFeatureMacros => 'میکروز اور فائبر کی مکمل تفصیل';

  @override
  String get premiumFeatureScans => 'ماہانہ 300 AI میل اسکین';

  @override
  String get premiumFeatureTaste => 'آپ کے ذائقے کے مطابق کھانوں کے پلان';

  @override
  String get premiumFeatureTwoMonths => 'ماہانہ کے مقابلے میں دو ماہ مفت';

  @override
  String get premiumGoWith => 'پریمیم اپنائیں';

  @override
  String get premiumHeroBody => 'بہتر ٹریکنگ۔ گہری بصیرت۔ حقیقی نتائج۔';

  @override
  String get premiumHeroTitle => 'غذائیت کو اگلے درجے پر لے جائیں';

  @override
  String get premiumMonthly => 'ماہانہ';

  @override
  String get premiumMonthlyPlan => 'ماہانہ پلان';

  @override
  String get premiumOfferBody => 'AI ٹولز کے ساتھ بہتر غذائیت حاصل کریں۔';

  @override
  String get premiumOfferHeadline => 'سب کچھ، بغیر کسی حد کے';

  @override
  String get premiumOneTimeOffer => 'ایک بار کی پیشکش';

  @override
  String get premiumPerMonth => '/ماہ';

  @override
  String get premiumPerYear => '/سال';

  @override
  String get premiumPrivacy => 'پرائیویسی';

  @override
  String premiumRenewal(String price, String period) {
    return '$price $period، منسوخ کرنے تک خود بخود تجدید ہوتی رہے گی۔ اپنے اسٹور اکاؤنٹ میں کسی بھی وقت منسوخ کریں۔';
  }

  @override
  String get premiumRestore => 'خریداری بحال کریں';

  @override
  String premiumSubscribe(String price, String period) {
    return 'سبسکرائب کریں · $price $period';
  }

  @override
  String get premiumTerms => 'شرائط';

  @override
  String get premiumTitle => 'پریمیم';

  @override
  String get premiumUpgrade => 'پریمیم پر اپ گریڈ کریں';

  @override
  String get profileDob => 'تاریخ پیدائش';

  @override
  String get profileDobHelp => 'تاریخ پیدائش';

  @override
  String get profileEmail => 'ای میل';

  @override
  String get profileErrAge =>
      'Carbs AI استعمال کرنے کے لیے آپ کی عمر کم از کم 13 سال ہونی چاہیے۔';

  @override
  String get profileErrDob => 'تاریخ پیدائش چیک کریں۔';

  @override
  String get profileErrHeightCm => 'قد 80 اور 250 cm کے درمیان ہونا چاہیے۔';

  @override
  String get profileErrHeightIn => 'قد 32 اور 98 in کے درمیان ہونا چاہیے۔';

  @override
  String get profileErrHeightNumber => 'قد ایک عدد ہونا چاہیے۔';

  @override
  String get profileErrName => 'اپنا نام درج کریں۔';

  @override
  String get profileErrWeightKg => 'وزن 25 اور 350 kg کے درمیان ہونا چاہیے۔';

  @override
  String get profileErrWeightLb => 'وزن 55 اور 770 lb کے درمیان ہونا چاہیے۔';

  @override
  String get profileErrWeightNumber => 'وزن ایک عدد ہونا چاہیے۔';

  @override
  String get profileFemale => 'خاتون';

  @override
  String get profileGender => 'جنس';

  @override
  String get profileGoalNotSet => 'ابھی طے نہیں — چند سوالوں کے جواب دیں';

  @override
  String profileGoalSemantics(String detail) {
    return 'ہدف اور اہداف، $detail';
  }

  @override
  String get profileGoalTargets => 'ہدف اور اہداف';

  @override
  String profileHeight(String unit) {
    return 'قد ($unit)';
  }

  @override
  String get profileMale => 'مرد';

  @override
  String get profileName => 'نام';

  @override
  String get profileNameHint => 'پورا نام';

  @override
  String get profileOther => 'دیگر';

  @override
  String get profilePreferNotToSay => 'بتانا نہیں چاہتے';

  @override
  String get profileSaveFailed => 'یہ محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get profileTapToChoose => 'منتخب کرنے کے لیے ٹیپ کریں';

  @override
  String get profileTitle => 'میری پروفائل';

  @override
  String profileWeight(String unit) {
    return 'وزن ($unit)';
  }

  @override
  String get quizActivityAthlete => 'انتہائی متحرک';

  @override
  String get quizActivityAthleteDetail =>
      'روزانہ سخت ورزش، یا جسمانی مشقت والا کام';

  @override
  String get quizActivityLight => 'تھوڑا متحرک';

  @override
  String get quizActivityLightDetail => 'ہفتے میں 1 سے 3 دن ورزش';

  @override
  String get quizActivityModerate => 'درمیانہ متحرک';

  @override
  String get quizActivityModerateDetail => 'ہفتے میں 3 سے 5 دن ورزش';

  @override
  String get quizActivitySedentary => 'زیادہ متحرک نہیں';

  @override
  String get quizActivitySedentaryDetail => 'دفتری کام، ورزش کم یا بالکل نہیں';

  @override
  String get quizActivityVery => 'بہت متحرک';

  @override
  String get quizActivityVeryDetail => 'ہفتے میں 6 سے 7 دن ورزش';

  @override
  String get quizCaloriesADay => 'کیلوریز روزانہ';

  @override
  String get quizDietAnything => 'کوئی پابندی نہیں';

  @override
  String get quizDietKeto => 'کیٹو';

  @override
  String get quizDietLowCarb => 'کم کاربز';

  @override
  String get quizDietMediterranean => 'بحیرہ روم طرز';

  @override
  String get quizDietVegan => 'ویگن';

  @override
  String get quizDietVegetarian => 'سبزی خور';

  @override
  String get quizDisclaimer => 'یہ ایک اندازہ ہے، طبی مشورہ نہیں۔';

  @override
  String get quizGenderAverage => 'ہم اوسط استعمال کرتے ہیں';

  @override
  String get quizGenderFemale => 'خاتون';

  @override
  String get quizGenderMale => 'مرد';

  @override
  String get quizGenderUnspecified => 'بتانا نہیں چاہتے';

  @override
  String quizGoalFloor(String floor) {
    return 'ہم $floor kg سے کم ہدف نہیں رکھیں گے — آپ کے قد کے لیے یہ صحت مند حد کا نچلا سرا ہے۔';
  }

  @override
  String get quizGoalGain => 'وزن بڑھائیں';

  @override
  String get quizGoalLose => 'وزن کم کریں';

  @override
  String get quizGoalMaintain => 'وزن برقرار رکھیں';

  @override
  String get quizLetsGo => 'چلیں شروع کریں';

  @override
  String get quizMacroCarbs => 'کاربز';

  @override
  String get quizMacroFat => 'چکنائی';

  @override
  String get quizMacroProtein => 'پروٹین';

  @override
  String get quizMotivationHealthier => 'صحت مند کھائیں';

  @override
  String get quizMotivationHealthierDetail => 'بہتر کھانا، کم نہیں';

  @override
  String get quizMotivationLose => 'وزن کم کریں';

  @override
  String get quizMotivationLoseDetail => 'کم کریں اور کم ہی رکھیں';

  @override
  String get quizMotivationMuscle => 'پٹھے بنائیں';

  @override
  String get quizMotivationMuscleDetail => 'سخت ورزش کے لیے پورا کھائیں';

  @override
  String get quizMotivationUnderstand => 'اپنا کھانا سمجھیں';

  @override
  String get quizMotivationUnderstandDetail => 'دیکھیں پلیٹ میں اصل میں کیا ہے';

  @override
  String get quizObstacleConsistency => 'باقاعدگی برقرار رکھنا';

  @override
  String get quizObstacleEatingOut => 'باہر کھانا اور ٹیک اوے';

  @override
  String get quizObstaclePortions => 'مقدار کا اندازہ لگانا';

  @override
  String get quizObstacleSnacking => 'کھانوں کے درمیان اسنیکس';

  @override
  String quizOnTrack(String weight, String date) {
    return '$date تک $weight kg کی راہ پر۔';
  }

  @override
  String get quizPerWeek => 'فی ہفتہ';

  @override
  String get quizRecommended => 'تجویز کردہ';

  @override
  String get quizRemindNo => 'نہیں، شکریہ';

  @override
  String get quizRemindNoDetail => 'آپ اسے بعد میں آن کر سکتے ہیں';

  @override
  String get quizRemindYes => 'ہاں، یاد دلائیں';

  @override
  String get quizRemindYesDetail => 'آپ کے کھانے کے اوقات کے قریب';

  @override
  String get quizSoFar => 'اب تک ';

  @override
  String get quizStageAtRest => 'آرام میں خرچ';

  @override
  String get quizStageBurn => 'آپ کا خرچ معلوم کر رہے ہیں';

  @override
  String get quizStageDailyTarget => 'آپ کا روزانہ ہدف';

  @override
  String get quizStageMacroSplit => 'پروٹین · کاربز · چکنائی';

  @override
  String get quizStageMacros => 'میکروز تقسیم کر رہے ہیں';

  @override
  String get quizStageReading => 'آپ کے جوابات پڑھ رہے ہیں';

  @override
  String get quizStageTarget => 'آپ کا ہدف طے کر رہے ہیں';

  @override
  String get quizStageWithMovement => 'آپ کی حرکت کے ساتھ';

  @override
  String get quizSubtitleActivity =>
      'پُرامید نہیں، سچا جواب دیں — اسی سے آپ کا پورا ہدف طے ہوتا ہے۔';

  @override
  String get quizSubtitleAge =>
      'عمر کے ساتھ توانائی کی ضرورت آہستہ آہستہ کم ہوتی ہے۔';

  @override
  String get quizSubtitleBuilding =>
      'حساب لگا رہے ہیں کہ آپ کتنا خرچ کرتے ہیں اور کیا کھائیں۔';

  @override
  String get quizSubtitleDiet =>
      'ہم وہ پلان پہلے دکھائیں گے جو آپ کے کھانے کے انداز سے میل کھائے۔';

  @override
  String get quizSubtitleGender =>
      'ہر جسم توانائی الگ طرح خرچ کرتا ہے، اس لیے اس سے عدد بدلتا ہے۔';

  @override
  String get quizSubtitleGoal =>
      'اس سے طے ہوتا ہے کہ ہدف آپ کے خرچ سے زیادہ ہو یا کم۔';

  @override
  String get quizSubtitleGoalMinor =>
      '18 سال سے کم عمر میں ہدف وہی ہے جو بڑھتے جسم کو چاہیے۔ ہم کھانا دکھاتے ہیں، کم نہیں کرواتے۔';

  @override
  String get quizSubtitleGoalWeight =>
      'تیز رفتار کے مقابلے میں مستقل رفتار نبھانا آسان ہے۔';

  @override
  String get quizSubtitleHeight =>
      'صرف آپ کی روزانہ توانائی کا حساب لگانے کے لیے۔';

  @override
  String get quizSubtitleMeals =>
      'صرف یاد دہانیوں کا وقفہ طے کرنے کے لیے، روک ٹوک کے لیے نہیں۔';

  @override
  String get quizSubtitleMotivation =>
      'تاکہ ہمارا پلان وہی دے جس کے لیے آپ واقعی آئے ہیں۔';

  @override
  String get quizSubtitleObstacle =>
      'ہر کسی کی کوئی مشکل ہوتی ہے۔ آپ کی مشکل سے ہمارا مشورہ طے ہوگا۔';

  @override
  String get quizSubtitlePlan => 'آپ کے قد، وزن، عمر اور حرکت کی بنیاد پر۔';

  @override
  String get quizSubtitleReminders =>
      'کھانے کے اوقات کے قریب ایک ہلکی سی یاد دہانی۔ بند رکھنا بھی ٹھیک ہے۔';

  @override
  String get quizSubtitleWeight =>
      'آپ اسے کبھی بھی اپنی پروفائل میں بدل سکتے ہیں۔';

  @override
  String get quizTipConsistency =>
      'دو کھانے درج کرنے سے تسلسل قائم رہتا ہے۔ ایک چھوٹ جائے تو ختم نہیں ہوتا۔';

  @override
  String get quizTipDefault => 'شروع کرنے کے لیے کوئی کھانا اسکین کریں۔';

  @override
  String get quizTipEatingOut =>
      'تصویر نہیں؟ کھانا الفاظ میں بتائیں — نتیجہ وہی، کیمرے کے بغیر۔';

  @override
  String get quizTipPortions =>
      'اسکین پر مقدار کے بٹن استعمال کریں۔ درست کیا ہوا اندازہ بغیر دیکھے مانے گئے اندازے سے بہتر ہے۔';

  @override
  String get quizTipSnacking =>
      'اسنیک کھانے سے پہلے درج کریں — یہی سب سے زیادہ بھولا جاتا ہے۔';

  @override
  String get quizTitleActivity => 'آپ کتنے متحرک ہیں؟';

  @override
  String get quizTitleAge => 'آپ کی عمر کیا ہے؟';

  @override
  String get quizTitleBuilding => 'آپ کا پلان تیار ہو رہا ہے';

  @override
  String get quizTitleDiet => 'آپ کیسا کھاتے ہیں؟';

  @override
  String get quizTitleGender => 'اپنے بارے میں بتائیں';

  @override
  String get quizTitleGoal => 'آپ کا ہدف کیا ہے؟';

  @override
  String get quizTitleGoalWeight => 'آپ کہاں تک پہنچنا چاہتے ہیں؟';

  @override
  String get quizTitleHeight => 'آپ کا قد کتنا ہے؟';

  @override
  String get quizTitleMeals => 'دن میں کتنے کھانے؟';

  @override
  String get quizTitleMotivation => 'آپ یہاں کیوں آئے ہیں؟';

  @override
  String get quizTitleObstacle => 'آپ کو کیا مشکل لگتا ہے؟';

  @override
  String get quizTitlePlan => 'آپ کا روزانہ پلان';

  @override
  String get quizTitleReminders => 'یاد دہانی چاہیے؟';

  @override
  String get quizTitleWeight => 'آپ کا وزن کتنا ہے؟';

  @override
  String get quizUnitGoalKg => 'kg ہدف';

  @override
  String get quizUnitPerDay => 'روزانہ';

  @override
  String get quizUnitYears => 'سال';

  @override
  String get quizUnitsToImperial => 'فٹ اور پاؤنڈ استعمال کریں';

  @override
  String get quizUnitsToMetric => 'سینٹی میٹر اور کلوگرام استعمال کریں';

  @override
  String get recapBody =>
      'صرف آپ کی تصاویر — آپ نے کیا کھایا اس کے بارے میں کوئی نمبر نہیں۔ شیئر کریں، یا اپنے پاس رکھیں۔';

  @override
  String recapCardCounts(int plates, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دنوں میں $plates پلیٹیں',
      one: '1 دن میں $plates پلیٹیں',
    );
    return '$_temp0';
  }

  @override
  String recapCardTitle(String month) {
    return '$month، ایک پلیٹ پر';
  }

  @override
  String recapEmptyBody(int minimum, String month) {
    return '$month میں کم از کم $minimum کھانوں کی تصویر لیں اور آپ کا ریکیپ یہاں نظر آئے گا۔';
  }

  @override
  String get recapEmptyTitle => 'ابھی کافی پلیٹیں نہیں ہیں';

  @override
  String recapEntryBody(String month) {
    return 'آپ کا $month، ایک پلیٹ پر — شیئر کرنے کے لیے ایک کارڈ۔';
  }

  @override
  String recapEntrySemantics(String month) {
    return 'پلیٹ ریکیپ۔ آپ کا $month، ایک پلیٹ پر۔';
  }

  @override
  String recapHeadline(String month) {
    return 'آپ کا $month، ایک پلیٹ پر';
  }

  @override
  String get recapShare => 'شیئر کریں';

  @override
  String get recapShareFailed => 'یہ شیئر نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String recapShareText(String month) {
    return 'میرا $month، ایک پلیٹ پر۔ Carbs AI کے ساتھ درج کیا گیا۔';
  }

  @override
  String get recapTagline => 'تصویر لیں۔ درج کریں۔ ہو گیا۔';

  @override
  String get recapTitle => 'پلیٹ ریکیپ';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get scanAddPhoto => 'تصویر شامل کریں';

  @override
  String get scanCameraStarting => 'کیمرہ ابھی شروع ہو رہا ہے…';

  @override
  String get scanCaptureFailed => 'تصویر نہیں لی جا سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get scanDescribeIt => 'بیان کریں';

  @override
  String get scanDisclosureAgree => 'سمجھ گیا';

  @override
  String get scanDisclosureBody =>
      'آپ کی پلیٹ میں کیا ہے یہ جاننے کے لیے آپ کی لی گئی تصویر — یا آپ کی لکھی ہوئی تفصیل — ہمارے AI فراہم کنندہ OpenRouter کو بھیجی جاتی ہے، جو اسے OpenAI تک پہنچاتا ہے۔ جب آپ کھانے کا پلان بناتے ہیں تو آپ کے اہداف اور جوابات کے ساتھ بھی یہی ہوتا ہے۔';

  @override
  String get scanDisclosureNotNow => 'ابھی نہیں';

  @override
  String get scanDisclosurePrivacy =>
      'آپ کا نام، ای میل اور اکاؤنٹ کبھی اس کے ساتھ نہیں بھیجے جاتے۔ کوئی چیز AI ماڈلز کی تربیت کے لیے استعمال نہیں ہوتی۔ بارکوڈ، تلاش اور ہاتھ سے کھانا لکھنے سے AI فراہم کنندہ کو کچھ نہیں جاتا۔';

  @override
  String get scanDisclosureTitle => 'آپ کے پہلے اسکین سے پہلے';

  @override
  String get scanModeBarcode => 'AI بارکوڈ';

  @override
  String get scanModeCamera => 'AI کیمرہ';

  @override
  String get scanModeGallery => 'AI گیلری';

  @override
  String get scanNoteExampleFried => '2 چمچ تیل میں تلا ہوا';

  @override
  String get scanNoteExampleGhee => 'گھی میں پکا ہوا';

  @override
  String get scanNoteExampleHalf => 'جو نظر آ رہا ہے اس کا آدھا';

  @override
  String get scanNoteExampleNoSugar => 'چینی کے بغیر';

  @override
  String get scanNoteHint => 'گرل کیا ہوا، تیل کے بغیر…';

  @override
  String get scanNotePrompt => 'نوٹ شامل کریں — تیل، چٹنی، کیسے پکا';

  @override
  String get scanNoteSubtitle =>
      'تیل، مکھن اور چٹنی تصویر میں نظر نہیں آتے، اور اندازہ اکثر انہی میں غلط ہوتا ہے۔';

  @override
  String get scanNoteTitle => 'کیمرہ کیا نہیں دیکھ سکتا؟';

  @override
  String get scanPickFailed => 'یہ تصویر نہیں کھل سکی۔';

  @override
  String get scanReadFailed =>
      'ہم اسے پڑھ نہیں سکے۔ دوبارہ کوشش کریں، یا اپنا کھانا بیان کریں۔';

  @override
  String get scanResultAddOil => '+ تیل یا گھی';

  @override
  String get scanResultAddOilSemantics => 'ایک چمچ تیل یا گھی شامل کریں';

  @override
  String get scanResultAddToDiet => 'میری ڈائٹ میں شامل کریں';

  @override
  String get scanResultCalories => 'کیلوریز';

  @override
  String get scanResultCarbs => 'کاربز';

  @override
  String get scanResultCheckThis => 'اسے دیکھیں';

  @override
  String get scanResultEmptyBarcode => 'اس بارکوڈ کے لیے کچھ نہیں ملا';

  @override
  String get scanResultEmptyDescription => 'اس تفصیل میں کوئی کھانا نہیں ملا';

  @override
  String get scanResultEmptyHintBarcode =>
      'یہ پروڈکٹ ابھی ڈیٹا بیس میں نہیں ہے۔ اسے الفاظ میں بیان کریں، یا نام سے تلاش کریں۔';

  @override
  String get scanResultEmptyHintDescription =>
      'ہر کھانے کا نام اور اندازاً مقدار لکھیں، مثلاً \"دو انڈے اور ٹوسٹ کا ایک سلائس\"۔';

  @override
  String get scanResultEmptyHintPhoto =>
      'پلیٹ کو فریم میں زیادہ جگہ دے کر دوبارہ کوشش کریں، یا کھانا الفاظ میں بیان کریں۔';

  @override
  String get scanResultEmptyHintSearch =>
      'آسان نام آزمائیں، جیسے \"chicken breast\"۔';

  @override
  String get scanResultEmptyPhoto => 'اس تصویر میں کوئی کھانا نہیں ملا';

  @override
  String get scanResultEmptySearch => 'کوئی کھانا نہیں ملا';

  @override
  String get scanResultFat => 'چکنائی';

  @override
  String get scanResultFootnoteBarcode =>
      'پروڈکٹ لیبل سے — اگر کم کھایا تو مقدار بدل دیں۔';

  @override
  String get scanResultFootnoteEstimate =>
      'AI کا اندازہ — بہتر معلوم ہو تو مقدار بدل دیں۔';

  @override
  String get scanResultFootnoteSearch =>
      'USDA ڈیٹا بیس سے — مقدار کو اپنے کھانے کے مطابق کر لیں۔';

  @override
  String get scanResultGoPremium => 'پریمیم لیں';

  @override
  String scanResultOilAdded(int spoons) {
    return '$spoons چمچ شامل۔ مزید کے لیے دوبارہ ٹیپ کریں۔';
  }

  @override
  String get scanResultOilPrompt =>
      'تصویر سے زیادہ تیل میں پکا؟ 1 چمچ ≈ 120 کیلوریز';

  @override
  String get scanResultProtein => 'پروٹین';

  @override
  String scanResultScansAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اسکین شامل ہو گئے۔',
      one: '1 اسکین شامل ہو گیا۔',
    );
    return '$_temp0';
  }

  @override
  String get scanResultTitleBarcode => 'بارکوڈ';

  @override
  String get scanResultTitleDescribed => 'بیان کردہ';

  @override
  String get scanResultTitleFood => 'کھانا';

  @override
  String get scanResultTitleScan => 'اسکین';

  @override
  String scanResultWatchAd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'یا $count اسکین کے لیے اشتہار دیکھیں',
      one: 'یا 1 اسکین کے لیے اشتہار دیکھیں',
    );
    return '$_temp0';
  }

  @override
  String get scanSearchFoods => 'کھانے تلاش کریں';

  @override
  String get scanSourceFiles => 'فائلیں';

  @override
  String get scanSourceFilesDetail => 'ڈاؤن لوڈز، فولڈرز، SD کارڈ';

  @override
  String get scanSourcePhotos => 'تصاویر';

  @override
  String get scanSourcePhotosDetail => 'آپ کی گیلری';

  @override
  String get scanStageFinding => 'کھانے پہچانے جا رہے ہیں';

  @override
  String get scanStageNutrition => 'غذائیت کا حساب ہو رہا ہے';

  @override
  String get scanStagePortions => 'مقدار کا اندازہ لگایا جا رہا ہے';

  @override
  String get scanStagePreparing => 'آپ کی تصویر تیار ہو رہی ہے';

  @override
  String get scanTorchOff => 'فلیش لائٹ بند کریں';

  @override
  String get scanTorchOn => 'فلیش لائٹ آن کریں';

  @override
  String searchAddToDiet(int count) {
    return '$count میری ڈائٹ میں شامل کریں';
  }

  @override
  String searchAddedSummary(int count, String calories) {
    return '$count شامل · $calories';
  }

  @override
  String get searchDescribeInstead => 'اس کے بجائے بیان کریں';

  @override
  String get searchDescribeInsteadSemantics => 'اس کے بجائے یہ کھانا بیان کریں';

  @override
  String get searchDescribeNote =>
      'یہ ڈیٹا بیس پیک شدہ اور مغربی کھانوں میں سب سے بہتر ہیں۔ گھر کے پکے کھانے کے لیے اسے بیان کریں — یہ AI کے پاس جاتا ہے، جو اسے پہچانتا ہے۔';

  @override
  String get searchHint => 'کوئی کھانا یا برانڈ تلاش کریں';

  @override
  String searchNothingFound(String query) {
    return '“$query” کے لیے کچھ نہیں ملا۔';
  }

  @override
  String get searchRecentCaption =>
      'وہ کھانے جو آپ اکثر درج کرتے ہیں۔ دوبارہ شامل کرنے کے لیے ٹیپ کریں، یا کچھ اور تلاش کریں۔';

  @override
  String get searchSourceCaption =>
      'نتائج USDA FoodData Central سے آتے ہیں، جو لیبارٹری میں جانچا گیا حوالہ جاتی ڈیٹا بیس ہے۔ پیک شدہ چیزیں بارکوڈ سے آسانی سے ملتی ہیں۔';

  @override
  String get searchSuggestionsHeading => 'ان میں سے کوئی آزمائیں';

  @override
  String searchTermSemantics(String term) {
    return '$term تلاش کریں';
  }

  @override
  String get searchTitle => 'کھانے تلاش کریں';

  @override
  String get settingsAccessUntil => 'رسائی تک';

  @override
  String settingsBillingActive(String store) {
    return 'بلنگ $store کرتا ہے۔ اپنا پلان وہیں کسی بھی وقت منسوخ یا تبدیل کریں — جس مدت کی ادائیگی کی ہے اس کے آخر تک پریمیم آپ کے پاس رہے گا۔';
  }

  @override
  String get settingsBillingFree =>
      'مزید اسکین، مکمل غذائی تجزیہ اور پریمیم ڈائٹ پلان کے لیے اپ گریڈ کریں۔';

  @override
  String get settingsBillingQuestion => 'بلنگ کے بارے میں سوال؟ ';

  @override
  String get settingsChangePassword => 'پاس ورڈ تبدیل کریں';

  @override
  String get settingsConfirmPassword => 'پاس ورڈ کی تصدیق';

  @override
  String get settingsConfirmPasswordHint => 'نئے پاس ورڈ کی تصدیق کریں';

  @override
  String get settingsCurrentPassword => 'موجودہ پاس ورڈ';

  @override
  String get settingsCurrentPasswordHint => 'موجودہ پاس ورڈ درج کریں';

  @override
  String get settingsEmailUs => 'ہمیں ای میل کریں';

  @override
  String get settingsErrConfirmPassword => 'اپنے نئے پاس ورڈ کی تصدیق کریں';

  @override
  String get settingsErrCurrentPassword => 'اپنا موجودہ پاس ورڈ درج کریں';

  @override
  String get settingsErrNewPassword => 'نیا پاس ورڈ درج کریں';

  @override
  String get settingsErrPasswordMismatch => 'پاس ورڈ آپس میں نہیں ملتے';

  @override
  String get settingsFavorite => 'پسندیدہ';

  @override
  String get settingsFree => 'مفت';

  @override
  String get settingsGoBack => 'واپس جائیں';

  @override
  String get settingsLogOut => 'لاگ آؤٹ';

  @override
  String get settingsLogOutBody =>
      'لاگ آؤٹ کرنے سے دوبارہ لاگ ان کرنے تک آپ کی ذاتی ٹریکنگ اور محفوظ ڈیٹا تک رسائی ختم ہو جائے گی۔';

  @override
  String get settingsLogOutTitle => 'کیا آپ واقعی \nلاگ آؤٹ کرنا چاہتے ہیں؟';

  @override
  String settingsManageIn(String store) {
    return '$store میں منظم کریں';
  }

  @override
  String get settingsManageOrCancel => 'منظم یا منسوخ کریں';

  @override
  String settingsManageToast(String store) {
    return '$store کھولیں، پھر اپنا اکاؤنٹ، پھر Subscriptions۔';
  }

  @override
  String get settingsMore => 'مزید';

  @override
  String get settingsNewPassword => 'نیا پاس ورڈ';

  @override
  String get settingsNewPasswordHint => 'پاس ورڈ درج کریں';

  @override
  String get settingsNotification => 'اطلاعات';

  @override
  String get settingsPasswordChanged => 'پاس ورڈ تبدیل ہو گیا';

  @override
  String get settingsPasswordChangedBody =>
      'مبارک ہو! آپ کا پاس ورڈ \nاپ ڈیٹ ہو گیا ہے!';

  @override
  String get settingsPlan => 'پلان';

  @override
  String get settingsPrice => 'قیمت';

  @override
  String get settingsProfile => 'پروفائل';

  @override
  String get settingsRenews => 'تجدید';

  @override
  String get settingsStatus => 'حالت';

  @override
  String get settingsStatusActive => 'فعال';

  @override
  String get settingsStatusCancelled => 'منسوخ';

  @override
  String get settingsStatusEndsSoon => 'جلد ختم ہو گا';

  @override
  String get settingsStatusExpired => 'میعاد ختم';

  @override
  String get settingsStatusNone => 'کوئی سبسکرپشن نہیں';

  @override
  String get settingsStoreApple => 'App Store';

  @override
  String get settingsStoreGoogle => 'Google Play';

  @override
  String get settingsSubscription => 'سبسکرپشن';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get skip => 'چھوڑیں';

  @override
  String get tasteAvoidBeef => 'گائے کا گوشت';

  @override
  String get tasteAvoidDairy => 'دودھ سے بنی اشیاء';

  @override
  String get tasteAvoidEggs => 'انڈے';

  @override
  String get tasteAvoidGluten => 'گلوٹن';

  @override
  String get tasteAvoidNuts => 'میوے';

  @override
  String get tasteAvoidPork => 'سور کا گوشت';

  @override
  String get tasteAvoidSeafood => 'سمندری غذا';

  @override
  String get tasteBuildFailed =>
      'پلان نہیں بن سکا۔ تھوڑی دیر میں دوبارہ کوشش کریں۔';

  @override
  String get tasteBuildMyPlan => 'میرا پلان بنائیں';

  @override
  String get tasteCookEatingOut => 'زیادہ تر باہر کھاتا ہوں';

  @override
  String get tasteCookEatingOutDetail => 'اچھے انتخاب بتائیں';

  @override
  String get tasteCookLikes => 'مجھے پکانا پسند ہے';

  @override
  String get tasteCookLikesDetail => 'وقت کوئی مسئلہ نہیں';

  @override
  String get tasteCookUnder15 => '15 منٹ سے کم';

  @override
  String get tasteCookUnder15Detail => 'جلدی بننے والی چیزیں، زیادہ تر جوڑ کر';

  @override
  String get tasteCookUpTo30 => '15–30 منٹ';

  @override
  String get tasteCookUpTo30Detail => 'باقاعدہ پکانا، مگر کوئی بڑا کام نہیں';

  @override
  String get tasteCuisineEastAsian => 'مشرقی ایشیائی';

  @override
  String get tasteCuisineLatin => 'میکسیکن اور لاطینی';

  @override
  String get tasteCuisineMediterranean => 'بحیرہ روم';

  @override
  String get tasteCuisineMiddleEastern => 'مشرقِ وسطیٰ';

  @override
  String get tasteCuisineSouthAsian => 'جنوبی ایشیائی';

  @override
  String get tasteCuisineWestern => 'مغربی';

  @override
  String get tasteEitherWay => 'کوئی بھی';

  @override
  String get tasteNext => 'اگلا';

  @override
  String get tasteNoLimit => 'کوئی حد نہیں';

  @override
  String get tasteNotesDisclaimer =>
      'آپ کے اہداف کے لیے لکھا گیا۔ یہ ایک تجویز ہے، طبی مشورہ نہیں۔';

  @override
  String get tasteNotesHint =>
      'مثلاً مشروم نہیں · تھائی پسند ہے · بڑا رات کا کھانا';

  @override
  String get tasteNothing => 'کچھ نہیں';

  @override
  String get tasteOpenToAnything => 'سب کچھ چلے گا';

  @override
  String get tasteOr => 'یا';

  @override
  String get tastePurposeEatBetter => 'بہتر کھانا';

  @override
  String get tastePurposeGain => 'وزن بڑھانا';

  @override
  String get tastePurposeLoss => 'وزن کم کرنا';

  @override
  String get tastePurposeMaintenance => 'وزن برقرار رکھنا';

  @override
  String get tastePurposeMuscle => 'پٹھے بنانا';

  @override
  String get tasteSaveFailed =>
      'پلان بن گیا لیکن محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get tasteSkipBreakfast => 'میں ناشتہ نہیں کرتا';

  @override
  String get tasteStageAddingUp => 'کل ملا کر';

  @override
  String tasteStageFor(String purpose) {
    return '$purpose کے لیے';
  }

  @override
  String get tasteStageLeavingOut => 'نکال رہے ہیں';

  @override
  String get tasteStageTaste => 'آپ کا ذائقہ سمجھ رہے ہیں';

  @override
  String get tasteStageTime => 'آپ کے وقت کے مطابق';

  @override
  String get tasteSubAvoid => 'پلان میں یہ کبھی شامل نہیں ہوں گے۔';

  @override
  String get tasteSubBuilding => 'آپ کے ذائقے سے، آپ کے اہداف تک۔';

  @override
  String get tasteSubCookTime => 'عام کام کے دن۔';

  @override
  String get tasteSubGridA => 'جتنے چاہیں ٹیپ کریں۔';

  @override
  String get tasteSubGridB => 'دنیا کے ایک اور کونے سے۔';

  @override
  String get tasteSubNotes => 'اختیاری۔ جو تصویروں میں نہ آیا ہو۔';

  @override
  String get tasteSubPair => 'جو کھانا پسند کریں اس پر ٹیپ کریں۔';

  @override
  String get tasteTitleAvoid => 'کچھ نکالنا ہے؟';

  @override
  String get tasteTitleBreakfast => 'بھرپور ناشتہ یا ہلکا؟';

  @override
  String get tasteTitleBuilding => 'آپ کا پلان بن رہا ہے';

  @override
  String get tasteTitleCookTime => 'پکانے کا کتنا وقت ہے؟';

  @override
  String get tasteTitleGridA => 'جو اچھا لگے اس پر ٹیپ کریں';

  @override
  String get tasteTitleGridB => 'اور یہ؟';

  @override
  String get tasteTitleNotes => 'کچھ اور؟';

  @override
  String get tasteTitlePrep => 'پکائیں یا جوڑیں؟';

  @override
  String get tasteTitleProtein => 'گوشت یا سبزیاں؟';

  @override
  String get tasteTitleSpice => 'تیز یا ہلکا؟';

  @override
  String get tasteTitleStarch => 'چاول یا روٹی؟';

  @override
  String get tasteWaiting => 'آپ کا دن لکھا جا رہا ہے — عموماً 15 سے 20 سیکنڈ۔';

  @override
  String get tasteWaitingLong => 'معمول سے زیادہ وقت لگ رہا ہے۔ کام جاری ہے۔';

  @override
  String get tryAgain => 'دوبارہ کوشش کریں';

  @override
  String waterAddSpoken(String amount) {
    return '$amount پانی شامل کریں';
  }

  @override
  String get waterLoadFailed => 'لوڈ نہیں ہو سکا';

  @override
  String get waterTitle => 'پانی';

  @override
  String get waterUndo => 'آخری گلاس واپس لیں';

  @override
  String get weightAdd => 'شامل کریں';

  @override
  String get weightAtGoal => '7 دن کی اوسط · آپ اپنے ہدف پر ہیں';

  @override
  String get weightAverage => '7 دن کی اوسط';

  @override
  String weightChange(String change, String unit) {
    return '2 ہفتوں میں $change $unit';
  }

  @override
  String get weightEmpty =>
      'ابھی کوئی ریڈنگ نہیں۔ سمت دیکھنے کے لیے ہفتے میں ایک کافی ہے۔';

  @override
  String weightFromGoal(String amount, String unit) {
    return '7 دن کی اوسط · ہدف سے $amount $unit دور';
  }

  @override
  String get weightNotANumber => 'اپنا وزن عدد میں لکھیں۔';

  @override
  String get weightRangeKg => 'وزن 25 اور 350 kg کے درمیان ہونا چاہیے۔';

  @override
  String get weightRangeLb => 'وزن 55 اور 770 lb کے درمیان ہونا چاہیے۔';

  @override
  String get weightSheetHint =>
      'صبح سویرے کا وزن موازنے کے لیے بہترین ہے، لیکن کسی بھی وقت وزن کرنا چھوڑ دینے سے بہتر ہے۔';

  @override
  String get weightSteady => '2 ہفتوں سے مستحکم';

  @override
  String get weightTitle => 'وزن';

  @override
  String get weightToday => 'آج کا وزن';

  @override
  String get weightUpdate => 'اپ ڈیٹ کریں';

  @override
  String get weightUseKilograms => 'کلوگرام استعمال کریں';

  @override
  String get weightUsePounds => 'پاؤنڈ استعمال کریں';

  @override
  String widgetCaption(String target) {
    return '$target میں سے کیلوریز باقی';
  }

  @override
  String widgetMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آج $count کھانے',
      one: 'آج 1 کھانا',
    );
    return '$_temp0';
  }

  @override
  String get widgetNothingYet => 'ابھی کچھ درج نہیں';

  @override
  String get widgetOpenToStart => 'شروع کرنے کے لیے ایپ کھولیں';

  @override
  String get widgetSnap => 'کھانے کی تصویر لیں';
}
