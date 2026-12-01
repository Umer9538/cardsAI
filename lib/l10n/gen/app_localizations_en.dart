// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get activityDelete => 'Delete';

  @override
  String get activityEdit => 'Edit activity';

  @override
  String get activityEmpty => 'Nothing logged today.';

  @override
  String get activityEstimateNote =>
      'An estimate from your weight and how long you went for. It is not added to your calorie budget.';

  @override
  String get activityEstimatedEnergy => 'Estimated energy';

  @override
  String get activityLoadFailed => 'Today\'s activity could not be loaded.';

  @override
  String get activityLog => 'Log activity';

  @override
  String activityMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get activityMinutesLabel => 'Minutes';

  @override
  String activityRowSpoken(String name, int minutes, int kcal) {
    return '$name, $minutes minutes, $kcal kilocalories';
  }

  @override
  String get activityTitle => 'Activity';

  @override
  String activityTotal(int minutes, int kcal) {
    return '$minutes min · $kcal kcal';
  }

  @override
  String get analysisCalorieTrends => 'Calorie Trends';

  @override
  String get analysisCarbs => 'Carbs';

  @override
  String get analysisConsistencyHalf => 'A good half of the window is covered.';

  @override
  String get analysisConsistencyLow =>
      'Most days are missing meals, so the averages above run low.';

  @override
  String get analysisConsistencyMost =>
      'Most days have a full picture. That is what makes the numbers worth reading.';

  @override
  String get analysisConsistencyNone => 'No days with a full picture yet.';

  @override
  String analysisDaysOverBudget(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days over by more than $kcal kcal',
      one: '1 day over by more than $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String analysisDaysUnderGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days under goal',
      one: '1 day under goal',
    );
    return '$_temp0';
  }

  @override
  String get analysisFats => 'Fats';

  @override
  String get analysisFullPicture => 'Days With a Full Picture';

  @override
  String analysisHeroBody(int calories, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$calories kcal a day across $days logged days.',
      one: '$calories kcal a day across 1 logged day.',
    );
    return '$_temp0';
  }

  @override
  String get analysisHeroEmpty =>
      'Track trends. Spot patterns. Crush your goals.';

  @override
  String get analysisHeroTitle => 'Your Nutrition Analysis';

  @override
  String get analysisHowLogged => 'How you logged it';

  @override
  String get analysisMacroClose => 'Your split is close to your plan.';

  @override
  String get analysisMacroDistribution => 'Macro Distribution';

  @override
  String get analysisMacroEmpty => 'Log a few meals to see your split.';

  @override
  String analysisMacroOver(int points, String macro) {
    return 'Running $points points over your plan on $macro.';
  }

  @override
  String get analysisMacroSplit => 'Your macro split across this period.';

  @override
  String analysisMacroUnder(int points, String macro) {
    return 'Running $points points under your plan on $macro.';
  }

  @override
  String get analysisNoDataPeriod => 'Nothing logged in this period yet.';

  @override
  String get analysisNoDataWindow => 'Nothing logged in this window yet.';

  @override
  String get analysisNounCarbs => 'carbs';

  @override
  String get analysisNounFat => 'fat';

  @override
  String get analysisNounProtein => 'protein';

  @override
  String analysisOfWindow(int window) {
    return 'of $window';
  }

  @override
  String get analysisPeriodDaily => 'Daily';

  @override
  String get analysisPeriodMonthly => 'Monthly';

  @override
  String get analysisPeriodWeekly => 'Weekly';

  @override
  String analysisPeriodsOverBudget(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count periods over by more than $kcal kcal',
      one: '1 period over by more than $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String analysisPeriodsUnderGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count periods under goal',
      one: '1 period under goal',
    );
    return '$_temp0';
  }

  @override
  String get analysisProtein => 'Protein';

  @override
  String get analysisSlotBreakfast => 'Breakfast';

  @override
  String get analysisSlotDinner => 'Dinner';

  @override
  String get analysisSlotLunch => 'Lunch';

  @override
  String get analysisSlotSnack => 'Snack';

  @override
  String get analysisSourceBarcode => 'Barcode';

  @override
  String get analysisSourceDescribed => 'Described';

  @override
  String get analysisSourcePhoto => 'Photo';

  @override
  String get analysisSourceSearch => 'Search';

  @override
  String get analysisTitle => 'Analysis';

  @override
  String get analysisWhereFrom => 'Where It Comes From';

  @override
  String get authBackToLogin => 'Back to Login';

  @override
  String authButtonWorking(String label) {
    return '$label, working';
  }

  @override
  String authCodeSent(String email) {
    return 'Code sent to $email.';
  }

  @override
  String get authConfirmPassword => 'Confirm Password';

  @override
  String get authConfirmPasswordHint => 'Enter Confirm Password';

  @override
  String get authConfirmPasswordPrompt => 'Please confirm your password';

  @override
  String get authContinueApple => 'Continue with Apple';

  @override
  String get authContinueGoogle => 'Continue with Google';

  @override
  String get authCreateAccount => 'Create Your Account';

  @override
  String get authEmail => 'Email';

  @override
  String get authEmailHint => 'Enter Email';

  @override
  String get authEnterAPassword => 'Please enter a password';

  @override
  String get authEnterEmail => 'Please enter your email';

  @override
  String get authEnterFullName => 'Please enter your full name';

  @override
  String get authEnterNewPassword => 'Please enter a new password';

  @override
  String get authEnterPassword => 'Please enter your password';

  @override
  String get authForgotPasswordLink => 'Forgot Password?';

  @override
  String get authForgotSubtitle =>
      'No worries! Enter your email, and we’ll \nsend you a reset link.';

  @override
  String get authForgotTitle => 'Forgot Your Password?';

  @override
  String get authFullName => 'Full Name';

  @override
  String get authFullNameHint => 'Enter Full Name';

  @override
  String get authGenericError => 'Something went wrong. Please try again.';

  @override
  String get authHaveAccount => 'Already have an account? ';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authLogIn => 'Log In';

  @override
  String get authNewPassword => 'New Password';

  @override
  String get authNewPasswordHint => 'Enter New Password';

  @override
  String get authNoAccount => 'Don’t have an account? ';

  @override
  String get authNoCode => 'Didn’t receive code?';

  @override
  String get authOr => 'Or';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordChanged => 'Password changed';

  @override
  String get authPasswordChangedBody =>
      'Your password has been updated! You can now log in with your new credentials.';

  @override
  String get authPasswordHint => 'Enter Password';

  @override
  String get authPasswordsDontMatch => 'Passwords do not match';

  @override
  String get authResendCode => 'Resend code';

  @override
  String get authResetPassword => 'Reset Password';

  @override
  String get authResetSubtitle =>
      'Enter a new password to regain access\nto your account.';

  @override
  String get authResetTitle => 'Reset Your Password';

  @override
  String get authRuleCommon => 'Not a commonly used password';

  @override
  String get authRuleCommonError =>
      'That password is too common — pick something less guessable';

  @override
  String authRuleLength(int count) {
    return 'At least $count characters';
  }

  @override
  String authRuleLengthError(int count) {
    return 'Use at least $count characters';
  }

  @override
  String get authRulePersonal => 'Does not contain your name or email';

  @override
  String get authRulePersonalError =>
      'Do not use your name or email in your password';

  @override
  String get authSendResetLink => 'Send Reset Link';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authSignUp => 'Sign Up';

  @override
  String get authStrengthFair => 'Fair';

  @override
  String get authStrengthGood => 'Good';

  @override
  String get authStrengthStrong => 'Strong';

  @override
  String get authStrengthTooWeak => 'Too weak';

  @override
  String get authStrengthWeak => 'Weak';

  @override
  String get authTagline => 'Eat better. Get back on track.';

  @override
  String get authVerify => 'Verify';

  @override
  String authVerifySubtitle(String email) {
    return 'Enter the code we’ve sent to\n$email';
  }

  @override
  String get authVerifyTitle => 'Verify Your Email Address';

  @override
  String get authWelcomeBack => 'Welcome Back to Carbs AI';

  @override
  String get back => 'Back';

  @override
  String get barcodeCameraDenied =>
      'Carbs AI needs camera access to read a barcode. You can turn it on in Settings.';

  @override
  String get barcodeDigitsOnly => 'Digits only.';

  @override
  String get barcodeEntryHint => 'The digits printed under the bars.';

  @override
  String get barcodeEntryTitle => 'Enter the barcode';

  @override
  String get barcodeInvalid =>
      'That is not a valid barcode — check the digits.';

  @override
  String get barcodeLengths => 'A barcode is 8, 12, 13 or 14 digits.';

  @override
  String get barcodeLookUp => 'Look it up';

  @override
  String get barcodePointCamera => 'Point the camera at a product barcode.';

  @override
  String get barcodeScannerFailed =>
      'The scanner could not start. Try a photo instead.';

  @override
  String get barcodeStarting => 'Starting the reader…';

  @override
  String get barcodeTypeNumber => 'Type the number';

  @override
  String get barcodeUnsupported => 'This device cannot scan barcodes.';

  @override
  String get cancel => 'Cancel';

  @override
  String get continueLabel => 'Continue';

  @override
  String get describeAnalyse => 'Analyse';

  @override
  String get describeEmpty => 'Describe what you ate.';

  @override
  String get describeExample1 =>
      'Two slices of pepperoni pizza and a side salad with ranch';

  @override
  String get describeExample2 => 'Large flat white and a blueberry muffin';

  @override
  String get describeExample3 => 'Chicken burrito, no rice, extra guacamole';

  @override
  String get describeExamplesHeading => 'Try something like';

  @override
  String get describeHint => 'e.g. two eggs on toast with butter';

  @override
  String get describeIntro =>
      'Say what you ate, in your own words. The more detail — how much, how it was cooked, what was on it — the closer the estimate.';

  @override
  String get describeTitle => 'Describe';

  @override
  String get dietAddToMine => 'Add to My Diet';

  @override
  String get dietAddedToday => 'Added to today';

  @override
  String get dietBuildCardBody => 'A 50-second quiz — tap what looks good';

  @override
  String get dietBuildCardTitle => 'Build a plan around your taste';

  @override
  String get dietBuiltForYou => 'Built for you';

  @override
  String dietDayCaption(String calories) {
    return 'About $calories as written — scale the portions to your own day.';
  }

  @override
  String get dietDayTitle => 'A Day on This Plan';

  @override
  String get dietEat => 'Eat';

  @override
  String get dietEmptyBody =>
      'Start a personalized diet to make tracking even easier.';

  @override
  String get dietEmptyTitle => 'No Diet Plans Yet.';

  @override
  String get dietGoal => 'Goal';

  @override
  String get dietHeroBody =>
      'Personalized plans to match your goals and lifestyle.';

  @override
  String get dietHeroTitle => 'Explore Diet Plans';

  @override
  String get dietHowItWorks => 'How It Works';

  @override
  String get dietKeepLow => 'Keep low';

  @override
  String get dietLogFailed => 'That could not be logged. Try again.';

  @override
  String get dietLogThisMeal => 'Log this meal';

  @override
  String get dietMacroCalories => 'Calories';

  @override
  String get dietMacroCarbs => 'Carbs';

  @override
  String get dietMacroFat => 'Fat';

  @override
  String get dietMacroProtein => 'Protein';

  @override
  String dietMealLogged(String title) {
    return '$title logged.';
  }

  @override
  String get dietRebuildSemantics =>
      'Build a different plan from the same answers';

  @override
  String get dietRemoveFromMine => 'Remove from My Diet';

  @override
  String get dietSlotBreakfast => 'Breakfast';

  @override
  String get dietSlotDinner => 'Dinner';

  @override
  String get dietSlotLunch => 'Lunch';

  @override
  String get dietSlotSnack => 'Snack';

  @override
  String get dietSomethingElse => 'Something else';

  @override
  String get dietSomethingElseBody => 'Same answers, a different day';

  @override
  String get dietTabAll => 'All Diets';

  @override
  String get dietTabMine => 'My Diets';

  @override
  String get dietTitle => 'Diets';

  @override
  String get done => 'Done';

  @override
  String get editCalories => 'Calories';

  @override
  String get editCarbs => 'Carbs (g)';

  @override
  String get editFat => 'Fat (g)';

  @override
  String get editFood => 'Food';

  @override
  String editMeasureSemantics(String measure, int grams) {
    return '$measure, $grams grams';
  }

  @override
  String get editOptional => 'Optional';

  @override
  String get editProtein => 'Protein (g)';

  @override
  String get editRescaleNote =>
      'Changing the weight rescales the numbers below.';

  @override
  String get editSubtitle =>
      'Change anything the scan got wrong. Nothing here is guesswork once you have edited it.';

  @override
  String get editTitle => 'Fix this item';

  @override
  String get editWeight => 'Weight (g)';

  @override
  String get favoritesEmptyBody =>
      'Quick access to your most-loved items makes logging even faster.';

  @override
  String get favoritesEmptyTitle => 'No Favorites Yet.';

  @override
  String get favoritesTitle => 'Favorite';

  @override
  String get healthChecking => 'Checking…';

  @override
  String healthCorrections(String store) {
    return 'Corrections follow. Fix a portion here and the figure in $store is replaced, not added to. Remove a meal here and it comes out of $store too.';
  }

  @override
  String get healthGetConnect => 'Get Health Connect';

  @override
  String healthGlucoseBody(String store) {
    return 'If a CGM or meter app writes to $store, each meal shows your glucose just before it and at its highest in the three hours after. Read on your phone, never uploaded. Not medical advice.';
  }

  @override
  String healthGlucoseDenied(String store) {
    return 'Carbsai was not allowed to read glucose. You can change that in the $store app.';
  }

  @override
  String get healthGlucoseToggle => 'Glucose after meals';

  @override
  String get healthNeedsUpdate =>
      'Health Connect is out of date on this phone.';

  @override
  String get healthNotInstalled =>
      'Health Connect is not on this phone yet. It is a free Google app, and it is where Android keeps health data.';

  @override
  String healthOffBody(String store) {
    return 'Nothing new is written. What is already in $store stays there — it is your data, in your health app, and this app does not get to delete it. Remove it in $store itself, where you can see exactly what is going.';
  }

  @override
  String get healthOffHeading => 'Turning it off';

  @override
  String healthPermissionDenied(String store) {
    return 'Carbsai was not given permission to write to $store. You can change that in the $store app.';
  }

  @override
  String get healthReadsNothing =>
      'Carbsai reads nothing from your health data unless you turn on Glucose after meals, and then only blood glucose. Nothing written or read here leaves your phone.';

  @override
  String get healthStatusOff => 'Off. Your diary stays in Carbsai.';

  @override
  String healthStatusOn(String store) {
    return 'Your diary is being copied into $store.';
  }

  @override
  String get healthUnsupported =>
      'This device has no health store to write to.';

  @override
  String get healthUpdateConnect => 'Update Health Connect';

  @override
  String get healthWatchAppsAndroid =>
      'Samsung Health, Fitbit, Zepp and the other Wear OS trackers';

  @override
  String get healthWatchAppsIos =>
      'Apple Watch apps and complications that read Health';

  @override
  String healthWatchBody(String store, String apps) {
    return 'Watches read $store rather than Carbsai, so whatever you wear picks the data up from there: $apps. Carbsai has no watch app of its own yet.';
  }

  @override
  String get healthWatchHeading => 'Seeing it on a watch';

  @override
  String get healthWhatBody =>
      'Every meal you log, with its calories, carbohydrates, protein, fat, fibre and sugar. Water, your weight, and any exercise you log by hand. Nothing else — not your photos, not your plans, not what you typed into the quiz.';

  @override
  String get healthWhatHeading => 'What gets written';

  @override
  String healthWriteTo(String store) {
    return 'Write to $store';
  }

  @override
  String get homeCalories => 'Calories';

  @override
  String get homeCaloriesLeft => 'Left';

  @override
  String get homeCaloriesOver => 'Over';

  @override
  String get homeCameraNotReady =>
      'The camera is not ready yet. Try again in a moment.';

  @override
  String get homeCarbs => 'Carbs';

  @override
  String get homeCountCalories => 'Count Your Daily Calories';

  @override
  String get homeDayFri => 'Fri';

  @override
  String get homeDayMon => 'Mon';

  @override
  String get homeDaySat => 'Sat';

  @override
  String get homeDaySun => 'Sun';

  @override
  String get homeDayThu => 'Thu';

  @override
  String get homeDayTue => 'Tue';

  @override
  String get homeDayWed => 'Wed';

  @override
  String get homeDeleteAccountFailed =>
      'Your account could not be deleted. Please try again.';

  @override
  String get homeDietPlan => 'Diet Plan';

  @override
  String get homeFat => 'Fat';

  @override
  String get homeFibre => 'Fibre';

  @override
  String get homeGoPremium => 'Go Premium';

  @override
  String get homeGoodAfternoon => 'Good Afternoon';

  @override
  String get homeGoodEvening => 'Good Evening';

  @override
  String get homeGoodMorning => 'Good Morning';

  @override
  String homeLoggedMeal(String name) {
    return 'Logged: $name.';
  }

  @override
  String get homeMealsEmpty =>
      'Nothing logged yet. Tap the scan button to add a meal.';

  @override
  String get homeNothingToRepeat =>
      'Nothing to repeat yet. Snap this one instead.';

  @override
  String homeNotificationUnread(String text) {
    return 'Unread. $text';
  }

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeNotificationsEmpty => 'No notifications yet.';

  @override
  String get homeNotificationsEmptyBody =>
      'Your healthy habits are on track—keep it up!';

  @override
  String get homeProtein => 'Protein';

  @override
  String homeRemoveMealBodyThatDay(String name) {
    return '$name will be taken off that day\'s total.';
  }

  @override
  String homeRemoveMealBodyToday(String name) {
    return '$name will be taken off today\'s total.';
  }

  @override
  String get homeRemoveMealKeep => 'Keep';

  @override
  String get homeRemoveMealRemove => 'Remove';

  @override
  String get homeRemoveMealTitle => 'Remove this meal?';

  @override
  String get homeRestoreActive => 'Your subscription is active again.';

  @override
  String get homeRestoreChecking => 'Checking for previous purchases…';

  @override
  String get homeRestoreNone => 'No previous purchase found on this account.';

  @override
  String get homeRestoreUnreachable =>
      'We could not reach the store. Try again in a moment.';

  @override
  String homeSavedToFavourites(String name) {
    return '$name saved to favourites.';
  }

  @override
  String homeStreak(int count) {
    return '$count day streak';
  }

  @override
  String get homeToday => 'Today';

  @override
  String homeUnreadSpoken(String label, int count) {
    return '$label, $count unread';
  }

  @override
  String get homeYesterday => 'Yesterday';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNote =>
      'Food names from the database and the AI stay in English.';

  @override
  String get languageSetting => 'Language';

  @override
  String get languageSystem => 'Phone\'s language';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get mealLogAgain => 'Log again';

  @override
  String get mealLogFailed => 'That could not be logged. Try again.';

  @override
  String get mealSaveFailed => 'That could not be saved. Try again.';

  @override
  String get mealSlotBreakfast => 'Breakfast';

  @override
  String get mealSlotDinner => 'Dinner';

  @override
  String get mealSlotLunch => 'Lunch';

  @override
  String get mealSlotSnack => 'Snack';

  @override
  String get moreDelete => 'Delete';

  @override
  String get moreDeleteAccount => 'Delete Account';

  @override
  String get moreDeleteBody =>
      'Permanently remove your data and close your Carbs AI account.';

  @override
  String get moreDeleteTitle => 'Are you sure you want \nto delete account?';

  @override
  String get moreEmailSupport => 'Email Support';

  @override
  String get moreHelp => 'Help';

  @override
  String get morePrivacy => 'Privacy Policy';

  @override
  String get moreTerms => 'Terms and Conditions';

  @override
  String moreWriteTo(String email) {
    return 'Write to $email';
  }

  @override
  String get navAnalysis => 'Analysis';

  @override
  String get navDiets => 'Diet plans';

  @override
  String get navHome => 'Home';

  @override
  String get navScan => 'Scan a meal';

  @override
  String get navSettings => 'Settings';

  @override
  String get notifBreakfast => 'Breakfast';

  @override
  String get notifDinner => 'Dinner';

  @override
  String get notifFriday => 'Friday';

  @override
  String get notifGoalMilestones => 'Goal Milestone Notifications';

  @override
  String get notifLunch => 'Lunch';

  @override
  String get notifMealReminders => 'Meal Reminders';

  @override
  String get notifMonday => 'Monday';

  @override
  String get notifOff => 'Off';

  @override
  String notifPickHelp(String meal) {
    return 'Remind me about $meal';
  }

  @override
  String get notifPlanSuggestions => 'New Plan Recommendations';

  @override
  String get notifProgressSummary => 'Progress Summary';

  @override
  String get notifRamadan => 'Ramadan';

  @override
  String notifRamadanOff(String city) {
    return 'Swap meal reminders for suhoor and iftar, timed to the sun in $city.';
  }

  @override
  String notifRamadanOn(String city) {
    return 'Suhoor an hour before dawn and iftar after sunset, for $city. No water reminders while fasting. Turn it off at Eid.';
  }

  @override
  String get notifRamadanUnavailable => 'Not available in this time zone yet.';

  @override
  String get notifSaturday => 'Saturday';

  @override
  String get notifSendTest => 'Send a test reminder';

  @override
  String notifSlotReminder(String meal) {
    return '$meal reminder';
  }

  @override
  String get notifSnack => 'Snack';

  @override
  String get notifSourceChosen => 'You set this';

  @override
  String get notifSourceObserved => 'From when you usually eat';

  @override
  String notifSourceSuggested(String region) {
    return 'Suggested for $region';
  }

  @override
  String get notifSunday => 'Sunday';

  @override
  String get notifTestNoPermission =>
      'Android is blocking notifications for Carbs AI. Turn them on in system settings, then try again.';

  @override
  String get notifTestSent => 'Sent — check your notifications.';

  @override
  String get notifTestUnavailable =>
      'Reminders could not start on this device.';

  @override
  String get notifThursday => 'Thursday';

  @override
  String get notifTimesIntro =>
      'Reminders land a little after you usually eat. Tap a time to change it — otherwise your diary sets it.';

  @override
  String get notifTuesday => 'Tuesday';

  @override
  String get notifUseDiaryTimes => 'Use my diary’s times';

  @override
  String get notifVoiceDeadpan => 'Deadpan';

  @override
  String get notifVoiceDeadpanBody => 'Dry humour from the avocado.';

  @override
  String get notifVoiceGentle => 'Gentle';

  @override
  String get notifVoiceGentleBody => 'Friendly and to the point.';

  @override
  String get notifVoiceMinimal => 'Minimal';

  @override
  String get notifVoiceMinimalBody => 'Just the essentials.';

  @override
  String get notifVoiceTitle => 'Notification voice';

  @override
  String get notifWater => 'Water reminders';

  @override
  String get notifWaterBody =>
      'Spread through the hours you usually eat, never closer together than an hour.';

  @override
  String notifWaterChip(int count) {
    return '$count water reminders a day';
  }

  @override
  String get notifWaterPerDay => 'A day';

  @override
  String get notifWednesday => 'Wednesday';

  @override
  String get notifWeighIn => 'Weekly weigh-in';

  @override
  String get notifWeighInBody =>
      'One reading a week is what the trend on Home is built from — daily weight swings too much to mean anything.';

  @override
  String get onboardingDemoEstimatedTotal => 'Estimated total';

  @override
  String get onboardingDemoExampleMeal => 'Example meal';

  @override
  String get onboardingDemoStep1Body => 'Or describe it in words. Both work.';

  @override
  String get onboardingDemoStep1Title => 'Snap your plate';

  @override
  String get onboardingDemoStep2Body =>
      'It finds each food and estimates the portion.';

  @override
  String get onboardingDemoStep2Title => 'CarbsAI reads it';

  @override
  String get onboardingDemoStep3Body => 'Calories and macros, food by food.';

  @override
  String get onboardingDemoStep3Title => 'Every item, with its numbers';

  @override
  String get onboardingDemoStep4Body =>
      'Correcting an estimate is always free.';

  @override
  String get onboardingDemoStep4Title => 'Wrong? Fix it in one tap';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingGetStartedTwoLine => 'Get\nStarted';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingPage1Body =>
      'Track your meals, monitor nutrients, and reach your health goals with AI-powered support.';

  @override
  String get onboardingPage1Title => 'Your Smart Nutrition Companion';

  @override
  String get onboardingPage2Body =>
      'Log calories, macros, water and activity — \nall in one place.';

  @override
  String get onboardingPage2Title => 'Track Everything That Matters';

  @override
  String get onboardingPage3Body =>
      'We help you choose healthier foods and enjoy tasty, nutritious meals for your well-being.';

  @override
  String get onboardingPage3Title => 'Your Health Journey \nStarts Here';

  @override
  String get onboardingSplashEating => 'Eating';

  @override
  String get onboardingSplashHealthy => 'healthy';

  @override
  String get onboardingSplashMadeEasy => 'made easy!';

  @override
  String get premiumAnnual => 'Annual';

  @override
  String get premiumAnnualPlan => 'Annual Plan';

  @override
  String get premiumCongrats => 'Congratulation!';

  @override
  String premiumCongratsBody(String plan) {
    return 'Congrats on upgrading to the $plan Premium plan! Enjoy your new features.';
  }

  @override
  String get premiumExplore => 'Exploring Premium Plan';

  @override
  String get premiumFeatureLogging => 'Photo, barcode and text logging';

  @override
  String get premiumFeatureMacros => 'Full macro and fibre breakdown';

  @override
  String get premiumFeatureScans => '300 AI meal scans a month';

  @override
  String get premiumFeatureTaste => 'Meal plans built around your taste';

  @override
  String get premiumFeatureTwoMonths => 'Two months free vs monthly';

  @override
  String get premiumGoWith => 'Go With Premium';

  @override
  String get premiumHeroBody =>
      'Smarter tracking. Deeper insights. Real results.';

  @override
  String get premiumHeroTitle => 'Take Nutrition to the Next Level';

  @override
  String get premiumMonthly => 'Monthly';

  @override
  String get premiumMonthlyPlan => 'Monthly Plan';

  @override
  String get premiumOfferBody =>
      'Unlock smarter nutrition with AI-powered tools.';

  @override
  String get premiumOfferHeadline => 'Everything, without the limits';

  @override
  String get premiumOneTimeOffer => 'One Time Offer';

  @override
  String get premiumPerMonth => '/Month';

  @override
  String get premiumPerYear => '/Year';

  @override
  String get premiumPrivacy => 'Privacy';

  @override
  String premiumRenewal(String price, String period) {
    return '$price $period, renewing automatically until you cancel. Cancel any time in your store account.';
  }

  @override
  String get premiumRestore => 'Restore Purchases';

  @override
  String premiumSubscribe(String price, String period) {
    return 'Subscribe · $price $period';
  }

  @override
  String get premiumTerms => 'Terms';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumUpgrade => 'Upgrade to Premium';

  @override
  String get profileDob => 'DOB';

  @override
  String get profileDobHelp => 'Date of birth';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileErrAge => 'You must be at least 13 to use Carbs AI.';

  @override
  String get profileErrDob => 'Check the date of birth.';

  @override
  String get profileErrHeightCm => 'Height must be between 80 and 250 cm.';

  @override
  String get profileErrHeightIn => 'Height must be between 32 and 98 in.';

  @override
  String get profileErrHeightNumber => 'Height must be a number.';

  @override
  String get profileErrName => 'Enter your name.';

  @override
  String get profileErrWeightKg => 'Weight must be between 25 and 350 kg.';

  @override
  String get profileErrWeightLb => 'Weight must be between 55 and 770 lb.';

  @override
  String get profileErrWeightNumber => 'Weight must be a number.';

  @override
  String get profileFemale => 'Female';

  @override
  String get profileGender => 'Gender';

  @override
  String get profileGoalNotSet => 'Not set yet — answer a few questions';

  @override
  String profileGoalSemantics(String detail) {
    return 'Goal and targets, $detail';
  }

  @override
  String get profileGoalTargets => 'Goal & targets';

  @override
  String profileHeight(String unit) {
    return 'Height ($unit)';
  }

  @override
  String get profileMale => 'Male';

  @override
  String get profileName => 'Name';

  @override
  String get profileNameHint => 'Full name';

  @override
  String get profileOther => 'Other';

  @override
  String get profilePreferNotToSay => 'Prefer not to say';

  @override
  String get profileSaveFailed => 'That could not be saved. Try again.';

  @override
  String get profileTapToChoose => 'Tap to choose';

  @override
  String get profileTitle => 'My Profile';

  @override
  String profileWeight(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get quizActivityAthlete => 'Extremely active';

  @override
  String get quizActivityAthleteDetail =>
      'Hard daily exercise, or a physical job';

  @override
  String get quizActivityLight => 'Lightly active';

  @override
  String get quizActivityLightDetail => 'Exercise 1-3 days a week';

  @override
  String get quizActivityModerate => 'Moderately active';

  @override
  String get quizActivityModerateDetail => 'Exercise 3-5 days a week';

  @override
  String get quizActivitySedentary => 'Not very active';

  @override
  String get quizActivitySedentaryDetail => 'Desk job, little or no exercise';

  @override
  String get quizActivityVery => 'Very active';

  @override
  String get quizActivityVeryDetail => 'Exercise 6-7 days a week';

  @override
  String get quizCaloriesADay => 'calories a day';

  @override
  String get quizDietAnything => 'No restrictions';

  @override
  String get quizDietKeto => 'Keto';

  @override
  String get quizDietLowCarb => 'Low carb';

  @override
  String get quizDietMediterranean => 'Mediterranean';

  @override
  String get quizDietVegan => 'Vegan';

  @override
  String get quizDietVegetarian => 'Vegetarian';

  @override
  String get quizDisclaimer => 'An estimate, not medical advice.';

  @override
  String get quizGenderAverage => 'We use an average';

  @override
  String get quizGenderFemale => 'Female';

  @override
  String get quizGenderMale => 'Male';

  @override
  String get quizGenderUnspecified => 'Prefer not to say';

  @override
  String quizGoalFloor(String floor) {
    return 'We won\'t set a goal below $floor kg — that\'s the bottom of the healthy range for your height.';
  }

  @override
  String get quizGoalGain => 'Gain weight';

  @override
  String get quizGoalLose => 'Lose weight';

  @override
  String get quizGoalMaintain => 'Maintain weight';

  @override
  String get quizLetsGo => 'Let\'s go';

  @override
  String get quizMacroCarbs => 'Carbs';

  @override
  String get quizMacroFat => 'Fat';

  @override
  String get quizMacroProtein => 'Protein';

  @override
  String get quizMotivationHealthier => 'Eat healthier';

  @override
  String get quizMotivationHealthierDetail => 'Better food, not less of it';

  @override
  String get quizMotivationLose => 'Lose weight';

  @override
  String get quizMotivationLoseDetail => 'Take it off and keep it off';

  @override
  String get quizMotivationMuscle => 'Build muscle';

  @override
  String get quizMotivationMuscleDetail => 'Eat enough to train hard';

  @override
  String get quizMotivationUnderstand => 'Understand my food';

  @override
  String get quizMotivationUnderstandDetail =>
      'See what is actually on the plate';

  @override
  String get quizObstacleConsistency => 'Staying consistent';

  @override
  String get quizObstacleEatingOut => 'Eating out and takeaways';

  @override
  String get quizObstaclePortions => 'Judging portion sizes';

  @override
  String get quizObstacleSnacking => 'Snacking between meals';

  @override
  String quizOnTrack(String weight, String date) {
    return 'On track for $weight kg by $date.';
  }

  @override
  String get quizPerWeek => 'per week';

  @override
  String get quizRecommended => 'Recommended';

  @override
  String get quizRemindNo => 'No thanks';

  @override
  String get quizRemindNoDetail => 'You can turn this on later';

  @override
  String get quizRemindYes => 'Yes, remind me';

  @override
  String get quizRemindYesDetail => 'Around your mealtimes';

  @override
  String get quizSoFar => 'so far ';

  @override
  String get quizStageAtRest => 'Burn at rest';

  @override
  String get quizStageBurn => 'Working out your burn';

  @override
  String get quizStageDailyTarget => 'Your daily target';

  @override
  String get quizStageMacroSplit => 'Protein · carbs · fat';

  @override
  String get quizStageMacros => 'Splitting the macros';

  @override
  String get quizStageReading => 'Reading your answers';

  @override
  String get quizStageTarget => 'Setting your target';

  @override
  String get quizStageWithMovement => 'With how you move';

  @override
  String get quizSubtitleActivity =>
      'Be honest rather than optimistic — this sets your whole target.';

  @override
  String get quizSubtitleAge => 'Energy needs fall gradually with age.';

  @override
  String get quizSubtitleBuilding =>
      'Working out what you burn, and what to eat.';

  @override
  String get quizSubtitleDiet =>
      'We will lead with a plan that suits how you eat.';

  @override
  String get quizSubtitleGender =>
      'Your body uses energy differently, so this changes the number.';

  @override
  String get quizSubtitleGoal =>
      'This decides whether your target sits above or below what you burn.';

  @override
  String get quizSubtitleGoalMinor =>
      'Under 18, your target is what your body needs to grow. We help you see what you eat, not cut it.';

  @override
  String get quizSubtitleGoalWeight =>
      'A steady pace is easier to keep than a fast one.';

  @override
  String get quizSubtitleHeight => 'Used only to work out your daily energy.';

  @override
  String get quizSubtitleMeals =>
      'Used to space out reminders, not to police anything.';

  @override
  String get quizSubtitleMotivation =>
      'So the plan we build answers the thing you actually came for.';

  @override
  String get quizSubtitleObstacle =>
      'Everyone has one. Yours decides the tip we leave you with.';

  @override
  String get quizSubtitlePlan =>
      'From your height, weight, age and how much you move.';

  @override
  String get quizSubtitleReminders =>
      'A quiet reminder around mealtimes. Off is fine.';

  @override
  String get quizSubtitleWeight =>
      'You can change this any time in your profile.';

  @override
  String get quizTipConsistency =>
      'Two meals logged keeps your streak. Missing one does not end it.';

  @override
  String get quizTipDefault => 'Scan a meal to get started.';

  @override
  String get quizTipEatingOut =>
      'No photo? Describe the meal instead — same result, no camera.';

  @override
  String get quizTipPortions =>
      'Use the portion buttons on a scan. An estimate you correct beats one you accept.';

  @override
  String get quizTipSnacking =>
      'Log the snack before you eat it — that is the one that gets forgotten.';

  @override
  String get quizTitleActivity => 'How active are you?';

  @override
  String get quizTitleAge => 'How old are you?';

  @override
  String get quizTitleBuilding => 'Building your plan';

  @override
  String get quizTitleDiet => 'How do you eat?';

  @override
  String get quizTitleGender => 'Tell us about you';

  @override
  String get quizTitleGoal => 'What is your goal?';

  @override
  String get quizTitleGoalWeight => 'Where are you heading?';

  @override
  String get quizTitleHeight => 'How tall are you?';

  @override
  String get quizTitleMeals => 'How many meals a day?';

  @override
  String get quizTitleMotivation => 'What brings you here?';

  @override
  String get quizTitleObstacle => 'What trips you up?';

  @override
  String get quizTitlePlan => 'Your daily plan';

  @override
  String get quizTitleReminders => 'Want a nudge?';

  @override
  String get quizTitleWeight => 'What do you weigh?';

  @override
  String get quizUnitGoalKg => 'kg goal';

  @override
  String get quizUnitPerDay => 'a day';

  @override
  String get quizUnitYears => 'years';

  @override
  String get quizUnitsToImperial => 'Use feet & pounds';

  @override
  String get quizUnitsToMetric => 'Use cm & kg';

  @override
  String get recapBody =>
      'Just your photos — no numbers about what you ate. Share it, or keep it for yourself.';

  @override
  String recapCardCounts(int plates, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$plates plates across $days days',
      one: '$plates plates across 1 day',
    );
    return '$_temp0';
  }

  @override
  String recapCardTitle(String month) {
    return '$month, on a plate';
  }

  @override
  String recapEmptyBody(int minimum, String month) {
    return 'Snap at least $minimum meals in $month and your recap appears here.';
  }

  @override
  String get recapEmptyTitle => 'Not enough plates yet';

  @override
  String recapEntryBody(String month) {
    return 'Your $month, on a plate — one card to share.';
  }

  @override
  String recapEntrySemantics(String month) {
    return 'Plate Recap. Your $month, on a plate.';
  }

  @override
  String recapHeadline(String month) {
    return 'Your $month, on a plate';
  }

  @override
  String get recapShare => 'Share';

  @override
  String get recapShareFailed => 'That could not be shared. Try again.';

  @override
  String recapShareText(String month) {
    return 'My $month, on a plate. Logged with Carbs AI.';
  }

  @override
  String get recapTagline => 'Snap. Log. Done.';

  @override
  String get recapTitle => 'Plate Recap';

  @override
  String get save => 'Save';

  @override
  String get scanAddPhoto => 'Add a photo';

  @override
  String get scanCameraStarting => 'The camera is still starting…';

  @override
  String get scanCaptureFailed => 'That photo could not be taken. Try again.';

  @override
  String get scanDescribeIt => 'Describe it';

  @override
  String get scanDisclosureAgree => 'Got it';

  @override
  String get scanDisclosureBody =>
      'To work out what is on your plate, the photo you take — or the description you type — is sent to our AI provider, OpenRouter, which routes it to OpenAI. The same happens with your targets and your answers when you build a meal plan.';

  @override
  String get scanDisclosureNotNow => 'Not now';

  @override
  String get scanDisclosurePrivacy =>
      'Your name, your email and your account are never sent with it. Nothing is used to train AI models. Barcode, search and typing a food in by hand never leave anything with the AI provider.';

  @override
  String get scanDisclosureTitle => 'Before your first scan';

  @override
  String get scanModeBarcode => 'AI Barcode';

  @override
  String get scanModeCamera => 'AI Camera';

  @override
  String get scanModeGallery => 'AI Gallery';

  @override
  String get scanNoteExampleFried => 'Fried in 2 tbsp oil';

  @override
  String get scanNoteExampleGhee => 'Cooked in ghee';

  @override
  String get scanNoteExampleHalf => 'Half of what you see';

  @override
  String get scanNoteExampleNoSugar => 'No sugar';

  @override
  String get scanNoteHint => 'Grilled, no oil…';

  @override
  String get scanNotePrompt => 'Add a note — oil, sauce, how it was cooked';

  @override
  String get scanNoteSubtitle =>
      'Oil, butter and sauce are invisible in a photo, and they are where the estimate usually goes wrong.';

  @override
  String get scanNoteTitle => 'What can’t the camera see?';

  @override
  String get scanPickFailed => 'That photo could not be opened.';

  @override
  String get scanReadFailed =>
      'We could not read that one. Try again, or describe your meal.';

  @override
  String get scanResultAddOil => '+ Oil or ghee';

  @override
  String get scanResultAddOilSemantics => 'Add a tablespoon of oil or ghee';

  @override
  String get scanResultAddToDiet => 'Add to My Diet';

  @override
  String get scanResultCalories => 'Calories';

  @override
  String get scanResultCarbs => 'Carbs';

  @override
  String get scanResultCheckThis => 'Check this';

  @override
  String get scanResultEmptyBarcode => 'Nothing found for that barcode';

  @override
  String get scanResultEmptyDescription => 'No food found in that description';

  @override
  String get scanResultEmptyHintBarcode =>
      'That product is not in the database yet. Try describing it in words, or search for it by name.';

  @override
  String get scanResultEmptyHintDescription =>
      'Try naming each food and roughly how much, for example \"two eggs and a slice of toast\".';

  @override
  String get scanResultEmptyHintPhoto =>
      'Try again with the plate filling more of the frame, or describe the meal in words.';

  @override
  String get scanResultEmptyHintSearch =>
      'Try a simpler name, like \"chicken breast\".';

  @override
  String get scanResultEmptyPhoto => 'No food found in that photo';

  @override
  String get scanResultEmptySearch => 'No food found';

  @override
  String get scanResultFat => 'Fat';

  @override
  String get scanResultFootnoteBarcode =>
      'From the product label — adjust the portion if you ate less.';

  @override
  String get scanResultFootnoteEstimate =>
      'AI estimate — adjust portions when you know better.';

  @override
  String get scanResultFootnoteSearch =>
      'From the USDA database — adjust the portion to what you ate.';

  @override
  String get scanResultGoPremium => 'Go Premium';

  @override
  String scanResultOilAdded(int spoons) {
    return 'Added $spoons tbsp. Tap again for more.';
  }

  @override
  String get scanResultOilPrompt =>
      'Cooked in more than the photo shows? 1 tbsp ≈ 120 kcal';

  @override
  String get scanResultProtein => 'Protein';

  @override
  String scanResultScansAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scans added.',
      one: '1 scan added.',
    );
    return '$_temp0';
  }

  @override
  String get scanResultTitleBarcode => 'Barcode';

  @override
  String get scanResultTitleDescribed => 'Described';

  @override
  String get scanResultTitleFood => 'Food';

  @override
  String get scanResultTitleScan => 'Scan';

  @override
  String scanResultWatchAd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Or watch an ad for $count scans',
      one: 'Or watch an ad for 1 scan',
    );
    return '$_temp0';
  }

  @override
  String get scanSearchFoods => 'Search foods';

  @override
  String get scanSourceFiles => 'Files';

  @override
  String get scanSourceFilesDetail => 'Downloads, folders, SD card';

  @override
  String get scanSourcePhotos => 'Photos';

  @override
  String get scanSourcePhotosDetail => 'Your camera roll';

  @override
  String get scanStageFinding => 'Finding the foods';

  @override
  String get scanStageNutrition => 'Working out the nutrition';

  @override
  String get scanStagePortions => 'Estimating portions';

  @override
  String get scanStagePreparing => 'Preparing your photo';

  @override
  String get scanTorchOff => 'Turn the flashlight off';

  @override
  String get scanTorchOn => 'Turn the flashlight on';

  @override
  String searchAddToDiet(int count) {
    return 'Add $count to My Diet';
  }

  @override
  String searchAddedSummary(int count, String calories) {
    return '$count added · $calories';
  }

  @override
  String get searchDescribeInstead => 'Describe it instead';

  @override
  String get searchDescribeInsteadSemantics => 'Describe this meal instead';

  @override
  String get searchDescribeNote =>
      'These databases are strongest on packaged and Western foods. For a home-cooked dish, describe it instead — that goes to the AI, which knows it.';

  @override
  String get searchHint => 'Search a food or brand';

  @override
  String searchNothingFound(String query) {
    return 'Nothing found for “$query”.';
  }

  @override
  String get searchRecentCaption =>
      'Foods you log often. Tap to add one again, or search for something else.';

  @override
  String get searchSourceCaption =>
      'Results come from USDA FoodData Central, the lab-analysed reference database. Packaged products are easier to find by barcode.';

  @override
  String get searchSuggestionsHeading => 'Try one of these';

  @override
  String searchTermSemantics(String term) {
    return 'Search $term';
  }

  @override
  String get searchTitle => 'Search Foods';

  @override
  String get settingsAccessUntil => 'Access until';

  @override
  String settingsBillingActive(String store) {
    return '$store handles billing. Cancel or change your plan there at any time — you keep premium until the end of the period you paid for.';
  }

  @override
  String get settingsBillingFree =>
      'Upgrade to unlock more scans, full nutrient analysis and premium diet plans.';

  @override
  String get settingsBillingQuestion => 'A billing question? ';

  @override
  String get settingsChangePassword => 'Change Password';

  @override
  String get settingsConfirmPassword => 'Confirm Password';

  @override
  String get settingsConfirmPasswordHint => 'Confirm New Password';

  @override
  String get settingsCurrentPassword => 'Current Password';

  @override
  String get settingsCurrentPasswordHint => 'Enter Current Password';

  @override
  String get settingsEmailUs => 'Email us';

  @override
  String get settingsErrConfirmPassword => 'Confirm your new password';

  @override
  String get settingsErrCurrentPassword => 'Enter your current password';

  @override
  String get settingsErrNewPassword => 'Enter a new password';

  @override
  String get settingsErrPasswordMismatch => 'Passwords do not match';

  @override
  String get settingsFavorite => 'Favorite';

  @override
  String get settingsFree => 'Free';

  @override
  String get settingsGoBack => 'Go Back';

  @override
  String get settingsLogOut => 'Log Out';

  @override
  String get settingsLogOutBody =>
      'Log out will remove your access to personalized tracking and saved data until you log back in.';

  @override
  String get settingsLogOutTitle => 'Are you sure you want \nto log out?';

  @override
  String settingsManageIn(String store) {
    return 'Manage in $store';
  }

  @override
  String get settingsManageOrCancel => 'Manage or Cancel';

  @override
  String settingsManageToast(String store) {
    return 'Open $store, then your account, then Subscriptions.';
  }

  @override
  String get settingsMore => 'More';

  @override
  String get settingsNewPassword => 'New Password';

  @override
  String get settingsNewPasswordHint => 'Enter Password';

  @override
  String get settingsNotification => 'Notification';

  @override
  String get settingsPasswordChanged => 'Password changed';

  @override
  String get settingsPasswordChangedBody =>
      'Congratulation! Your password \nhas been updated!';

  @override
  String get settingsPlan => 'Plan';

  @override
  String get settingsPrice => 'Price';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsRenews => 'Renews';

  @override
  String get settingsStatus => 'Status';

  @override
  String get settingsStatusActive => 'Active';

  @override
  String get settingsStatusCancelled => 'Cancelled';

  @override
  String get settingsStatusEndsSoon => 'Ends soon';

  @override
  String get settingsStatusExpired => 'Expired';

  @override
  String get settingsStatusNone => 'No subscription';

  @override
  String get settingsStoreApple => 'The App Store';

  @override
  String get settingsStoreGoogle => 'Google Play';

  @override
  String get settingsSubscription => 'Subscription';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get skip => 'Skip';

  @override
  String get tasteAvoidBeef => 'Beef';

  @override
  String get tasteAvoidDairy => 'Dairy';

  @override
  String get tasteAvoidEggs => 'Eggs';

  @override
  String get tasteAvoidGluten => 'Gluten';

  @override
  String get tasteAvoidNuts => 'Nuts';

  @override
  String get tasteAvoidPork => 'Pork';

  @override
  String get tasteAvoidSeafood => 'Seafood';

  @override
  String get tasteBuildFailed =>
      'The plan could not be built. Try again in a moment.';

  @override
  String get tasteBuildMyPlan => 'Build my plan';

  @override
  String get tasteCookEatingOut => 'Mostly eating out';

  @override
  String get tasteCookEatingOutDetail => 'Point me at good choices';

  @override
  String get tasteCookLikes => 'I like cooking';

  @override
  String get tasteCookLikesDetail => 'Time is not the constraint';

  @override
  String get tasteCookUnder15 => 'Under 15 min';

  @override
  String get tasteCookUnder15Detail => 'Quick things, mostly assembled';

  @override
  String get tasteCookUpTo30 => '15–30 min';

  @override
  String get tasteCookUpTo30Detail => 'A proper cook, but not a project';

  @override
  String get tasteCuisineEastAsian => 'East Asian';

  @override
  String get tasteCuisineLatin => 'Mexican & Latin';

  @override
  String get tasteCuisineMediterranean => 'Mediterranean';

  @override
  String get tasteCuisineMiddleEastern => 'Middle Eastern';

  @override
  String get tasteCuisineSouthAsian => 'South Asian';

  @override
  String get tasteCuisineWestern => 'Western';

  @override
  String get tasteEitherWay => 'Either way';

  @override
  String get tasteNext => 'Next';

  @override
  String get tasteNoLimit => 'No limit';

  @override
  String get tasteNotesDisclaimer =>
      'Written for your targets. It is a suggestion, not medical advice.';

  @override
  String get tasteNotesHint => 'e.g. no mushrooms · love Thai · big dinners';

  @override
  String get tasteNothing => 'Nothing';

  @override
  String get tasteOpenToAnything => 'Open to anything';

  @override
  String get tasteOr => 'or';

  @override
  String get tastePurposeEatBetter => 'Eating better';

  @override
  String get tastePurposeGain => 'Weight gain';

  @override
  String get tastePurposeLoss => 'Weight loss';

  @override
  String get tastePurposeMaintenance => 'Maintenance';

  @override
  String get tastePurposeMuscle => 'Building muscle';

  @override
  String get tasteSaveFailed =>
      'The plan was built but could not be saved. Try again.';

  @override
  String get tasteSkipBreakfast => 'I skip breakfast';

  @override
  String get tasteStageAddingUp => 'Adding up to';

  @override
  String tasteStageFor(String purpose) {
    return 'For $purpose';
  }

  @override
  String get tasteStageLeavingOut => 'Leaving out';

  @override
  String get tasteStageTaste => 'Reading your taste';

  @override
  String get tasteStageTime => 'Fitting your time';

  @override
  String get tasteSubAvoid => 'The plan will never include these.';

  @override
  String get tasteSubBuilding => 'From your taste, to your targets.';

  @override
  String get tasteSubCookTime => 'On a normal weekday.';

  @override
  String get tasteSubGridA => 'Tap as many as you like.';

  @override
  String get tasteSubGridB => 'A different corner of the map.';

  @override
  String get tasteSubNotes => 'Optional. What the pictures miss.';

  @override
  String get tasteSubPair => 'Tap the one you\'d rather eat.';

  @override
  String get tasteTitleAvoid => 'Anything to leave out?';

  @override
  String get tasteTitleBreakfast => 'Big breakfast, or light?';

  @override
  String get tasteTitleBuilding => 'Building your plan';

  @override
  String get tasteTitleCookTime => 'How much time to cook?';

  @override
  String get tasteTitleGridA => 'Tap what looks good';

  @override
  String get tasteTitleGridB => 'And these?';

  @override
  String get tasteTitleNotes => 'Anything else?';

  @override
  String get tasteTitlePrep => 'Cook it, or build it?';

  @override
  String get tasteTitleProtein => 'Meat, or plants?';

  @override
  String get tasteTitleSpice => 'Heat, or not?';

  @override
  String get tasteTitleStarch => 'Rice, or bread?';

  @override
  String get tasteWaiting => 'Writing your day — usually 15 to 20 seconds.';

  @override
  String get tasteWaitingLong => 'Taking longer than usual. Still working.';

  @override
  String get tryAgain => 'Try again';

  @override
  String waterAddSpoken(String amount) {
    return 'Add $amount of water';
  }

  @override
  String get waterLoadFailed => 'Could not load';

  @override
  String get waterTitle => 'Water';

  @override
  String get waterUndo => 'Undo last drink';

  @override
  String get weightAdd => 'Add';

  @override
  String get weightAtGoal => '7-day average · at your goal';

  @override
  String get weightAverage => '7-day average';

  @override
  String weightChange(String change, String unit) {
    return '$change $unit in 2 weeks';
  }

  @override
  String get weightEmpty =>
      'No readings yet. One a week is enough to see a direction.';

  @override
  String weightFromGoal(String amount, String unit) {
    return '7-day average · $amount $unit from your goal';
  }

  @override
  String get weightNotANumber => 'Enter your weight as a number.';

  @override
  String get weightRangeKg => 'Weight must be between 25 and 350 kg.';

  @override
  String get weightRangeLb => 'Weight must be between 55 and 770 lb.';

  @override
  String get weightSheetHint =>
      'First thing in the morning is the most comparable, but any time beats skipping it.';

  @override
  String get weightSteady => 'steady over 2 weeks';

  @override
  String get weightTitle => 'Weight';

  @override
  String get weightToday => 'Today\'s weight';

  @override
  String get weightUpdate => 'Update';

  @override
  String get weightUseKilograms => 'Use kilograms';

  @override
  String get weightUsePounds => 'Use pounds';

  @override
  String widgetCaption(String target) {
    return 'kcal left of $target';
  }

  @override
  String widgetMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals today',
      one: '1 meal today',
    );
    return '$_temp0';
  }

  @override
  String get widgetNothingYet => 'Nothing logged yet';

  @override
  String get widgetOpenToStart => 'Open the app to start';

  @override
  String get widgetSnap => 'Snap a meal';
}
