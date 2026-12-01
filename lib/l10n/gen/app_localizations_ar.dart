// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get activityDelete => 'حذف';

  @override
  String get activityEdit => 'تعديل النشاط';

  @override
  String get activityEmpty => 'لم يُسجَّل شيء اليوم.';

  @override
  String get activityEstimateNote =>
      'تقدير مبني على وزنك ومدة النشاط. لا يُضاف إلى ميزانية السعرات لديك.';

  @override
  String get activityEstimatedEnergy => 'الطاقة المقدّرة';

  @override
  String get activityLoadFailed => 'تعذّر تحميل نشاط اليوم.';

  @override
  String get activityLog => 'سجّل نشاطًا';

  @override
  String activityMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get activityMinutesLabel => 'الدقائق';

  @override
  String activityRowSpoken(String name, int minutes, int kcal) {
    return '$name، $minutes دقيقة، $kcal سعرة حرارية';
  }

  @override
  String get activityTitle => 'النشاط';

  @override
  String activityTotal(int minutes, int kcal) {
    return '$minutes دقيقة · $kcal سعرة';
  }

  @override
  String get analysisCalorieTrends => 'اتجاهات السعرات';

  @override
  String get analysisCarbs => 'الكربوهيدرات';

  @override
  String get analysisConsistencyHalf => 'نصف الفترة تقريبًا مُغطّى جيدًا.';

  @override
  String get analysisConsistencyLow =>
      'تنقص معظم الأيام بعض الوجبات، لذا جاءت المتوسطات أعلاه منخفضة.';

  @override
  String get analysisConsistencyMost =>
      'معظم الأيام مكتملة التسجيل، وهذا ما يجعل الأرقام جديرة بالقراءة.';

  @override
  String get analysisConsistencyNone => 'لا توجد أيام مكتملة التسجيل بعد.';

  @override
  String analysisDaysOverBudget(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أيام تجاوزت بأكثر من $kcal سعرة: $count',
      one: 'يوم واحد تجاوز بأكثر من $kcal سعرة',
    );
    return '$_temp0';
  }

  @override
  String analysisDaysUnderGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أيام دون الهدف: $count',
      one: 'يوم واحد دون الهدف',
    );
    return '$_temp0';
  }

  @override
  String get analysisFats => 'الدهون';

  @override
  String get analysisFullPicture => 'أيام مكتملة التسجيل';

  @override
  String analysisHeroBody(int calories, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$calories سعرة يوميًا خلال $days من الأيام المسجّلة.',
      one: '$calories سعرة يوميًا خلال يوم مسجّل واحد.',
    );
    return '$_temp0';
  }

  @override
  String get analysisHeroEmpty => 'تابع الاتجاهات. اكتشف الأنماط. حقّق أهدافك.';

  @override
  String get analysisHeroTitle => 'تحليل تغذيتك';

  @override
  String get analysisHowLogged => 'طريقة التسجيل';

  @override
  String get analysisMacroClose => 'توزيعك قريب من خطتك.';

  @override
  String get analysisMacroDistribution => 'توزيع المغذيات الكبرى';

  @override
  String get analysisMacroEmpty => 'سجّل بضع وجبات لترى توزيعك.';

  @override
  String analysisMacroOver(int points, String macro) {
    return 'أعلى من خطتك بـ $points نقاط في $macro.';
  }

  @override
  String get analysisMacroSplit => 'توزيع مغذياتك خلال هذه الفترة.';

  @override
  String analysisMacroUnder(int points, String macro) {
    return 'أقل من خطتك بـ $points نقاط في $macro.';
  }

  @override
  String get analysisNoDataPeriod => 'لم يُسجَّل شيء في هذه الفترة بعد.';

  @override
  String get analysisNoDataWindow => 'لم يُسجَّل شيء في هذه الفترة بعد.';

  @override
  String get analysisNounCarbs => 'الكربوهيدرات';

  @override
  String get analysisNounFat => 'الدهون';

  @override
  String get analysisNounProtein => 'البروتين';

  @override
  String analysisOfWindow(int window) {
    return 'من $window';
  }

  @override
  String get analysisPeriodDaily => 'يومي';

  @override
  String get analysisPeriodMonthly => 'شهري';

  @override
  String get analysisPeriodWeekly => 'أسبوعي';

  @override
  String analysisPeriodsOverBudget(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فترات تجاوزت بأكثر من $kcal سعرة: $count',
      one: 'فترة واحدة تجاوزت بأكثر من $kcal سعرة',
    );
    return '$_temp0';
  }

  @override
  String analysisPeriodsUnderGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فترات دون الهدف: $count',
      one: 'فترة واحدة دون الهدف',
    );
    return '$_temp0';
  }

  @override
  String get analysisProtein => 'البروتين';

  @override
  String get analysisSlotBreakfast => 'الفطور';

  @override
  String get analysisSlotDinner => 'العشاء';

  @override
  String get analysisSlotLunch => 'الغداء';

  @override
  String get analysisSlotSnack => 'وجبة خفيفة';

  @override
  String get analysisSourceBarcode => 'باركود';

  @override
  String get analysisSourceDescribed => 'بالوصف';

  @override
  String get analysisSourcePhoto => 'صورة';

  @override
  String get analysisSourceSearch => 'بحث';

  @override
  String get analysisTitle => 'التحليل';

  @override
  String get analysisWhereFrom => 'من أين تأتي';

  @override
  String get authBackToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String authButtonWorking(String label) {
    return '$label، جارٍ التنفيذ';
  }

  @override
  String authCodeSent(String email) {
    return 'تم إرسال الرمز إلى $email.';
  }

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authConfirmPasswordHint => 'أعد إدخال كلمة المرور';

  @override
  String get authConfirmPasswordPrompt => 'يرجى تأكيد كلمة المرور';

  @override
  String get authContinueApple => 'المتابعة باستخدام Apple';

  @override
  String get authContinueGoogle => 'المتابعة باستخدام Google';

  @override
  String get authCreateAccount => 'أنشئ حسابك';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'أدخل البريد الإلكتروني';

  @override
  String get authEnterAPassword => 'يرجى إدخال كلمة مرور';

  @override
  String get authEnterEmail => 'يرجى إدخال بريدك الإلكتروني';

  @override
  String get authEnterFullName => 'يرجى إدخال اسمك الكامل';

  @override
  String get authEnterNewPassword => 'يرجى إدخال كلمة مرور جديدة';

  @override
  String get authEnterPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get authForgotPasswordLink => 'نسيت كلمة المرور؟';

  @override
  String get authForgotSubtitle =>
      'لا تقلق! أدخل بريدك الإلكتروني وسنرسل\nلك رابط إعادة التعيين.';

  @override
  String get authForgotTitle => 'هل نسيت كلمة المرور؟';

  @override
  String get authFullName => 'الاسم الكامل';

  @override
  String get authFullNameHint => 'أدخل الاسم الكامل';

  @override
  String get authGenericError => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get authHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authLogIn => 'تسجيل الدخول';

  @override
  String get authNewPassword => 'كلمة المرور الجديدة';

  @override
  String get authNewPasswordHint => 'أدخل كلمة المرور الجديدة';

  @override
  String get authNoAccount => 'ليس لديك حساب؟ ';

  @override
  String get authNoCode => 'لم يصلك الرمز؟';

  @override
  String get authOr => 'أو';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authPasswordChanged => 'تم تغيير كلمة المرور';

  @override
  String get authPasswordChangedBody =>
      'تم تحديث كلمة المرور! يمكنك الآن تسجيل الدخول ببياناتك الجديدة.';

  @override
  String get authPasswordHint => 'أدخل كلمة المرور';

  @override
  String get authPasswordsDontMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authResendCode => 'إعادة إرسال الرمز';

  @override
  String get authResetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get authResetSubtitle =>
      'أدخل كلمة مرور جديدة لاستعادة الوصول\nإلى حسابك.';

  @override
  String get authResetTitle => 'أعد تعيين كلمة المرور';

  @override
  String get authRuleCommon => 'ليست كلمة مرور شائعة';

  @override
  String get authRuleCommonError =>
      'كلمة المرور هذه شائعة جداً — اختر شيئاً يصعب تخمينه';

  @override
  String authRuleLength(int count) {
    return '$count أحرف على الأقل';
  }

  @override
  String authRuleLengthError(int count) {
    return 'استخدم $count أحرف على الأقل';
  }

  @override
  String get authRulePersonal => 'لا تحتوي على اسمك أو بريدك';

  @override
  String get authRulePersonalError => 'لا تستخدم اسمك أو بريدك في كلمة المرور';

  @override
  String get authSendResetLink => 'إرسال رابط إعادة التعيين';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authSignUp => 'إنشاء حساب';

  @override
  String get authStrengthFair => 'مقبولة';

  @override
  String get authStrengthGood => 'جيدة';

  @override
  String get authStrengthStrong => 'قوية';

  @override
  String get authStrengthTooWeak => 'ضعيفة جداً';

  @override
  String get authStrengthWeak => 'ضعيفة';

  @override
  String get authTagline => 'كُل أفضل. وعُد إلى المسار الصحيح.';

  @override
  String get authVerify => 'تحقّق';

  @override
  String authVerifySubtitle(String email) {
    return 'أدخل الرمز الذي أرسلناه إلى\n$email';
  }

  @override
  String get authVerifyTitle => 'تحقّق من بريدك الإلكتروني';

  @override
  String get authWelcomeBack => 'مرحباً بعودتك إلى Carbs AI';

  @override
  String get back => 'رجوع';

  @override
  String get barcodeCameraDenied =>
      'يحتاج Carbs AI إلى الوصول إلى الكاميرا لقراءة الباركود. يمكنك تفعيله من الإعدادات.';

  @override
  String get barcodeDigitsOnly => 'أرقام فقط.';

  @override
  String get barcodeEntryHint => 'الأرقام المطبوعة أسفل الخطوط.';

  @override
  String get barcodeEntryTitle => 'أدخل الباركود';

  @override
  String get barcodeInvalid => 'هذا ليس باركود صالحًا — تحقّق من الأرقام.';

  @override
  String get barcodeLengths => 'يتكوّن الباركود من 8 أو 12 أو 13 أو 14 رقمًا.';

  @override
  String get barcodeLookUp => 'ابحث عنه';

  @override
  String get barcodePointCamera => 'وجّه الكاميرا نحو باركود المنتج.';

  @override
  String get barcodeScannerFailed =>
      'تعذّر تشغيل الماسح. جرّب صورة بدلًا من ذلك.';

  @override
  String get barcodeStarting => 'جارٍ تشغيل القارئ…';

  @override
  String get barcodeTypeNumber => 'اكتب الرقم';

  @override
  String get barcodeUnsupported => 'لا يمكن لهذا الجهاز مسح الباركود.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get describeAnalyse => 'حلّل';

  @override
  String get describeEmpty => 'صِف ما أكلته.';

  @override
  String get describeExample1 =>
      'شريحتان من بيتزا الببروني وسلطة جانبية مع صلصة الرانش';

  @override
  String get describeExample2 => 'فلات وايت كبير ومافن بالتوت الأزرق';

  @override
  String get describeExample3 => 'بوريتو دجاج، بدون أرز، مع جواكامولي إضافي';

  @override
  String get describeExamplesHeading => 'جرّب شيئًا مثل';

  @override
  String get describeHint => 'مثلًا: بيضتان على خبز محمّص بالزبدة';

  @override
  String get describeIntro =>
      'قل ما أكلته بكلماتك. كلما زادت التفاصيل — الكمية، وطريقة الطهي، وما أُضيف إليه — كان التقدير أدق.';

  @override
  String get describeTitle => 'صِف وجبتك';

  @override
  String get dietAddToMine => 'أضف إلى أنظمتي';

  @override
  String get dietAddedToday => 'أُضيفت إلى اليوم';

  @override
  String get dietBuildCardBody => 'اختبار مدته 50 ثانية — اضغط على ما يعجبك';

  @override
  String get dietBuildCardTitle => 'اصنع خطة حسب ذوقك';

  @override
  String get dietBuiltForYou => 'مصمّمة لك';

  @override
  String dietDayCaption(String calories) {
    return 'نحو $calories كما هو مكتوب — عدّل الحصص لتناسب يومك.';
  }

  @override
  String get dietDayTitle => 'يوم على هذه الخطة';

  @override
  String get dietEat => 'تناول';

  @override
  String get dietEmptyBody =>
      'ابدأ نظامًا غذائيًا مخصّصًا لتسهيل المتابعة أكثر.';

  @override
  String get dietEmptyTitle => 'لا توجد خطط غذائية بعد.';

  @override
  String get dietGoal => 'الهدف';

  @override
  String get dietHeroBody => 'خطط مخصّصة تناسب أهدافك وأسلوب حياتك.';

  @override
  String get dietHeroTitle => 'استكشف الخطط الغذائية';

  @override
  String get dietHowItWorks => 'كيف تعمل';

  @override
  String get dietKeepLow => 'قلّل من';

  @override
  String get dietLogFailed => 'تعذّر التسجيل. حاول مرة أخرى.';

  @override
  String get dietLogThisMeal => 'سجّل هذه الوجبة';

  @override
  String get dietMacroCalories => 'السعرات';

  @override
  String get dietMacroCarbs => 'الكربوهيدرات';

  @override
  String get dietMacroFat => 'الدهون';

  @override
  String get dietMacroProtein => 'البروتين';

  @override
  String dietMealLogged(String title) {
    return 'تم تسجيل $title.';
  }

  @override
  String get dietRebuildSemantics => 'اصنع خطة مختلفة من الإجابات نفسها';

  @override
  String get dietRemoveFromMine => 'إزالة من أنظمتي';

  @override
  String get dietSlotBreakfast => 'الفطور';

  @override
  String get dietSlotDinner => 'العشاء';

  @override
  String get dietSlotLunch => 'الغداء';

  @override
  String get dietSlotSnack => 'وجبة خفيفة';

  @override
  String get dietSomethingElse => 'شيء آخر';

  @override
  String get dietSomethingElseBody => 'الإجابات نفسها، يوم مختلف';

  @override
  String get dietTabAll => 'كل الأنظمة';

  @override
  String get dietTabMine => 'أنظمتي';

  @override
  String get dietTitle => 'الأنظمة الغذائية';

  @override
  String get done => 'تم';

  @override
  String get editCalories => 'السعرات الحرارية';

  @override
  String get editCarbs => 'الكربوهيدرات (g)';

  @override
  String get editFat => 'الدهون (g)';

  @override
  String get editFood => 'الطعام';

  @override
  String editMeasureSemantics(String measure, int grams) {
    return '$measure، $grams غرام';
  }

  @override
  String get editOptional => 'اختياري';

  @override
  String get editProtein => 'البروتين (g)';

  @override
  String get editRescaleNote => 'تغيير الوزن يعيد حساب الأرقام أدناه.';

  @override
  String get editSubtitle =>
      'غيّر أي شيء أخطأ فيه المسح. لا يبقى هنا أي تخمين بعد أن تعدّله.';

  @override
  String get editTitle => 'صحّح هذا العنصر';

  @override
  String get editWeight => 'الوزن (g)';

  @override
  String get favoritesEmptyBody =>
      'الوصول السريع إلى أحبّ عناصرك يجعل التسجيل أسرع.';

  @override
  String get favoritesEmptyTitle => 'لا توجد مفضلات بعد.';

  @override
  String get favoritesTitle => 'المفضلة';

  @override
  String get healthChecking => 'جارٍ التحقق…';

  @override
  String healthCorrections(String store) {
    return 'التصحيحات تنتقل أيضًا. صحّح حصة هنا فيُستبدل الرقم في $store بدل أن يُضاف إليه. احذف وجبة هنا فتُحذف من $store أيضًا.';
  }

  @override
  String get healthGetConnect => 'تنزيل Health Connect';

  @override
  String healthGlucoseBody(String store) {
    return 'إذا كان تطبيق CGM أو جهاز قياس يكتب في $store، فستعرض كل وجبة مستوى الغلوكوز قبلها مباشرة وأعلى قيمة له خلال الساعات الثلاث التالية. يُقرأ على هاتفك ولا يُرفع أبدًا. ليس نصيحة طبية.';
  }

  @override
  String healthGlucoseDenied(String store) {
    return 'لم يُسمح لـ Carbsai بقراءة الغلوكوز. يمكنك تغيير ذلك من تطبيق $store.';
  }

  @override
  String get healthGlucoseToggle => 'الغلوكوز بعد الوجبات';

  @override
  String get healthNeedsUpdate => 'إصدار Health Connect على هذا الهاتف قديم.';

  @override
  String get healthNotInstalled =>
      'Health Connect غير موجود على هذا الهاتف بعد. إنه تطبيق مجاني من Google، وفيه يحفظ Android البيانات الصحية.';

  @override
  String healthOffBody(String store) {
    return 'لا يُكتب أي شيء جديد. ما هو موجود في $store يبقى هناك — إنها بياناتك في تطبيق الصحة لديك، وليس لهذا التطبيق أن يحذفها. احذفها من $store نفسه، حيث ترى بالضبط ما الذي يُحذف.';
  }

  @override
  String get healthOffHeading => 'إيقاف التشغيل';

  @override
  String healthPermissionDenied(String store) {
    return 'لم يُمنح Carbsai إذن الكتابة في $store. يمكنك تغيير ذلك من تطبيق $store.';
  }

  @override
  String get healthReadsNothing =>
      'لا يقرأ Carbsai شيئًا من بياناتك الصحية إلا إذا فعّلت الغلوكوز بعد الوجبات، وحينها سكر الدم فقط. لا شيء مما يُكتب أو يُقرأ هنا يغادر هاتفك.';

  @override
  String get healthStatusOff => 'متوقف. تبقى يومياتك في Carbsai.';

  @override
  String healthStatusOn(String store) {
    return 'يتم نسخ يومياتك إلى $store.';
  }

  @override
  String get healthUnsupported =>
      'لا يوجد على هذا الجهاز مخزن صحي للكتابة فيه.';

  @override
  String get healthUpdateConnect => 'تحديث Health Connect';

  @override
  String get healthWatchAppsAndroid =>
      'Samsung Health وFitbit وZepp وغيرها من أجهزة تتبع Wear OS';

  @override
  String get healthWatchAppsIos =>
      'تطبيقات Apple Watch وإضافاتها التي تقرأ من Health';

  @override
  String healthWatchBody(String store, String apps) {
    return 'تقرأ الساعات من $store وليس من Carbsai، لذا فأي ساعة ترتديها تأخذ البيانات من هناك: $apps. لا يملك Carbsai تطبيقًا خاصًا للساعة بعد.';
  }

  @override
  String get healthWatchHeading => 'عرضها على الساعة';

  @override
  String get healthWhatBody =>
      'كل وجبة تسجّلها، مع سعراتها الحرارية والكربوهيدرات والبروتين والدهون والألياف والسكر. والماء ووزنك وأي نشاط تسجّله يدويًا. لا شيء غير ذلك — لا صورك ولا خططك ولا ما كتبته في الاختبار.';

  @override
  String get healthWhatHeading => 'ما الذي تتم كتابته';

  @override
  String healthWriteTo(String store) {
    return 'الكتابة في $store';
  }

  @override
  String get homeCalories => 'السعرات';

  @override
  String get homeCaloriesLeft => 'متبقٍ';

  @override
  String get homeCaloriesOver => 'زيادة';

  @override
  String get homeCameraNotReady =>
      'الكاميرا غير جاهزة بعد. حاول مرة أخرى بعد لحظات.';

  @override
  String get homeCarbs => 'الكربوهيدرات';

  @override
  String get homeCountCalories => 'احسب سعراتك اليومية';

  @override
  String get homeDayFri => 'جمعة';

  @override
  String get homeDayMon => 'إثنين';

  @override
  String get homeDaySat => 'سبت';

  @override
  String get homeDaySun => 'أحد';

  @override
  String get homeDayThu => 'خميس';

  @override
  String get homeDayTue => 'ثلاثاء';

  @override
  String get homeDayWed => 'أربعاء';

  @override
  String get homeDeleteAccountFailed =>
      'تعذّر حذف حسابك. يُرجى المحاولة مرة أخرى.';

  @override
  String get homeDietPlan => 'خطة غذائية';

  @override
  String get homeFat => 'الدهون';

  @override
  String get homeFibre => 'الألياف';

  @override
  String get homeGoPremium => 'اشترك في بريميوم';

  @override
  String get homeGoodAfternoon => 'طاب يومك';

  @override
  String get homeGoodEvening => 'مساء الخير';

  @override
  String get homeGoodMorning => 'صباح الخير';

  @override
  String homeLoggedMeal(String name) {
    return 'تم التسجيل: $name.';
  }

  @override
  String get homeMealsEmpty => 'لم يُسجَّل شيء بعد. اضغط زر المسح لإضافة وجبة.';

  @override
  String get homeNothingToRepeat =>
      'لا شيء لتكراره بعد. التقط صورة لهذه الوجبة بدلًا من ذلك.';

  @override
  String homeNotificationUnread(String text) {
    return 'غير مقروء. $text';
  }

  @override
  String get homeNotifications => 'الإشعارات';

  @override
  String get homeNotificationsEmpty => 'لا إشعارات بعد.';

  @override
  String get homeNotificationsEmptyBody =>
      'عاداتك الصحية على المسار الصحيح، واصل!';

  @override
  String get homeProtein => 'البروتين';

  @override
  String homeRemoveMealBodyThatDay(String name) {
    return 'ستُحذف $name من مجموع ذلك اليوم.';
  }

  @override
  String homeRemoveMealBodyToday(String name) {
    return 'ستُحذف $name من مجموع اليوم.';
  }

  @override
  String get homeRemoveMealKeep => 'إبقاء';

  @override
  String get homeRemoveMealRemove => 'إزالة';

  @override
  String get homeRemoveMealTitle => 'إزالة هذه الوجبة؟';

  @override
  String get homeRestoreActive => 'اشتراكك نشط من جديد.';

  @override
  String get homeRestoreChecking => 'جارٍ البحث عن المشتريات السابقة…';

  @override
  String get homeRestoreNone => 'لم يُعثر على مشتريات سابقة في هذا الحساب.';

  @override
  String get homeRestoreUnreachable =>
      'تعذّر الوصول إلى المتجر. حاول مرة أخرى بعد لحظات.';

  @override
  String homeSavedToFavourites(String name) {
    return 'حُفظت $name في المفضلة.';
  }

  @override
  String homeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متتالٍ',
      many: '$count يومًا متتاليًا',
      few: '$count أيام متتالية',
      two: 'يومان متتاليان',
    );
    return '$_temp0';
  }

  @override
  String get homeToday => 'اليوم';

  @override
  String homeUnreadSpoken(String label, int count) {
    return '$label، $count غير مقروءة';
  }

  @override
  String get homeYesterday => 'أمس';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNote =>
      'تبقى أسماء الأطعمة من قاعدة البيانات والذكاء الاصطناعي بالإنجليزية.';

  @override
  String get languageSetting => 'اللغة';

  @override
  String get languageSystem => 'لغة الهاتف';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get mealLogAgain => 'سجّل مرة أخرى';

  @override
  String get mealLogFailed => 'تعذّر التسجيل. حاول مرة أخرى.';

  @override
  String get mealSaveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get mealSlotBreakfast => 'الفطور';

  @override
  String get mealSlotDinner => 'العشاء';

  @override
  String get mealSlotLunch => 'الغداء';

  @override
  String get mealSlotSnack => 'وجبة خفيفة';

  @override
  String get moreDelete => 'حذف';

  @override
  String get moreDeleteAccount => 'حذف الحساب';

  @override
  String get moreDeleteBody => 'احذف بياناتك نهائيًا وأغلق حسابك في Carbs AI.';

  @override
  String get moreDeleteTitle => 'هل أنت متأكد أنك تريد \nحذف الحساب؟';

  @override
  String get moreEmailSupport => 'راسل الدعم';

  @override
  String get moreHelp => 'المساعدة';

  @override
  String get morePrivacy => 'سياسة الخصوصية';

  @override
  String get moreTerms => 'الشروط والأحكام';

  @override
  String moreWriteTo(String email) {
    return 'راسلنا على $email';
  }

  @override
  String get navAnalysis => 'التحليل';

  @override
  String get navDiets => 'الخطط الغذائية';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navScan => 'امسح وجبة';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get notifBreakfast => 'الفطور';

  @override
  String get notifDinner => 'العشاء';

  @override
  String get notifFriday => 'الجمعة';

  @override
  String get notifGoalMilestones => 'إشعارات مراحل الهدف';

  @override
  String get notifLunch => 'الغداء';

  @override
  String get notifMealReminders => 'تذكيرات الوجبات';

  @override
  String get notifMonday => 'الاثنين';

  @override
  String get notifOff => 'متوقف';

  @override
  String notifPickHelp(String meal) {
    return 'ذكّرني بـ$meal';
  }

  @override
  String get notifPlanSuggestions => 'توصيات خطط جديدة';

  @override
  String get notifProgressSummary => 'ملخص التقدم';

  @override
  String get notifRamadan => 'رمضان';

  @override
  String notifRamadanOff(String city) {
    return 'استبدل تذكيرات الوجبات بالسحور والإفطار، وفق مواقيت الشمس في $city.';
  }

  @override
  String notifRamadanOn(String city) {
    return 'السحور قبل الفجر بساعة والإفطار بعد الغروب، لمدينة $city. لا تذكيرات بالماء أثناء الصيام. أوقفه في العيد.';
  }

  @override
  String get notifRamadanUnavailable => 'غير متاح في هذه المنطقة الزمنية بعد.';

  @override
  String get notifSaturday => 'السبت';

  @override
  String get notifSendTest => 'أرسل تذكيرًا تجريبيًا';

  @override
  String notifSlotReminder(String meal) {
    return 'تذكير $meal';
  }

  @override
  String get notifSnack => 'وجبة خفيفة';

  @override
  String get notifSourceChosen => 'أنت حددت هذا';

  @override
  String get notifSourceObserved => 'حسب موعد أكلك المعتاد';

  @override
  String notifSourceSuggested(String region) {
    return 'مقترح لـ $region';
  }

  @override
  String get notifSunday => 'الأحد';

  @override
  String get notifTestNoPermission =>
      'يحظر Android إشعارات Carbs AI. فعّلها من إعدادات النظام، ثم حاول مرة أخرى.';

  @override
  String get notifTestSent => 'تم الإرسال — تحقق من إشعاراتك.';

  @override
  String get notifTestUnavailable => 'تعذّر تشغيل التذكيرات على هذا الجهاز.';

  @override
  String get notifThursday => 'الخميس';

  @override
  String get notifTimesIntro =>
      'تصل التذكيرات بعد موعد أكلك المعتاد بقليل. اضغط على الوقت لتغييره — وإلا فستحدده يومياتك.';

  @override
  String get notifTuesday => 'الثلاثاء';

  @override
  String get notifUseDiaryTimes => 'استخدم أوقات يومياتي';

  @override
  String get notifVoiceDeadpan => 'ساخر';

  @override
  String get notifVoiceDeadpanBody => 'دعابة جافة من الأفوكادو.';

  @override
  String get notifVoiceGentle => 'لطيف';

  @override
  String get notifVoiceGentleBody => 'ودود ومباشر.';

  @override
  String get notifVoiceMinimal => 'مختصر';

  @override
  String get notifVoiceMinimalBody => 'الأساسيات فقط.';

  @override
  String get notifVoiceTitle => 'أسلوب الإشعارات';

  @override
  String get notifWater => 'تذكيرات الماء';

  @override
  String get notifWaterBody =>
      'موزعة على ساعات أكلك المعتادة، ولا تقل الفترة بينها عن ساعة.';

  @override
  String notifWaterChip(int count) {
    return '$count تذكيرات بالماء يوميًا';
  }

  @override
  String get notifWaterPerDay => 'يوميًا';

  @override
  String get notifWednesday => 'الأربعاء';

  @override
  String get notifWeighIn => 'الوزن الأسبوعي';

  @override
  String get notifWeighInBody =>
      'يُبنى الاتجاه في الرئيسية على قراءة واحدة أسبوعيًا — فالوزن اليومي يتقلب كثيرًا فلا يعني شيئًا.';

  @override
  String get onboardingDemoEstimatedTotal => 'المجموع التقديري';

  @override
  String get onboardingDemoExampleMeal => 'وجبة للتوضيح';

  @override
  String get onboardingDemoStep1Body => 'أو صِفه بالكلمات. كلاهما يعمل.';

  @override
  String get onboardingDemoStep1Title => 'صوّر طبقك';

  @override
  String get onboardingDemoStep2Body => 'يتعرّف على كل طعام ويقدّر كميته.';

  @override
  String get onboardingDemoStep2Title => 'CarbsAI يقرؤه';

  @override
  String get onboardingDemoStep3Body => 'السعرات والعناصر الغذائية لكل طعام.';

  @override
  String get onboardingDemoStep3Title => 'كل صنف بأرقامه';

  @override
  String get onboardingDemoStep4Body => 'تصحيح التقدير مجاني دائماً.';

  @override
  String get onboardingDemoStep4Title => 'خطأ؟ صحّحه بلمسة واحدة';

  @override
  String get onboardingGetStarted => 'ابدأ الآن';

  @override
  String get onboardingGetStartedTwoLine => 'ابدأ\nالآن';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingPage1Body =>
      'تتبّع وجباتك وراقب العناصر الغذائية وحقّق أهدافك الصحية بدعم الذكاء الاصطناعي.';

  @override
  String get onboardingPage1Title => 'رفيقك الذكي للتغذية';

  @override
  String get onboardingPage2Body =>
      'سجّل السعرات والعناصر الغذائية والماء والنشاط —\nكل ذلك في مكان واحد.';

  @override
  String get onboardingPage2Title => 'تتبّع كل ما يهم';

  @override
  String get onboardingPage3Body =>
      'نساعدك على اختيار أطعمة صحية والاستمتاع بوجبات لذيذة ومغذية لصحتك.';

  @override
  String get onboardingPage3Title => 'رحلتك الصحية\nتبدأ هنا';

  @override
  String get onboardingSplashEating => 'الصحي';

  @override
  String get onboardingSplashHealthy => 'الأكل';

  @override
  String get onboardingSplashMadeEasy => 'أصبح سهلاً!';

  @override
  String get premiumAnnual => 'السنوية';

  @override
  String get premiumAnnualPlan => 'الخطة السنوية';

  @override
  String get premiumCongrats => 'تهانينا!';

  @override
  String premiumCongratsBody(String plan) {
    return 'تهانينا على الترقية إلى خطة بريميوم $plan! استمتع بميزاتك الجديدة.';
  }

  @override
  String get premiumExplore => 'استكشف خطة بريميوم';

  @override
  String get premiumFeatureLogging => 'التسجيل بالصورة والباركود والنص';

  @override
  String get premiumFeatureMacros => 'تفصيل كامل للعناصر الغذائية والألياف';

  @override
  String get premiumFeatureScans => '300 مسح للوجبات بالذكاء الاصطناعي شهريًا';

  @override
  String get premiumFeatureTaste => 'خطط وجبات مبنية على ذوقك';

  @override
  String get premiumFeatureTwoMonths => 'شهران مجانًا مقارنة بالشهري';

  @override
  String get premiumGoWith => 'اختر بريميوم';

  @override
  String get premiumHeroBody => 'تتبع أذكى. رؤى أعمق. نتائج حقيقية.';

  @override
  String get premiumHeroTitle => 'ارتقِ بتغذيتك إلى المستوى التالي';

  @override
  String get premiumMonthly => 'الشهرية';

  @override
  String get premiumMonthlyPlan => 'الخطة الشهرية';

  @override
  String get premiumOfferBody => 'احصل على تغذية أذكى بأدوات الذكاء الاصطناعي.';

  @override
  String get premiumOfferHeadline => 'كل شيء، بلا حدود';

  @override
  String get premiumOneTimeOffer => 'عرض لمرة واحدة';

  @override
  String get premiumPerMonth => '/شهر';

  @override
  String get premiumPerYear => '/سنة';

  @override
  String get premiumPrivacy => 'الخصوصية';

  @override
  String premiumRenewal(String price, String period) {
    return '$price $period، يتجدد تلقائيًا حتى تلغيه. ألغِ في أي وقت من حسابك في المتجر.';
  }

  @override
  String get premiumRestore => 'استعادة المشتريات';

  @override
  String premiumSubscribe(String price, String period) {
    return 'اشترك · $price $period';
  }

  @override
  String get premiumTerms => 'الشروط';

  @override
  String get premiumTitle => 'بريميوم';

  @override
  String get premiumUpgrade => 'الترقية إلى بريميوم';

  @override
  String get profileDob => 'تاريخ الميلاد';

  @override
  String get profileDobHelp => 'تاريخ الميلاد';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profileErrAge => 'يجب ألا يقل عمرك عن 13 عامًا لاستخدام Carbs AI.';

  @override
  String get profileErrDob => 'تحقق من تاريخ الميلاد.';

  @override
  String get profileErrHeightCm => 'يجب أن يكون الطول بين 80 و250 cm.';

  @override
  String get profileErrHeightIn => 'يجب أن يكون الطول بين 32 و98 in.';

  @override
  String get profileErrHeightNumber => 'يجب أن يكون الطول رقمًا.';

  @override
  String get profileErrName => 'أدخل اسمك.';

  @override
  String get profileErrWeightKg => 'يجب أن يكون الوزن بين 25 و350 kg.';

  @override
  String get profileErrWeightLb => 'يجب أن يكون الوزن بين 55 و770 lb.';

  @override
  String get profileErrWeightNumber => 'يجب أن يكون الوزن رقمًا.';

  @override
  String get profileFemale => 'أنثى';

  @override
  String get profileGender => 'الجنس';

  @override
  String get profileGoalNotSet => 'لم يُحدد بعد — أجب عن بضعة أسئلة';

  @override
  String profileGoalSemantics(String detail) {
    return 'الهدف والأرقام المستهدفة، $detail';
  }

  @override
  String get profileGoalTargets => 'الهدف والأرقام المستهدفة';

  @override
  String profileHeight(String unit) {
    return 'الطول ($unit)';
  }

  @override
  String get profileMale => 'ذكر';

  @override
  String get profileName => 'الاسم';

  @override
  String get profileNameHint => 'الاسم الكامل';

  @override
  String get profileOther => 'آخر';

  @override
  String get profilePreferNotToSay => 'أفضّل عدم الإفصاح';

  @override
  String get profileSaveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get profileTapToChoose => 'اضغط للاختيار';

  @override
  String get profileTitle => 'ملفي الشخصي';

  @override
  String profileWeight(String unit) {
    return 'الوزن ($unit)';
  }

  @override
  String get quizActivityAthlete => 'نشاط عالٍ جداً';

  @override
  String get quizActivityAthleteDetail => 'تمارين شاقة يومياً أو عمل بدني';

  @override
  String get quizActivityLight => 'نشاط خفيف';

  @override
  String get quizActivityLightDetail => 'تمارين من 1 إلى 3 أيام أسبوعياً';

  @override
  String get quizActivityModerate => 'نشاط متوسط';

  @override
  String get quizActivityModerateDetail => 'تمارين من 3 إلى 5 أيام أسبوعياً';

  @override
  String get quizActivitySedentary => 'قليل النشاط';

  @override
  String get quizActivitySedentaryDetail => 'عمل مكتبي، تمارين قليلة أو معدومة';

  @override
  String get quizActivityVery => 'نشاط عالٍ';

  @override
  String get quizActivityVeryDetail => 'تمارين من 6 إلى 7 أيام أسبوعياً';

  @override
  String get quizCaloriesADay => 'سعرة حرارية يومياً';

  @override
  String get quizDietAnything => 'بلا قيود';

  @override
  String get quizDietKeto => 'كيتو';

  @override
  String get quizDietLowCarb => 'منخفض الكربوهيدرات';

  @override
  String get quizDietMediterranean => 'متوسطي';

  @override
  String get quizDietVegan => 'نباتي صِرف';

  @override
  String get quizDietVegetarian => 'نباتي';

  @override
  String get quizDisclaimer => 'هذا تقدير وليس استشارة طبية.';

  @override
  String get quizGenderAverage => 'نستخدم متوسطاً';

  @override
  String get quizGenderFemale => 'أنثى';

  @override
  String get quizGenderMale => 'ذكر';

  @override
  String get quizGenderUnspecified => 'أفضّل عدم الإفصاح';

  @override
  String quizGoalFloor(String floor) {
    return 'لن نضع هدفاً أقل من $floor kg — فهذا أدنى النطاق الصحي لطولك.';
  }

  @override
  String get quizGoalGain => 'زيادة الوزن';

  @override
  String get quizGoalLose => 'خسارة الوزن';

  @override
  String get quizGoalMaintain => 'الحفاظ على الوزن';

  @override
  String get quizLetsGo => 'لننطلق';

  @override
  String get quizMacroCarbs => 'الكربوهيدرات';

  @override
  String get quizMacroFat => 'الدهون';

  @override
  String get quizMacroProtein => 'البروتين';

  @override
  String get quizMotivationHealthier => 'أكل صحي أكثر';

  @override
  String get quizMotivationHealthierDetail => 'طعام أفضل، لا أقل';

  @override
  String get quizMotivationLose => 'خسارة الوزن';

  @override
  String get quizMotivationLoseDetail => 'تخلّص منه وحافظ على ذلك';

  @override
  String get quizMotivationMuscle => 'بناء العضلات';

  @override
  String get quizMotivationMuscleDetail => 'كُل ما يكفي لتتمرّن بقوة';

  @override
  String get quizMotivationUnderstand => 'فهم طعامي';

  @override
  String get quizMotivationUnderstandDetail => 'اعرف ما في طبقك فعلاً';

  @override
  String get quizObstacleConsistency => 'الاستمرارية';

  @override
  String get quizObstacleEatingOut => 'الأكل خارج المنزل والطلبات';

  @override
  String get quizObstaclePortions => 'تقدير حجم الحصص';

  @override
  String get quizObstacleSnacking => 'الأكل بين الوجبات';

  @override
  String quizOnTrack(String weight, String date) {
    return 'في الطريق إلى $weight kg بحلول $date.';
  }

  @override
  String get quizPerWeek => 'أسبوعياً';

  @override
  String get quizRecommended => 'موصى به';

  @override
  String get quizRemindNo => 'لا، شكراً';

  @override
  String get quizRemindNoDetail => 'يمكنك تفعيله لاحقاً';

  @override
  String get quizRemindYes => 'نعم، ذكّرني';

  @override
  String get quizRemindYesDetail => 'قرب مواعيد وجباتك';

  @override
  String get quizSoFar => 'حتى الآن ';

  @override
  String get quizStageAtRest => 'الحرق أثناء الراحة';

  @override
  String get quizStageBurn => 'نحسب ما تحرقه';

  @override
  String get quizStageDailyTarget => 'هدفك اليومي';

  @override
  String get quizStageMacroSplit => 'البروتين · الكربوهيدرات · الدهون';

  @override
  String get quizStageMacros => 'نوزّع العناصر الغذائية';

  @override
  String get quizStageReading => 'نقرأ إجاباتك';

  @override
  String get quizStageTarget => 'نحدد هدفك';

  @override
  String get quizStageWithMovement => 'مع مقدار حركتك';

  @override
  String get quizSubtitleActivity =>
      'كن صادقاً لا متفائلاً — فهذا يحدد هدفك كله.';

  @override
  String get quizSubtitleAge => 'تنخفض حاجتك إلى الطاقة تدريجياً مع العمر.';

  @override
  String get quizSubtitleBuilding => 'نحسب ما تحرقه وما ينبغي أن تأكله.';

  @override
  String get quizSubtitleDiet => 'سنبدأ بخطة تناسب طريقة أكلك.';

  @override
  String get quizSubtitleGender =>
      'يستهلك جسمك الطاقة بطريقته، لذا يغيّر هذا الرقم.';

  @override
  String get quizSubtitleGoal => 'يحدد هذا إن كان هدفك أعلى أو أقل مما تحرقه.';

  @override
  String get quizSubtitleGoalMinor =>
      'دون 18 عاماً، هدفك هو ما يحتاجه جسمك لينمو. نساعدك على رؤية ما تأكل، لا تقليله.';

  @override
  String get quizSubtitleGoalWeight =>
      'الوتيرة الثابتة أسهل في الالتزام من السريعة.';

  @override
  String get quizSubtitleHeight => 'يُستخدم فقط لحساب طاقتك اليومية.';

  @override
  String get quizSubtitleMeals => 'لتوزيع التذكيرات فقط، لا لمراقبتك.';

  @override
  String get quizSubtitleMotivation => 'لتلبّي الخطة ما جئت من أجله فعلاً.';

  @override
  String get quizSubtitleObstacle =>
      'لكل شخص عقبة. وعقبتك تحدد النصيحة التي نقدّمها لك.';

  @override
  String get quizSubtitlePlan => 'بناءً على طولك ووزنك وعمرك ومقدار حركتك.';

  @override
  String get quizSubtitleReminders =>
      'تذكير هادئ قرب مواعيد الوجبات. لا بأس بإيقافه.';

  @override
  String get quizSubtitleWeight => 'يمكنك تغيير هذا في أي وقت من ملفك الشخصي.';

  @override
  String get quizTipConsistency =>
      'تسجيل وجبتين يحافظ على سلسلتك، وتفويت واحدة لا ينهيها.';

  @override
  String get quizTipDefault => 'امسح وجبة لتبدأ.';

  @override
  String get quizTipEatingOut =>
      'لا صورة؟ صِف الوجبة بدلاً منها — النتيجة نفسها دون كاميرا.';

  @override
  String get quizTipPortions =>
      'استخدم أزرار الحصص في المسح. التقدير الذي تصحّحه أفضل من الذي تقبله كما هو.';

  @override
  String get quizTipSnacking =>
      'سجّل الوجبة الخفيفة قبل أن تأكلها — فهي التي تُنسى عادةً.';

  @override
  String get quizTitleActivity => 'ما مدى نشاطك؟';

  @override
  String get quizTitleAge => 'كم عمرك؟';

  @override
  String get quizTitleBuilding => 'نُعدّ خطتك';

  @override
  String get quizTitleDiet => 'كيف تأكل؟';

  @override
  String get quizTitleGender => 'أخبرنا عنك';

  @override
  String get quizTitleGoal => 'ما هدفك؟';

  @override
  String get quizTitleGoalWeight => 'إلى أين تتجه؟';

  @override
  String get quizTitleHeight => 'كم طولك؟';

  @override
  String get quizTitleMeals => 'كم وجبة في اليوم؟';

  @override
  String get quizTitleMotivation => 'ما الذي أتى بك إلى هنا؟';

  @override
  String get quizTitleObstacle => 'ما الذي يعيقك؟';

  @override
  String get quizTitlePlan => 'خطتك اليومية';

  @override
  String get quizTitleReminders => 'هل تريد تذكيراً؟';

  @override
  String get quizTitleWeight => 'كم وزنك؟';

  @override
  String get quizUnitGoalKg => 'kg هدف';

  @override
  String get quizUnitPerDay => 'يومياً';

  @override
  String get quizUnitYears => 'سنة';

  @override
  String get quizUnitsToImperial => 'استخدم القدم والرطل';

  @override
  String get quizUnitsToMetric => 'استخدم السنتيمتر والكيلوغرام';

  @override
  String get recapBody =>
      'صورك فقط — بلا أرقام عمّا أكلت. شاركها أو احتفظ بها لنفسك.';

  @override
  String recapCardCounts(int plates, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'الأطباق: $plates · الأيام: $days',
      one: 'الأطباق: $plates · يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String recapCardTitle(String month) {
    return '$month في طبق';
  }

  @override
  String recapEmptyBody(int minimum, String month) {
    return 'صوّر $minimum وجبات على الأقل في $month وسيظهر ملخصك هنا.';
  }

  @override
  String get recapEmptyTitle => 'لا توجد أطباق كافية بعد';

  @override
  String recapEntryBody(String month) {
    return 'شهر $month في طبق — بطاقة واحدة للمشاركة.';
  }

  @override
  String recapEntrySemantics(String month) {
    return 'ملخص الأطباق. شهر $month الخاص بك في طبق.';
  }

  @override
  String recapHeadline(String month) {
    return 'شهر $month في طبق';
  }

  @override
  String get recapShare => 'مشاركة';

  @override
  String get recapShareFailed => 'تعذّرت المشاركة. حاول مرة أخرى.';

  @override
  String recapShareText(String month) {
    return 'شهر $month في طبق. سُجّل باستخدام Carbs AI.';
  }

  @override
  String get recapTagline => 'صوّر. سجّل. انتهى.';

  @override
  String get recapTitle => 'ملخص الأطباق';

  @override
  String get save => 'حفظ';

  @override
  String get scanAddPhoto => 'أضف صورة';

  @override
  String get scanCameraStarting => 'لا تزال الكاميرا قيد التشغيل…';

  @override
  String get scanCaptureFailed => 'تعذّر التقاط الصورة. حاول مرة أخرى.';

  @override
  String get scanDescribeIt => 'صِفها';

  @override
  String get scanDisclosureAgree => 'فهمت';

  @override
  String get scanDisclosureBody =>
      'لمعرفة ما في طبقك، تُرسَل الصورة التي تلتقطها — أو الوصف الذي تكتبه — إلى مزوّد الذكاء الاصطناعي لدينا، OpenRouter، الذي يوجّهها إلى OpenAI. ويحدث الأمر نفسه مع أهدافك وإجاباتك عند إنشاء خطة وجبات.';

  @override
  String get scanDisclosureNotNow => 'ليس الآن';

  @override
  String get scanDisclosurePrivacy =>
      'لا يُرسَل اسمك أو بريدك الإلكتروني أو حسابك معها أبدًا. ولا يُستخدم أي شيء لتدريب نماذج الذكاء الاصطناعي. أما الباركود والبحث وإدخال الطعام يدويًا فلا يُرسَل منها شيء إلى مزوّد الذكاء الاصطناعي.';

  @override
  String get scanDisclosureTitle => 'قبل أول مسح لك';

  @override
  String get scanModeBarcode => 'باركود AI';

  @override
  String get scanModeCamera => 'كاميرا AI';

  @override
  String get scanModeGallery => 'معرض AI';

  @override
  String get scanNoteExampleFried => 'مقلي في ملعقتين كبيرتين من الزيت';

  @override
  String get scanNoteExampleGhee => 'مطهو بالسمن';

  @override
  String get scanNoteExampleHalf => 'نصف ما تراه';

  @override
  String get scanNoteExampleNoSugar => 'بدون سكر';

  @override
  String get scanNoteHint => 'مشوي، بدون زيت…';

  @override
  String get scanNotePrompt => 'أضف ملاحظة — الزيت، الصلصة، طريقة الطهي';

  @override
  String get scanNoteSubtitle =>
      'الزيت والزبدة والصلصة لا تظهر في الصورة، وهي غالبًا ما يُخطئ فيه التقدير.';

  @override
  String get scanNoteTitle => 'ما الذي لا تراه الكاميرا؟';

  @override
  String get scanPickFailed => 'تعذّر فتح هذه الصورة.';

  @override
  String get scanReadFailed =>
      'لم نتمكن من قراءة ذلك. حاول مرة أخرى، أو صِف وجبتك.';

  @override
  String get scanResultAddOil => '+ زيت أو سمن';

  @override
  String get scanResultAddOilSemantics => 'أضف ملعقة كبيرة من الزيت أو السمن';

  @override
  String get scanResultAddToDiet => 'أضف إلى نظامي الغذائي';

  @override
  String get scanResultCalories => 'السعرات';

  @override
  String get scanResultCarbs => 'الكربوهيدرات';

  @override
  String get scanResultCheckThis => 'تحقّق من هذا';

  @override
  String get scanResultEmptyBarcode => 'لم يُعثر على شيء لهذا الباركود';

  @override
  String get scanResultEmptyDescription => 'لم يُعثر على طعام في هذا الوصف';

  @override
  String get scanResultEmptyHintBarcode =>
      'هذا المنتج غير موجود في قاعدة البيانات بعد. جرّب وصفه بالكلمات، أو ابحث عنه بالاسم.';

  @override
  String get scanResultEmptyHintDescription =>
      'جرّب تسمية كل طعام وكميته التقريبية، مثلًا \"بيضتان وشريحة خبز محمّص\".';

  @override
  String get scanResultEmptyHintPhoto =>
      'حاول مجددًا بحيث يملأ الطبق جزءًا أكبر من الإطار، أو صِف الوجبة بالكلمات.';

  @override
  String get scanResultEmptyHintSearch =>
      'جرّب اسمًا أبسط، مثل \"chicken breast\".';

  @override
  String get scanResultEmptyPhoto => 'لم يُعثر على طعام في هذه الصورة';

  @override
  String get scanResultEmptySearch => 'لم يُعثر على طعام';

  @override
  String get scanResultFat => 'الدهون';

  @override
  String get scanResultFootnoteBarcode =>
      'من ملصق المنتج — عدّل الحصة إن أكلت أقل.';

  @override
  String get scanResultFootnoteEstimate =>
      'تقدير الذكاء الاصطناعي — عدّل الحصص إن كنت تعرف أفضل.';

  @override
  String get scanResultFootnoteSearch =>
      'من قاعدة بيانات USDA — عدّل الحصة لتطابق ما أكلته.';

  @override
  String get scanResultGoPremium => 'اشترك في بريميوم';

  @override
  String scanResultOilAdded(int spoons) {
    return 'أُضيفت $spoons ملعقة كبيرة. انقر مجددًا للمزيد.';
  }

  @override
  String get scanResultOilPrompt =>
      'طُهي بزيت أكثر مما يظهر؟ 1 ملعقة كبيرة ≈ 120 سعرة';

  @override
  String get scanResultProtein => 'البروتين';

  @override
  String scanResultScansAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيفت $count عمليات مسح.',
      one: 'أُضيف مسح واحد.',
    );
    return '$_temp0';
  }

  @override
  String get scanResultTitleBarcode => 'الباركود';

  @override
  String get scanResultTitleDescribed => 'موصوفة';

  @override
  String get scanResultTitleFood => 'الطعام';

  @override
  String get scanResultTitleScan => 'مسح';

  @override
  String scanResultWatchAd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أو شاهد إعلانًا مقابل $count عمليات مسح',
      one: 'أو شاهد إعلانًا مقابل مسح واحد',
    );
    return '$_temp0';
  }

  @override
  String get scanSearchFoods => 'ابحث عن الأطعمة';

  @override
  String get scanSourceFiles => 'الملفات';

  @override
  String get scanSourceFilesDetail => 'التنزيلات والمجلدات وبطاقة SD';

  @override
  String get scanSourcePhotos => 'الصور';

  @override
  String get scanSourcePhotosDetail => 'ألبوم الكاميرا';

  @override
  String get scanStageFinding => 'جارٍ التعرّف على الأطعمة';

  @override
  String get scanStageNutrition => 'جارٍ حساب القيم الغذائية';

  @override
  String get scanStagePortions => 'جارٍ تقدير الحصص';

  @override
  String get scanStagePreparing => 'جارٍ تجهيز صورتك';

  @override
  String get scanTorchOff => 'أطفئ المصباح';

  @override
  String get scanTorchOn => 'شغّل المصباح';

  @override
  String searchAddToDiet(int count) {
    return 'أضف $count إلى نظامي الغذائي';
  }

  @override
  String searchAddedSummary(int count, String calories) {
    return 'أُضيف $count · $calories';
  }

  @override
  String get searchDescribeInstead => 'صِفه بدلًا من ذلك';

  @override
  String get searchDescribeInsteadSemantics => 'صِف هذه الوجبة بدلًا من ذلك';

  @override
  String get searchDescribeNote =>
      'تتميّز قواعد البيانات هذه بالأطعمة المعبأة والغربية. أما الطبق المنزلي فصِفه بدلًا من ذلك — فيُرسَل إلى الذكاء الاصطناعي الذي يعرفه.';

  @override
  String get searchHint => 'ابحث عن طعام أو علامة تجارية';

  @override
  String searchNothingFound(String query) {
    return 'لم يُعثر على شيء لـ “$query”.';
  }

  @override
  String get searchRecentCaption =>
      'أطعمة تسجّلها كثيرًا. انقر لإضافة أحدها مجددًا، أو ابحث عن شيء آخر.';

  @override
  String get searchSourceCaption =>
      'تأتي النتائج من USDA FoodData Central، قاعدة البيانات المرجعية المحلّلة مخبريًا. يسهل العثور على المنتجات المعبأة عبر الباركود.';

  @override
  String get searchSuggestionsHeading => 'جرّب أحد هذه';

  @override
  String searchTermSemantics(String term) {
    return 'ابحث عن $term';
  }

  @override
  String get searchTitle => 'ابحث عن الأطعمة';

  @override
  String get settingsAccessUntil => 'الوصول حتى';

  @override
  String settingsBillingActive(String store) {
    return 'يتولى $store الفوترة. ألغِ خطتك أو غيّرها هناك في أي وقت — يبقى بريميوم متاحًا لك حتى نهاية الفترة التي دفعت ثمنها.';
  }

  @override
  String get settingsBillingFree =>
      'رقِّ اشتراكك لتحصل على مسح أكثر وتحليل غذائي كامل وخطط غذائية بريميوم.';

  @override
  String get settingsBillingQuestion => 'لديك سؤال عن الفوترة؟ ';

  @override
  String get settingsChangePassword => 'تغيير كلمة المرور';

  @override
  String get settingsConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get settingsConfirmPasswordHint => 'أكّد كلمة المرور الجديدة';

  @override
  String get settingsCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get settingsCurrentPasswordHint => 'أدخل كلمة المرور الحالية';

  @override
  String get settingsEmailUs => 'راسلنا';

  @override
  String get settingsErrConfirmPassword => 'أكّد كلمة المرور الجديدة';

  @override
  String get settingsErrCurrentPassword => 'أدخل كلمة المرور الحالية';

  @override
  String get settingsErrNewPassword => 'أدخل كلمة مرور جديدة';

  @override
  String get settingsErrPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get settingsFavorite => 'المفضلة';

  @override
  String get settingsFree => 'مجاني';

  @override
  String get settingsGoBack => 'رجوع';

  @override
  String get settingsLogOut => 'تسجيل الخروج';

  @override
  String get settingsLogOutBody =>
      'سيؤدي تسجيل الخروج إلى إيقاف وصولك إلى التتبع المخصص والبيانات المحفوظة حتى تسجّل الدخول مجددًا.';

  @override
  String get settingsLogOutTitle => 'هل أنت متأكد أنك تريد \nتسجيل الخروج؟';

  @override
  String settingsManageIn(String store) {
    return 'الإدارة في $store';
  }

  @override
  String get settingsManageOrCancel => 'إدارة أو إلغاء';

  @override
  String settingsManageToast(String store) {
    return 'افتح $store، ثم حسابك، ثم Subscriptions.';
  }

  @override
  String get settingsMore => 'المزيد';

  @override
  String get settingsNewPassword => 'كلمة المرور الجديدة';

  @override
  String get settingsNewPasswordHint => 'أدخل كلمة المرور';

  @override
  String get settingsNotification => 'الإشعارات';

  @override
  String get settingsPasswordChanged => 'تم تغيير كلمة المرور';

  @override
  String get settingsPasswordChangedBody =>
      'تهانينا! تم تحديث \nكلمة المرور الخاصة بك!';

  @override
  String get settingsPlan => 'الخطة';

  @override
  String get settingsPrice => 'السعر';

  @override
  String get settingsProfile => 'الملف الشخصي';

  @override
  String get settingsRenews => 'يتجدد في';

  @override
  String get settingsStatus => 'الحالة';

  @override
  String get settingsStatusActive => 'نشط';

  @override
  String get settingsStatusCancelled => 'ملغى';

  @override
  String get settingsStatusEndsSoon => 'ينتهي قريبًا';

  @override
  String get settingsStatusExpired => 'منتهي';

  @override
  String get settingsStatusNone => 'لا يوجد اشتراك';

  @override
  String get settingsStoreApple => 'App Store';

  @override
  String get settingsStoreGoogle => 'Google Play';

  @override
  String get settingsSubscription => 'الاشتراك';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get skip => 'تخطي';

  @override
  String get tasteAvoidBeef => 'لحم البقر';

  @override
  String get tasteAvoidDairy => 'الألبان';

  @override
  String get tasteAvoidEggs => 'البيض';

  @override
  String get tasteAvoidGluten => 'الغلوتين';

  @override
  String get tasteAvoidNuts => 'المكسرات';

  @override
  String get tasteAvoidPork => 'لحم الخنزير';

  @override
  String get tasteAvoidSeafood => 'المأكولات البحرية';

  @override
  String get tasteBuildFailed => 'تعذّر إعداد الخطة. حاول مرة أخرى بعد قليل.';

  @override
  String get tasteBuildMyPlan => 'اصنع خطتي';

  @override
  String get tasteCookEatingOut => 'آكل خارج المنزل غالبًا';

  @override
  String get tasteCookEatingOutDetail => 'أرشدني إلى خيارات جيدة';

  @override
  String get tasteCookLikes => 'أحب الطبخ';

  @override
  String get tasteCookLikesDetail => 'الوقت ليس عائقًا';

  @override
  String get tasteCookUnder15 => 'أقل من 15 دقيقة';

  @override
  String get tasteCookUnder15Detail => 'أطباق سريعة، معظمها تجميع';

  @override
  String get tasteCookUpTo30 => '15–30 دقيقة';

  @override
  String get tasteCookUpTo30Detail => 'طبخ حقيقي، لكن ليس مشروعًا';

  @override
  String get tasteCuisineEastAsian => 'شرق آسيوي';

  @override
  String get tasteCuisineLatin => 'مكسيكي ولاتيني';

  @override
  String get tasteCuisineMediterranean => 'متوسطي';

  @override
  String get tasteCuisineMiddleEastern => 'شرق أوسطي';

  @override
  String get tasteCuisineSouthAsian => 'جنوب آسيوي';

  @override
  String get tasteCuisineWestern => 'غربي';

  @override
  String get tasteEitherWay => 'لا يهم';

  @override
  String get tasteNext => 'التالي';

  @override
  String get tasteNoLimit => 'بلا حد';

  @override
  String get tasteNotesDisclaimer =>
      'مكتوبة لأهدافك. إنها اقتراح وليست نصيحة طبية.';

  @override
  String get tasteNotesHint => 'مثلًا: بلا فطر · أحب التايلاندي · عشاء كبير';

  @override
  String get tasteNothing => 'لا شيء';

  @override
  String get tasteOpenToAnything => 'منفتح على أي شيء';

  @override
  String get tasteOr => 'أو';

  @override
  String get tastePurposeEatBetter => 'أكل أفضل';

  @override
  String get tastePurposeGain => 'زيادة الوزن';

  @override
  String get tastePurposeLoss => 'إنقاص الوزن';

  @override
  String get tastePurposeMaintenance => 'الحفاظ على الوزن';

  @override
  String get tastePurposeMuscle => 'بناء العضلات';

  @override
  String get tasteSaveFailed => 'أُعدّت الخطة لكن تعذّر حفظها. حاول مرة أخرى.';

  @override
  String get tasteSkipBreakfast => 'لا أتناول الفطور';

  @override
  String get tasteStageAddingUp => 'المجموع';

  @override
  String tasteStageFor(String purpose) {
    return 'الهدف: $purpose';
  }

  @override
  String get tasteStageLeavingOut => 'نستبعد';

  @override
  String get tasteStageTaste => 'نقرأ ذوقك';

  @override
  String get tasteStageTime => 'نلائم وقتك';

  @override
  String get tasteSubAvoid => 'لن تتضمن الخطة هذه أبدًا.';

  @override
  String get tasteSubBuilding => 'من ذوقك إلى أهدافك.';

  @override
  String get tasteSubCookTime => 'في يوم عمل عادي.';

  @override
  String get tasteSubGridA => 'اضغط على ما تشاء.';

  @override
  String get tasteSubGridB => 'من زاوية أخرى من العالم.';

  @override
  String get tasteSubNotes => 'اختياري. ما لم تُظهره الصور.';

  @override
  String get tasteSubPair => 'اضغط على ما تفضّل أكله.';

  @override
  String get tasteTitleAvoid => 'هل تريد استبعاد شيء؟';

  @override
  String get tasteTitleBreakfast => 'فطور كبير أم خفيف؟';

  @override
  String get tasteTitleBuilding => 'جارٍ إعداد خطتك';

  @override
  String get tasteTitleCookTime => 'كم لديك من وقت للطبخ؟';

  @override
  String get tasteTitleGridA => 'اضغط على ما يعجبك';

  @override
  String get tasteTitleGridB => 'وماذا عن هذه؟';

  @override
  String get tasteTitleNotes => 'أي شيء آخر؟';

  @override
  String get tasteTitlePrep => 'تطبخه أم تجمعه؟';

  @override
  String get tasteTitleProtein => 'لحم أم نباتات؟';

  @override
  String get tasteTitleSpice => 'حار أم لا؟';

  @override
  String get tasteTitleStarch => 'أرز أم خبز؟';

  @override
  String get tasteWaiting => 'نكتب يومك — عادةً من 15 إلى 20 ثانية.';

  @override
  String get tasteWaitingLong => 'يستغرق وقتًا أطول من المعتاد. ما زلنا نعمل.';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String waterAddSpoken(String amount) {
    return 'أضف $amount من الماء';
  }

  @override
  String get waterLoadFailed => 'تعذّر التحميل';

  @override
  String get waterTitle => 'الماء';

  @override
  String get waterUndo => 'تراجع عن آخر مشروب';

  @override
  String get weightAdd => 'إضافة';

  @override
  String get weightAtGoal => 'متوسط 7 أيام · بلغت هدفك';

  @override
  String get weightAverage => 'متوسط 7 أيام';

  @override
  String weightChange(String change, String unit) {
    return '$change $unit خلال أسبوعين';
  }

  @override
  String get weightEmpty =>
      'لا قراءات بعد. قراءة واحدة أسبوعيًا تكفي لمعرفة الاتجاه.';

  @override
  String weightFromGoal(String amount, String unit) {
    return 'متوسط 7 أيام · $amount $unit عن هدفك';
  }

  @override
  String get weightNotANumber => 'أدخل وزنك كرقم.';

  @override
  String get weightRangeKg => 'يجب أن يكون الوزن بين 25 و350 kg.';

  @override
  String get weightRangeLb => 'يجب أن يكون الوزن بين 55 و770 lb.';

  @override
  String get weightSheetHint =>
      'الوزن أول الصباح هو الأنسب للمقارنة، لكن أي وقت أفضل من التخطّي.';

  @override
  String get weightSteady => 'ثابت خلال أسبوعين';

  @override
  String get weightTitle => 'الوزن';

  @override
  String get weightToday => 'وزن اليوم';

  @override
  String get weightUpdate => 'تحديث';

  @override
  String get weightUseKilograms => 'استخدم الكيلوغرام';

  @override
  String get weightUsePounds => 'استخدم الرطل';

  @override
  String widgetCaption(String target) {
    return 'سعرة متبقية من $target';
  }

  @override
  String widgetMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وجبات اليوم',
      one: 'وجبة واحدة اليوم',
    );
    return '$_temp0';
  }

  @override
  String get widgetNothingYet => 'لم يُسجَّل شيء بعد';

  @override
  String get widgetOpenToStart => 'افتح التطبيق للبدء';

  @override
  String get widgetSnap => 'صوّر وجبة';
}
