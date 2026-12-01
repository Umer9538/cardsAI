import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ur'),
  ];

  /// Deletes a logged activity
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get activityDelete;

  /// Sheet title when editing an activity
  ///
  /// In en, this message translates to:
  /// **'Edit activity'**
  String get activityEdit;

  /// Activity card with no entries
  ///
  /// In en, this message translates to:
  /// **'Nothing logged today.'**
  String get activityEmpty;

  /// Caption under the estimated energy field
  ///
  /// In en, this message translates to:
  /// **'An estimate from your weight and how long you went for. It is not added to your calorie budget.'**
  String get activityEstimateNote;

  /// Label of the kcal field in the activity sheet
  ///
  /// In en, this message translates to:
  /// **'Estimated energy'**
  String get activityEstimatedEnergy;

  /// Activity card when the read failed
  ///
  /// In en, this message translates to:
  /// **'Today\'s activity could not be loaded.'**
  String get activityLoadFailed;

  /// Button and sheet title for logging exercise
  ///
  /// In en, this message translates to:
  /// **'Log activity'**
  String get activityLog;

  /// Duration of one logged activity
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String activityMinutes(int minutes);

  /// Label above the minute choices
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get activityMinutesLabel;

  /// Screen-reader label of one logged activity
  ///
  /// In en, this message translates to:
  /// **'{name}, {minutes} minutes, {kcal} kilocalories'**
  String activityRowSpoken(String name, int minutes, int kcal);

  /// Heading of the activity card on Home
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTitle;

  /// Day's total exercise on the activity card
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {kcal} kcal'**
  String activityTotal(int minutes, int kcal);

  /// Chart card heading
  ///
  /// In en, this message translates to:
  /// **'Calorie Trends'**
  String get analysisCalorieTrends;

  /// Macro tile
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get analysisCarbs;

  /// Consistency insight
  ///
  /// In en, this message translates to:
  /// **'A good half of the window is covered.'**
  String get analysisConsistencyHalf;

  /// Consistency insight
  ///
  /// In en, this message translates to:
  /// **'Most days are missing meals, so the averages above run low.'**
  String get analysisConsistencyLow;

  /// Consistency insight
  ///
  /// In en, this message translates to:
  /// **'Most days have a full picture. That is what makes the numbers worth reading.'**
  String get analysisConsistencyMost;

  /// Consistency insight
  ///
  /// In en, this message translates to:
  /// **'No days with a full picture yet.'**
  String get analysisConsistencyNone;

  /// Chart legend, daily view
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day over by more than {kcal} kcal} other{{count} days over by more than {kcal} kcal}}'**
  String analysisDaysOverBudget(int count, int kcal);

  /// Chart legend, daily view
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day under goal} other{{count} days under goal}}'**
  String analysisDaysUnderGoal(int count);

  /// Macro tile
  ///
  /// In en, this message translates to:
  /// **'Fats'**
  String get analysisFats;

  /// Card heading: days with two or more meals logged
  ///
  /// In en, this message translates to:
  /// **'Days With a Full Picture'**
  String get analysisFullPicture;

  /// Hero card body: average calories over logged days
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{calories} kcal a day across 1 logged day.} other{{calories} kcal a day across {days} logged days.}}'**
  String analysisHeroBody(int calories, int days);

  /// Hero card body before anything is logged
  ///
  /// In en, this message translates to:
  /// **'Track trends. Spot patterns. Crush your goals.'**
  String get analysisHeroEmpty;

  /// Hero card heading on Analysis
  ///
  /// In en, this message translates to:
  /// **'Your Nutrition Analysis'**
  String get analysisHeroTitle;

  /// Label above the logging-method split
  ///
  /// In en, this message translates to:
  /// **'How you logged it'**
  String get analysisHowLogged;

  /// Macro insight on target
  ///
  /// In en, this message translates to:
  /// **'Your split is close to your plan.'**
  String get analysisMacroClose;

  /// Card heading
  ///
  /// In en, this message translates to:
  /// **'Macro Distribution'**
  String get analysisMacroDistribution;

  /// Macro insight with nothing logged
  ///
  /// In en, this message translates to:
  /// **'Log a few meals to see your split.'**
  String get analysisMacroEmpty;

  /// Macro insight; macro is a lower-case macro name
  ///
  /// In en, this message translates to:
  /// **'Running {points} points over your plan on {macro}.'**
  String analysisMacroOver(int points, String macro);

  /// Macro insight with no target
  ///
  /// In en, this message translates to:
  /// **'Your macro split across this period.'**
  String get analysisMacroSplit;

  /// Macro insight; macro is a lower-case macro name
  ///
  /// In en, this message translates to:
  /// **'Running {points} points under your plan on {macro}.'**
  String analysisMacroUnder(int points, String macro);

  /// Empty chart
  ///
  /// In en, this message translates to:
  /// **'Nothing logged in this period yet.'**
  String get analysisNoDataPeriod;

  /// Empty habits card
  ///
  /// In en, this message translates to:
  /// **'Nothing logged in this window yet.'**
  String get analysisNoDataWindow;

  /// Macro name mid-sentence
  ///
  /// In en, this message translates to:
  /// **'carbs'**
  String get analysisNounCarbs;

  /// Macro name mid-sentence
  ///
  /// In en, this message translates to:
  /// **'fat'**
  String get analysisNounFat;

  /// Macro name mid-sentence
  ///
  /// In en, this message translates to:
  /// **'protein'**
  String get analysisNounProtein;

  /// Beside the big count: '3 of 7'
  ///
  /// In en, this message translates to:
  /// **'of {window}'**
  String analysisOfWindow(int window);

  /// Analysis period tab
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get analysisPeriodDaily;

  /// Analysis period tab
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get analysisPeriodMonthly;

  /// Analysis period tab
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get analysisPeriodWeekly;

  /// Chart legend, weekly/monthly view
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 period over by more than {kcal} kcal} other{{count} periods over by more than {kcal} kcal}}'**
  String analysisPeriodsOverBudget(int count, int kcal);

  /// Chart legend, weekly/monthly view
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 period under goal} other{{count} periods under goal}}'**
  String analysisPeriodsUnderGoal(int count);

  /// Macro tile
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get analysisProtein;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get analysisSlotBreakfast;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get analysisSlotDinner;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get analysisSlotLunch;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get analysisSlotSnack;

  /// Logging method
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get analysisSourceBarcode;

  /// Logging method
  ///
  /// In en, this message translates to:
  /// **'Described'**
  String get analysisSourceDescribed;

  /// Logging method
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get analysisSourcePhoto;

  /// Logging method
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get analysisSourceSearch;

  /// Top bar of the Analysis tab
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get analysisTitle;

  /// Card heading: energy by meal and logging method
  ///
  /// In en, this message translates to:
  /// **'Where It Comes From'**
  String get analysisWhereFrom;

  /// No description provided for @authBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get authBackToLogin;

  /// Spoken label of a primary button while busy
  ///
  /// In en, this message translates to:
  /// **'{label}, working'**
  String authButtonWorking(String label);

  /// No description provided for @authCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent to {email}.'**
  String authCodeSent(String email);

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPassword;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Confirm Password'**
  String get authConfirmPasswordHint;

  /// No description provided for @authConfirmPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get authConfirmPasswordPrompt;

  /// No description provided for @authContinueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueApple;

  /// No description provided for @authContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueGoogle;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Your Account'**
  String get authCreateAccount;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Email'**
  String get authEmailHint;

  /// No description provided for @authEnterAPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get authEnterAPassword;

  /// No description provided for @authEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get authEnterEmail;

  /// No description provided for @authEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get authEnterFullName;

  /// No description provided for @authEnterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new password'**
  String get authEnterNewPassword;

  /// No description provided for @authEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authEnterPassword;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPasswordLink;

  /// No description provided for @authForgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No worries! Enter your email, and we’ll \nsend you a reset link.'**
  String get authForgotSubtitle;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Your Password?'**
  String get authForgotTitle;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullName;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Full Name'**
  String get authFullNameHint;

  /// No description provided for @authGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authGenericError;

  /// Footer sentence; the tappable 'Log In' follows. Keep the trailing space
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get authHaveAccount;

  /// Spoken label of the eye button
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get authLogIn;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get authNewPassword;

  /// No description provided for @authNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter New Password'**
  String get authNewPasswordHint;

  /// Footer sentence; the tappable 'Sign Up' follows. Keep the trailing space
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account? '**
  String get authNoAccount;

  /// No description provided for @authNoCode.
  ///
  /// In en, this message translates to:
  /// **'Didn’t receive code?'**
  String get authNoCode;

  /// Divider between the form and the social sign-in buttons
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get authOr;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get authPasswordChanged;

  /// No description provided for @authPasswordChangedBody.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated! You can now log in with your new credentials.'**
  String get authPasswordChangedBody;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get authPasswordHint;

  /// No description provided for @authPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsDontMatch;

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendCode;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPassword;

  /// No description provided for @authResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password to regain access\nto your account.'**
  String get authResetSubtitle;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get authResetTitle;

  /// Password checklist
  ///
  /// In en, this message translates to:
  /// **'Not a commonly used password'**
  String get authRuleCommon;

  /// No description provided for @authRuleCommonError.
  ///
  /// In en, this message translates to:
  /// **'That password is too common — pick something less guessable'**
  String get authRuleCommonError;

  /// Password checklist
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String authRuleLength(int count);

  /// No description provided for @authRuleLengthError.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters'**
  String authRuleLengthError(int count);

  /// Password checklist
  ///
  /// In en, this message translates to:
  /// **'Does not contain your name or email'**
  String get authRulePersonal;

  /// No description provided for @authRulePersonalError.
  ///
  /// In en, this message translates to:
  /// **'Do not use your name or email in your password'**
  String get authRulePersonalError;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get authSendResetLink;

  /// Spoken label of the eye button
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUp;

  /// Password strength meter
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get authStrengthFair;

  /// Password strength meter
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get authStrengthGood;

  /// Password strength meter
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get authStrengthStrong;

  /// Password strength meter
  ///
  /// In en, this message translates to:
  /// **'Too weak'**
  String get authStrengthTooWeak;

  /// Password strength meter
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get authStrengthWeak;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'Eat better. Get back on track.'**
  String get authTagline;

  /// No description provided for @authVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get authVerify;

  /// No description provided for @authVerifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we’ve sent to\n{email}'**
  String authVerifySubtitle(String email);

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Email Address'**
  String get authVerifyTitle;

  /// Carbs AI is the brand; do not translate
  ///
  /// In en, this message translates to:
  /// **'Welcome Back to Carbs AI'**
  String get authWelcomeBack;

  /// Spoken label of the back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Barcode reader: camera permission refused
  ///
  /// In en, this message translates to:
  /// **'Carbs AI needs camera access to read a barcode. You can turn it on in Settings.'**
  String get barcodeCameraDenied;

  /// Typed barcode validation
  ///
  /// In en, this message translates to:
  /// **'Digits only.'**
  String get barcodeDigitsOnly;

  /// Typed barcode sheet subtitle
  ///
  /// In en, this message translates to:
  /// **'The digits printed under the bars.'**
  String get barcodeEntryHint;

  /// Typed barcode sheet title
  ///
  /// In en, this message translates to:
  /// **'Enter the barcode'**
  String get barcodeEntryTitle;

  /// Typed barcode validation: bad check digit
  ///
  /// In en, this message translates to:
  /// **'That is not a valid barcode — check the digits.'**
  String get barcodeInvalid;

  /// Typed barcode validation: wrong length
  ///
  /// In en, this message translates to:
  /// **'A barcode is 8, 12, 13 or 14 digits.'**
  String get barcodeLengths;

  /// Typed barcode sheet submit button
  ///
  /// In en, this message translates to:
  /// **'Look it up'**
  String get barcodeLookUp;

  /// Barcode mode instruction (one line)
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a product barcode.'**
  String get barcodePointCamera;

  /// Barcode reader: failed to start
  ///
  /// In en, this message translates to:
  /// **'The scanner could not start. Try a photo instead.'**
  String get barcodeScannerFailed;

  /// Barcode mode while the reader starts
  ///
  /// In en, this message translates to:
  /// **'Starting the reader…'**
  String get barcodeStarting;

  /// Barcode mode button opening the typed-barcode sheet
  ///
  /// In en, this message translates to:
  /// **'Type the number'**
  String get barcodeTypeNumber;

  /// Barcode reader: device unsupported
  ///
  /// In en, this message translates to:
  /// **'This device cannot scan barcodes.'**
  String get barcodeUnsupported;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// Describe screen submit button
  ///
  /// In en, this message translates to:
  /// **'Analyse'**
  String get describeAnalyse;

  /// Describe screen error when the field is empty
  ///
  /// In en, this message translates to:
  /// **'Describe what you ate.'**
  String get describeEmpty;

  /// Tappable example meal description; fills the field
  ///
  /// In en, this message translates to:
  /// **'Two slices of pepperoni pizza and a side salad with ranch'**
  String get describeExample1;

  /// Tappable example meal description; fills the field
  ///
  /// In en, this message translates to:
  /// **'Large flat white and a blueberry muffin'**
  String get describeExample2;

  /// Tappable example meal description; fills the field
  ///
  /// In en, this message translates to:
  /// **'Chicken burrito, no rice, extra guacamole'**
  String get describeExample3;

  /// Heading above example meal descriptions
  ///
  /// In en, this message translates to:
  /// **'Try something like'**
  String get describeExamplesHeading;

  /// Describe screen text field hint
  ///
  /// In en, this message translates to:
  /// **'e.g. two eggs on toast with butter'**
  String get describeHint;

  /// Describe screen intro
  ///
  /// In en, this message translates to:
  /// **'Say what you ate, in your own words. The more detail — how much, how it was cooked, what was on it — the closer the estimate.'**
  String get describeIntro;

  /// Top bar of the describe-a-meal screen
  ///
  /// In en, this message translates to:
  /// **'Describe'**
  String get describeTitle;

  /// Plan detail CTA
  ///
  /// In en, this message translates to:
  /// **'Add to My Diet'**
  String get dietAddToMine;

  /// Plan meal button after logging
  ///
  /// In en, this message translates to:
  /// **'Added to today'**
  String get dietAddedToday;

  /// Row that opens the taste quiz
  ///
  /// In en, this message translates to:
  /// **'A 50-second quiz — tap what looks good'**
  String get dietBuildCardBody;

  /// Row that opens the taste quiz
  ///
  /// In en, this message translates to:
  /// **'Build a plan around your taste'**
  String get dietBuildCardTitle;

  /// Tag and heading on a plan built from the taste quiz
  ///
  /// In en, this message translates to:
  /// **'Built for you'**
  String get dietBuiltForYou;

  /// Caption under the example day; calories is a formatted figure like '1,850 kcal'
  ///
  /// In en, this message translates to:
  /// **'About {calories} as written — scale the portions to your own day.'**
  String dietDayCaption(String calories);

  /// Plan detail section heading
  ///
  /// In en, this message translates to:
  /// **'A Day on This Plan'**
  String get dietDayTitle;

  /// Rule row: foods to eat
  ///
  /// In en, this message translates to:
  /// **'Eat'**
  String get dietEat;

  /// My Diets empty state
  ///
  /// In en, this message translates to:
  /// **'Start a personalized diet to make tracking even easier.'**
  String get dietEmptyBody;

  /// My Diets empty state
  ///
  /// In en, this message translates to:
  /// **'No Diet Plans Yet.'**
  String get dietEmptyTitle;

  /// Goal card heading on plan detail
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get dietGoal;

  /// Hero card body on Diets
  ///
  /// In en, this message translates to:
  /// **'Personalized plans to match your goals and lifestyle.'**
  String get dietHeroBody;

  /// Hero card heading on Diets
  ///
  /// In en, this message translates to:
  /// **'Explore Diet Plans'**
  String get dietHeroTitle;

  /// Plan detail section heading
  ///
  /// In en, this message translates to:
  /// **'How It Works'**
  String get dietHowItWorks;

  /// Rule row: foods to limit
  ///
  /// In en, this message translates to:
  /// **'Keep low'**
  String get dietKeepLow;

  /// Toast when logging a plan's meal fails
  ///
  /// In en, this message translates to:
  /// **'That could not be logged. Try again.'**
  String get dietLogFailed;

  /// Plan meal button
  ///
  /// In en, this message translates to:
  /// **'Log this meal'**
  String get dietLogThisMeal;

  /// Macro tile on plan detail
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get dietMacroCalories;

  /// Macro tile on plan detail
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get dietMacroCarbs;

  /// Macro tile on plan detail
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get dietMacroFat;

  /// Macro tile on plan detail
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get dietMacroProtein;

  /// Toast after logging a plan's meal
  ///
  /// In en, this message translates to:
  /// **'{title} logged.'**
  String dietMealLogged(String title);

  /// Spoken label of Something else
  ///
  /// In en, this message translates to:
  /// **'Build a different plan from the same answers'**
  String get dietRebuildSemantics;

  /// Plan detail CTA
  ///
  /// In en, this message translates to:
  /// **'Remove from My Diet'**
  String get dietRemoveFromMine;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get dietSlotBreakfast;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get dietSlotDinner;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get dietSlotLunch;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get dietSlotSnack;

  /// Button: another plan from the same answers
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get dietSomethingElse;

  /// Under Something else
  ///
  /// In en, this message translates to:
  /// **'Same answers, a different day'**
  String get dietSomethingElseBody;

  /// Diets tab
  ///
  /// In en, this message translates to:
  /// **'All Diets'**
  String get dietTabAll;

  /// Diets tab
  ///
  /// In en, this message translates to:
  /// **'My Diets'**
  String get dietTabMine;

  /// Top bar of the Diets tab
  ///
  /// In en, this message translates to:
  /// **'Diets'**
  String get dietTitle;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Correction sheet: calories field label
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get editCalories;

  /// Correction sheet: carbs field label
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get editCarbs;

  /// Correction sheet: fat field label
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get editFat;

  /// Correction sheet: food name field label
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get editFood;

  /// Screen-reader label of a household-measure chip
  ///
  /// In en, this message translates to:
  /// **'{measure}, {grams} grams'**
  String editMeasureSemantics(String measure, int grams);

  /// Correction sheet: hint in an empty weight field
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get editOptional;

  /// Correction sheet: protein field label
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get editProtein;

  /// Correction sheet note under the weight field
  ///
  /// In en, this message translates to:
  /// **'Changing the weight rescales the numbers below.'**
  String get editRescaleNote;

  /// Correction sheet subtitle
  ///
  /// In en, this message translates to:
  /// **'Change anything the scan got wrong. Nothing here is guesswork once you have edited it.'**
  String get editSubtitle;

  /// Correction sheet title
  ///
  /// In en, this message translates to:
  /// **'Fix this item'**
  String get editTitle;

  /// Correction sheet: weight field label
  ///
  /// In en, this message translates to:
  /// **'Weight (g)'**
  String get editWeight;

  /// Favourites empty state body
  ///
  /// In en, this message translates to:
  /// **'Quick access to your most-loved items makes logging even faster.'**
  String get favoritesEmptyBody;

  /// Favourites empty state heading
  ///
  /// In en, this message translates to:
  /// **'No Favorites Yet.'**
  String get favoritesEmptyTitle;

  /// Favourites screen title
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favoritesTitle;

  /// No description provided for @healthChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get healthChecking;

  /// No description provided for @healthCorrections.
  ///
  /// In en, this message translates to:
  /// **'Corrections follow. Fix a portion here and the figure in {store} is replaced, not added to. Remove a meal here and it comes out of {store} too.'**
  String healthCorrections(String store);

  /// No description provided for @healthGetConnect.
  ///
  /// In en, this message translates to:
  /// **'Get Health Connect'**
  String get healthGetConnect;

  /// No description provided for @healthGlucoseBody.
  ///
  /// In en, this message translates to:
  /// **'If a CGM or meter app writes to {store}, each meal shows your glucose just before it and at its highest in the three hours after. Read on your phone, never uploaded. Not medical advice.'**
  String healthGlucoseBody(String store);

  /// No description provided for @healthGlucoseDenied.
  ///
  /// In en, this message translates to:
  /// **'Carbsai was not allowed to read glucose. You can change that in the {store} app.'**
  String healthGlucoseDenied(String store);

  /// No description provided for @healthGlucoseToggle.
  ///
  /// In en, this message translates to:
  /// **'Glucose after meals'**
  String get healthGlucoseToggle;

  /// No description provided for @healthNeedsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Health Connect is out of date on this phone.'**
  String get healthNeedsUpdate;

  /// No description provided for @healthNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Health Connect is not on this phone yet. It is a free Google app, and it is where Android keeps health data.'**
  String get healthNotInstalled;

  /// No description provided for @healthOffBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing new is written. What is already in {store} stays there — it is your data, in your health app, and this app does not get to delete it. Remove it in {store} itself, where you can see exactly what is going.'**
  String healthOffBody(String store);

  /// No description provided for @healthOffHeading.
  ///
  /// In en, this message translates to:
  /// **'Turning it off'**
  String get healthOffHeading;

  /// No description provided for @healthPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Carbsai was not given permission to write to {store}. You can change that in the {store} app.'**
  String healthPermissionDenied(String store);

  /// No description provided for @healthReadsNothing.
  ///
  /// In en, this message translates to:
  /// **'Carbsai reads nothing from your health data unless you turn on Glucose after meals, and then only blood glucose. Nothing written or read here leaves your phone.'**
  String get healthReadsNothing;

  /// No description provided for @healthStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Your diary stays in Carbsai.'**
  String get healthStatusOff;

  /// No description provided for @healthStatusOn.
  ///
  /// In en, this message translates to:
  /// **'Your diary is being copied into {store}.'**
  String healthStatusOn(String store);

  /// No description provided for @healthUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This device has no health store to write to.'**
  String get healthUnsupported;

  /// No description provided for @healthUpdateConnect.
  ///
  /// In en, this message translates to:
  /// **'Update Health Connect'**
  String get healthUpdateConnect;

  /// No description provided for @healthWatchAppsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Samsung Health, Fitbit, Zepp and the other Wear OS trackers'**
  String get healthWatchAppsAndroid;

  /// No description provided for @healthWatchAppsIos.
  ///
  /// In en, this message translates to:
  /// **'Apple Watch apps and complications that read Health'**
  String get healthWatchAppsIos;

  /// No description provided for @healthWatchBody.
  ///
  /// In en, this message translates to:
  /// **'Watches read {store} rather than Carbsai, so whatever you wear picks the data up from there: {apps}. Carbsai has no watch app of its own yet.'**
  String healthWatchBody(String store, String apps);

  /// No description provided for @healthWatchHeading.
  ///
  /// In en, this message translates to:
  /// **'Seeing it on a watch'**
  String get healthWatchHeading;

  /// No description provided for @healthWhatBody.
  ///
  /// In en, this message translates to:
  /// **'Every meal you log, with its calories, carbohydrates, protein, fat, fibre and sugar. Water, your weight, and any exercise you log by hand. Nothing else — not your photos, not your plans, not what you typed into the quiz.'**
  String get healthWhatBody;

  /// No description provided for @healthWhatHeading.
  ///
  /// In en, this message translates to:
  /// **'What gets written'**
  String get healthWhatHeading;

  /// Health sync switch
  ///
  /// In en, this message translates to:
  /// **'Write to {store}'**
  String healthWriteTo(String store);

  /// Heading of the calorie ring card
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get homeCalories;

  /// Under the number in the calorie ring; short
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get homeCaloriesLeft;

  /// Under the number in the calorie ring when over target; short
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get homeCaloriesOver;

  /// Toast when the shutter is pressed with no camera
  ///
  /// In en, this message translates to:
  /// **'The camera is not ready yet. Try again in a moment.'**
  String get homeCameraNotReady;

  /// Macro card label on Home
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get homeCarbs;

  /// Section heading on Home
  ///
  /// In en, this message translates to:
  /// **'Count Your Daily Calories'**
  String get homeCountCalories;

  /// Short weekday in the week strip
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get homeDayFri;

  /// Short weekday in the week strip; cell is 44pt wide
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get homeDayMon;

  /// Short weekday in the week strip
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get homeDaySat;

  /// Short weekday in the week strip
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get homeDaySun;

  /// Short weekday in the week strip
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get homeDayThu;

  /// Short weekday in the week strip
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get homeDayTue;

  /// Short weekday in the week strip
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get homeDayWed;

  /// Toast when account deletion fails
  ///
  /// In en, this message translates to:
  /// **'Your account could not be deleted. Please try again.'**
  String get homeDeleteAccountFailed;

  /// Section heading above the featured plan on Home
  ///
  /// In en, this message translates to:
  /// **'Diet Plan'**
  String get homeDietPlan;

  /// Label before grams on Home's fat/fibre line
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get homeFat;

  /// Label before grams on Home's fat/fibre line
  ///
  /// In en, this message translates to:
  /// **'Fibre'**
  String get homeFibre;

  /// Spoken label of the crown button on Home
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get homeGoPremium;

  /// Greeting between noon and 17:00
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get homeGoodAfternoon;

  /// Greeting after 17:00
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get homeGoodEvening;

  /// Greeting before noon
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get homeGoodMorning;

  /// Toast after 'Same as last time' logged a meal
  ///
  /// In en, this message translates to:
  /// **'Logged: {name}.'**
  String homeLoggedMeal(String name);

  /// Empty diary on Home
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet. Tap the scan button to add a meal.'**
  String get homeMealsEmpty;

  /// Toast after 'Same as last time' from a reminder finds no previous meal
  ///
  /// In en, this message translates to:
  /// **'Nothing to repeat yet. Snap this one instead.'**
  String get homeNothingToRepeat;

  /// Screen-reader label of an unread notification
  ///
  /// In en, this message translates to:
  /// **'Unread. {text}'**
  String homeNotificationUnread(String text);

  /// Title of the notifications screen and spoken label of the bell on Home
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// Empty notifications title
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get homeNotificationsEmpty;

  /// Empty notifications subtitle; sits in a narrow two-line box
  ///
  /// In en, this message translates to:
  /// **'Your healthy habits are on track—keep it up!'**
  String get homeNotificationsEmptyBody;

  /// Macro card label on Home
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get homeProtein;

  /// Dialog body for a past day; name is the meal's name
  ///
  /// In en, this message translates to:
  /// **'{name} will be taken off that day\'s total.'**
  String homeRemoveMealBodyThatDay(String name);

  /// Dialog body; name is the meal's name
  ///
  /// In en, this message translates to:
  /// **'{name} will be taken off today\'s total.'**
  String homeRemoveMealBodyToday(String name);

  /// Dialog button that keeps the meal
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get homeRemoveMealKeep;

  /// Dialog button that removes the meal
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get homeRemoveMealRemove;

  /// Dialog title when long-pressing a meal
  ///
  /// In en, this message translates to:
  /// **'Remove this meal?'**
  String get homeRemoveMealTitle;

  /// Restore purchases succeeded
  ///
  /// In en, this message translates to:
  /// **'Your subscription is active again.'**
  String get homeRestoreActive;

  /// Toast while restoring purchases
  ///
  /// In en, this message translates to:
  /// **'Checking for previous purchases…'**
  String get homeRestoreChecking;

  /// Restore purchases found nothing
  ///
  /// In en, this message translates to:
  /// **'No previous purchase found on this account.'**
  String get homeRestoreNone;

  /// Restore purchases could not reach the store
  ///
  /// In en, this message translates to:
  /// **'We could not reach the store. Try again in a moment.'**
  String get homeRestoreUnreachable;

  /// Toast after logging a scan as a favourite
  ///
  /// In en, this message translates to:
  /// **'{name} saved to favourites.'**
  String homeSavedToFavourites(String name);

  /// Logging streak beside the greeting; only shown from 2 days
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String homeStreak(int count);

  /// Heading of the day's meals
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// Screen-reader label of the bell with unread count
  ///
  /// In en, this message translates to:
  /// **'{label}, {count} unread'**
  String homeUnreadSpoken(String label, int count);

  /// Heading of the day's meals
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get homeYesterday;

  /// Always written in Arabic, so an Arabic reader can find it
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// Always written in English, so an English reader can find it
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Caption under the language picker
  ///
  /// In en, this message translates to:
  /// **'Food names from the database and the AI stay in English.'**
  String get languageNote;

  /// Settings row that opens the language picker
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSetting;

  /// Language option: follow the device
  ///
  /// In en, this message translates to:
  /// **'Phone\'s language'**
  String get languageSystem;

  /// Always written in Urdu, so an Urdu reader can find it
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get languageUrdu;

  /// Meal sheet button that logs the same meal now
  ///
  /// In en, this message translates to:
  /// **'Log again'**
  String get mealLogAgain;

  /// Toast when logging a meal fails
  ///
  /// In en, this message translates to:
  /// **'That could not be logged. Try again.'**
  String get mealLogFailed;

  /// Toast when saving a meal edit fails
  ///
  /// In en, this message translates to:
  /// **'That could not be saved. Try again.'**
  String get mealSaveFailed;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealSlotBreakfast;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealSlotDinner;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealSlotLunch;

  /// Meal slot
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealSlotSnack;

  /// No description provided for @moreDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get moreDelete;

  /// No description provided for @moreDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get moreDeleteAccount;

  /// No description provided for @moreDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove your data and close your Carbs AI account.'**
  String get moreDeleteBody;

  /// No description provided for @moreDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want \nto delete account?'**
  String get moreDeleteTitle;

  /// No description provided for @moreEmailSupport.
  ///
  /// In en, this message translates to:
  /// **'Email Support'**
  String get moreEmailSupport;

  /// No description provided for @moreHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get moreHelp;

  /// No description provided for @morePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get morePrivacy;

  /// No description provided for @moreTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get moreTerms;

  /// Shown when no mail app could be opened
  ///
  /// In en, this message translates to:
  /// **'Write to {email}'**
  String moreWriteTo(String email);

  /// Spoken label of the Analysis tab
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get navAnalysis;

  /// Spoken label of the Diets tab
  ///
  /// In en, this message translates to:
  /// **'Diet plans'**
  String get navDiets;

  /// Spoken label of the Home tab
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Spoken label of the Scan button in the tab bar
  ///
  /// In en, this message translates to:
  /// **'Scan a meal'**
  String get navScan;

  /// Spoken label of the Settings tab
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @notifBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get notifBreakfast;

  /// No description provided for @notifDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get notifDinner;

  /// No description provided for @notifFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get notifFriday;

  /// No description provided for @notifGoalMilestones.
  ///
  /// In en, this message translates to:
  /// **'Goal Milestone Notifications'**
  String get notifGoalMilestones;

  /// No description provided for @notifLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get notifLunch;

  /// No description provided for @notifMealReminders.
  ///
  /// In en, this message translates to:
  /// **'Meal Reminders'**
  String get notifMealReminders;

  /// No description provided for @notifMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get notifMonday;

  /// Caption under a meal reminder that is switched off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notifOff;

  /// Time picker heading; meal is lowercase in English
  ///
  /// In en, this message translates to:
  /// **'Remind me about {meal}'**
  String notifPickHelp(String meal);

  /// No description provided for @notifPlanSuggestions.
  ///
  /// In en, this message translates to:
  /// **'New Plan Recommendations'**
  String get notifPlanSuggestions;

  /// No description provided for @notifProgressSummary.
  ///
  /// In en, this message translates to:
  /// **'Progress Summary'**
  String get notifProgressSummary;

  /// No description provided for @notifRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get notifRamadan;

  /// No description provided for @notifRamadanOff.
  ///
  /// In en, this message translates to:
  /// **'Swap meal reminders for suhoor and iftar, timed to the sun in {city}.'**
  String notifRamadanOff(String city);

  /// No description provided for @notifRamadanOn.
  ///
  /// In en, this message translates to:
  /// **'Suhoor an hour before dawn and iftar after sunset, for {city}. No water reminders while fasting. Turn it off at Eid.'**
  String notifRamadanOn(String city);

  /// No description provided for @notifRamadanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available in this time zone yet.'**
  String get notifRamadanUnavailable;

  /// No description provided for @notifSaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get notifSaturday;

  /// No description provided for @notifSendTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get notifSendTest;

  /// Spoken label of a meal reminder's switch
  ///
  /// In en, this message translates to:
  /// **'{meal} reminder'**
  String notifSlotReminder(String meal);

  /// No description provided for @notifSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get notifSnack;

  /// No description provided for @notifSourceChosen.
  ///
  /// In en, this message translates to:
  /// **'You set this'**
  String get notifSourceChosen;

  /// No description provided for @notifSourceObserved.
  ///
  /// In en, this message translates to:
  /// **'From when you usually eat'**
  String get notifSourceObserved;

  /// No description provided for @notifSourceSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested for {region}'**
  String notifSourceSuggested(String region);

  /// No description provided for @notifSunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get notifSunday;

  /// No description provided for @notifTestNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Android is blocking notifications for Carbs AI. Turn them on in system settings, then try again.'**
  String get notifTestNoPermission;

  /// No description provided for @notifTestSent.
  ///
  /// In en, this message translates to:
  /// **'Sent — check your notifications.'**
  String get notifTestSent;

  /// No description provided for @notifTestUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reminders could not start on this device.'**
  String get notifTestUnavailable;

  /// No description provided for @notifThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get notifThursday;

  /// No description provided for @notifTimesIntro.
  ///
  /// In en, this message translates to:
  /// **'Reminders land a little after you usually eat. Tap a time to change it — otherwise your diary sets it.'**
  String get notifTimesIntro;

  /// No description provided for @notifTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get notifTuesday;

  /// No description provided for @notifUseDiaryTimes.
  ///
  /// In en, this message translates to:
  /// **'Use my diary’s times'**
  String get notifUseDiaryTimes;

  /// No description provided for @notifVoiceDeadpan.
  ///
  /// In en, this message translates to:
  /// **'Deadpan'**
  String get notifVoiceDeadpan;

  /// No description provided for @notifVoiceDeadpanBody.
  ///
  /// In en, this message translates to:
  /// **'Dry humour from the avocado.'**
  String get notifVoiceDeadpanBody;

  /// No description provided for @notifVoiceGentle.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get notifVoiceGentle;

  /// No description provided for @notifVoiceGentleBody.
  ///
  /// In en, this message translates to:
  /// **'Friendly and to the point.'**
  String get notifVoiceGentleBody;

  /// No description provided for @notifVoiceMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get notifVoiceMinimal;

  /// No description provided for @notifVoiceMinimalBody.
  ///
  /// In en, this message translates to:
  /// **'Just the essentials.'**
  String get notifVoiceMinimalBody;

  /// No description provided for @notifVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification voice'**
  String get notifVoiceTitle;

  /// No description provided for @notifWater.
  ///
  /// In en, this message translates to:
  /// **'Water reminders'**
  String get notifWater;

  /// No description provided for @notifWaterBody.
  ///
  /// In en, this message translates to:
  /// **'Spread through the hours you usually eat, never closer together than an hour.'**
  String get notifWaterBody;

  /// Spoken label of a count chip
  ///
  /// In en, this message translates to:
  /// **'{count} water reminders a day'**
  String notifWaterChip(int count);

  /// No description provided for @notifWaterPerDay.
  ///
  /// In en, this message translates to:
  /// **'A day'**
  String get notifWaterPerDay;

  /// No description provided for @notifWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get notifWednesday;

  /// No description provided for @notifWeighIn.
  ///
  /// In en, this message translates to:
  /// **'Weekly weigh-in'**
  String get notifWeighIn;

  /// No description provided for @notifWeighInBody.
  ///
  /// In en, this message translates to:
  /// **'One reading a week is what the trend on Home is built from — daily weight swings too much to mean anything.'**
  String get notifWeighInBody;

  /// No description provided for @onboardingDemoEstimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get onboardingDemoEstimatedTotal;

  /// No description provided for @onboardingDemoExampleMeal.
  ///
  /// In en, this message translates to:
  /// **'Example meal'**
  String get onboardingDemoExampleMeal;

  /// No description provided for @onboardingDemoStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Or describe it in words. Both work.'**
  String get onboardingDemoStep1Body;

  /// No description provided for @onboardingDemoStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Snap your plate'**
  String get onboardingDemoStep1Title;

  /// No description provided for @onboardingDemoStep2Body.
  ///
  /// In en, this message translates to:
  /// **'It finds each food and estimates the portion.'**
  String get onboardingDemoStep2Body;

  /// CarbsAI is the brand; do not translate
  ///
  /// In en, this message translates to:
  /// **'CarbsAI reads it'**
  String get onboardingDemoStep2Title;

  /// No description provided for @onboardingDemoStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Calories and macros, food by food.'**
  String get onboardingDemoStep3Body;

  /// No description provided for @onboardingDemoStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Every item, with its numbers'**
  String get onboardingDemoStep3Title;

  /// No description provided for @onboardingDemoStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Correcting an estimate is always free.'**
  String get onboardingDemoStep4Body;

  /// No description provided for @onboardingDemoStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Wrong? Fix it in one tap'**
  String get onboardingDemoStep4Title;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// Round 100pt button on the last onboarding page; two short lines
  ///
  /// In en, this message translates to:
  /// **'Get\nStarted'**
  String get onboardingGetStartedTwoLine;

  /// Round button on the onboarding pages
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingPage1Body.
  ///
  /// In en, this message translates to:
  /// **'Track your meals, monitor nutrients, and reach your health goals with AI-powered support.'**
  String get onboardingPage1Body;

  /// No description provided for @onboardingPage1Title.
  ///
  /// In en, this message translates to:
  /// **'Your Smart Nutrition Companion'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage2Body.
  ///
  /// In en, this message translates to:
  /// **'Log calories, macros, water and activity — \nall in one place.'**
  String get onboardingPage2Body;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In en, this message translates to:
  /// **'Track Everything That Matters'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage3Body.
  ///
  /// In en, this message translates to:
  /// **'We help you choose healthier foods and enjoy tasty, nutritious meals for your well-being.'**
  String get onboardingPage3Body;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In en, this message translates to:
  /// **'Your Health Journey \nStarts Here'**
  String get onboardingPage3Title;

  /// Splash headline, line 1, the word left of the pill (left edge). RTL readers read the pill first, then this word
  ///
  /// In en, this message translates to:
  /// **'Eating'**
  String get onboardingSplashEating;

  /// Splash headline, the word inside the orange pill (right of line 1, read first in RTL)
  ///
  /// In en, this message translates to:
  /// **'healthy'**
  String get onboardingSplashHealthy;

  /// Splash headline, line 2
  ///
  /// In en, this message translates to:
  /// **'made easy!'**
  String get onboardingSplashMadeEasy;

  /// Plan name without 'Plan', inside the congratulation sentence
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get premiumAnnual;

  /// No description provided for @premiumAnnualPlan.
  ///
  /// In en, this message translates to:
  /// **'Annual Plan'**
  String get premiumAnnualPlan;

  /// No description provided for @premiumCongrats.
  ///
  /// In en, this message translates to:
  /// **'Congratulation!'**
  String get premiumCongrats;

  /// No description provided for @premiumCongratsBody.
  ///
  /// In en, this message translates to:
  /// **'Congrats on upgrading to the {plan} Premium plan! Enjoy your new features.'**
  String premiumCongratsBody(String plan);

  /// No description provided for @premiumExplore.
  ///
  /// In en, this message translates to:
  /// **'Exploring Premium Plan'**
  String get premiumExplore;

  /// No description provided for @premiumFeatureLogging.
  ///
  /// In en, this message translates to:
  /// **'Photo, barcode and text logging'**
  String get premiumFeatureLogging;

  /// No description provided for @premiumFeatureMacros.
  ///
  /// In en, this message translates to:
  /// **'Full macro and fibre breakdown'**
  String get premiumFeatureMacros;

  /// No description provided for @premiumFeatureScans.
  ///
  /// In en, this message translates to:
  /// **'300 AI meal scans a month'**
  String get premiumFeatureScans;

  /// No description provided for @premiumFeatureTaste.
  ///
  /// In en, this message translates to:
  /// **'Meal plans built around your taste'**
  String get premiumFeatureTaste;

  /// No description provided for @premiumFeatureTwoMonths.
  ///
  /// In en, this message translates to:
  /// **'Two months free vs monthly'**
  String get premiumFeatureTwoMonths;

  /// No description provided for @premiumGoWith.
  ///
  /// In en, this message translates to:
  /// **'Go With Premium'**
  String get premiumGoWith;

  /// No description provided for @premiumHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Smarter tracking. Deeper insights. Real results.'**
  String get premiumHeroBody;

  /// No description provided for @premiumHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Take Nutrition to the Next Level'**
  String get premiumHeroTitle;

  /// Plan name without 'Plan', inside the congratulation sentence
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get premiumMonthly;

  /// No description provided for @premiumMonthlyPlan.
  ///
  /// In en, this message translates to:
  /// **'Monthly Plan'**
  String get premiumMonthlyPlan;

  /// No description provided for @premiumOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock smarter nutrition with AI-powered tools.'**
  String get premiumOfferBody;

  /// No description provided for @premiumOfferHeadline.
  ///
  /// In en, this message translates to:
  /// **'Everything, without the limits'**
  String get premiumOfferHeadline;

  /// No description provided for @premiumOneTimeOffer.
  ///
  /// In en, this message translates to:
  /// **'One Time Offer'**
  String get premiumOneTimeOffer;

  /// Price suffix
  ///
  /// In en, this message translates to:
  /// **'/Month'**
  String get premiumPerMonth;

  /// Price suffix
  ///
  /// In en, this message translates to:
  /// **'/Year'**
  String get premiumPerYear;

  /// No description provided for @premiumPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get premiumPrivacy;

  /// No description provided for @premiumRenewal.
  ///
  /// In en, this message translates to:
  /// **'{price} {period}, renewing automatically until you cancel. Cancel any time in your store account.'**
  String premiumRenewal(String price, String period);

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get premiumRestore;

  /// No description provided for @premiumSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe · {price} {period}'**
  String premiumSubscribe(String price, String period);

  /// No description provided for @premiumTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get premiumTerms;

  /// Top bar of the plan chooser
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// No description provided for @premiumUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get premiumUpgrade;

  /// Short label: date of birth
  ///
  /// In en, this message translates to:
  /// **'DOB'**
  String get profileDob;

  /// No description provided for @profileDobHelp.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get profileDobHelp;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileErrAge.
  ///
  /// In en, this message translates to:
  /// **'You must be at least 13 to use Carbs AI.'**
  String get profileErrAge;

  /// No description provided for @profileErrDob.
  ///
  /// In en, this message translates to:
  /// **'Check the date of birth.'**
  String get profileErrDob;

  /// No description provided for @profileErrHeightCm.
  ///
  /// In en, this message translates to:
  /// **'Height must be between 80 and 250 cm.'**
  String get profileErrHeightCm;

  /// No description provided for @profileErrHeightIn.
  ///
  /// In en, this message translates to:
  /// **'Height must be between 32 and 98 in.'**
  String get profileErrHeightIn;

  /// No description provided for @profileErrHeightNumber.
  ///
  /// In en, this message translates to:
  /// **'Height must be a number.'**
  String get profileErrHeightNumber;

  /// No description provided for @profileErrName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get profileErrName;

  /// No description provided for @profileErrWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight must be between 25 and 350 kg.'**
  String get profileErrWeightKg;

  /// No description provided for @profileErrWeightLb.
  ///
  /// In en, this message translates to:
  /// **'Weight must be between 55 and 770 lb.'**
  String get profileErrWeightLb;

  /// No description provided for @profileErrWeightNumber.
  ///
  /// In en, this message translates to:
  /// **'Weight must be a number.'**
  String get profileErrWeightNumber;

  /// No description provided for @profileFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get profileFemale;

  /// No description provided for @profileGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get profileGender;

  /// No description provided for @profileGoalNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set yet — answer a few questions'**
  String get profileGoalNotSet;

  /// No description provided for @profileGoalSemantics.
  ///
  /// In en, this message translates to:
  /// **'Goal and targets, {detail}'**
  String profileGoalSemantics(String detail);

  /// No description provided for @profileGoalTargets.
  ///
  /// In en, this message translates to:
  /// **'Goal & targets'**
  String get profileGoalTargets;

  /// No description provided for @profileHeight.
  ///
  /// In en, this message translates to:
  /// **'Height ({unit})'**
  String profileHeight(String unit);

  /// No description provided for @profileMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get profileMale;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get profileNameHint;

  /// No description provided for @profileOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get profileOther;

  /// No description provided for @profilePreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get profilePreferNotToSay;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'That could not be saved. Try again.'**
  String get profileSaveFailed;

  /// No description provided for @profileTapToChoose.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose'**
  String get profileTapToChoose;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileTitle;

  /// No description provided for @profileWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight ({unit})'**
  String profileWeight(String unit);

  /// No description provided for @quizActivityAthlete.
  ///
  /// In en, this message translates to:
  /// **'Extremely active'**
  String get quizActivityAthlete;

  /// No description provided for @quizActivityAthleteDetail.
  ///
  /// In en, this message translates to:
  /// **'Hard daily exercise, or a physical job'**
  String get quizActivityAthleteDetail;

  /// No description provided for @quizActivityLight.
  ///
  /// In en, this message translates to:
  /// **'Lightly active'**
  String get quizActivityLight;

  /// No description provided for @quizActivityLightDetail.
  ///
  /// In en, this message translates to:
  /// **'Exercise 1-3 days a week'**
  String get quizActivityLightDetail;

  /// No description provided for @quizActivityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderately active'**
  String get quizActivityModerate;

  /// No description provided for @quizActivityModerateDetail.
  ///
  /// In en, this message translates to:
  /// **'Exercise 3-5 days a week'**
  String get quizActivityModerateDetail;

  /// No description provided for @quizActivitySedentary.
  ///
  /// In en, this message translates to:
  /// **'Not very active'**
  String get quizActivitySedentary;

  /// No description provided for @quizActivitySedentaryDetail.
  ///
  /// In en, this message translates to:
  /// **'Desk job, little or no exercise'**
  String get quizActivitySedentaryDetail;

  /// No description provided for @quizActivityVery.
  ///
  /// In en, this message translates to:
  /// **'Very active'**
  String get quizActivityVery;

  /// No description provided for @quizActivityVeryDetail.
  ///
  /// In en, this message translates to:
  /// **'Exercise 6-7 days a week'**
  String get quizActivityVeryDetail;

  /// No description provided for @quizCaloriesADay.
  ///
  /// In en, this message translates to:
  /// **'calories a day'**
  String get quizCaloriesADay;

  /// No description provided for @quizDietAnything.
  ///
  /// In en, this message translates to:
  /// **'No restrictions'**
  String get quizDietAnything;

  /// No description provided for @quizDietKeto.
  ///
  /// In en, this message translates to:
  /// **'Keto'**
  String get quizDietKeto;

  /// No description provided for @quizDietLowCarb.
  ///
  /// In en, this message translates to:
  /// **'Low carb'**
  String get quizDietLowCarb;

  /// No description provided for @quizDietMediterranean.
  ///
  /// In en, this message translates to:
  /// **'Mediterranean'**
  String get quizDietMediterranean;

  /// No description provided for @quizDietVegan.
  ///
  /// In en, this message translates to:
  /// **'Vegan'**
  String get quizDietVegan;

  /// No description provided for @quizDietVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get quizDietVegetarian;

  /// No description provided for @quizDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'An estimate, not medical advice.'**
  String get quizDisclaimer;

  /// No description provided for @quizGenderAverage.
  ///
  /// In en, this message translates to:
  /// **'We use an average'**
  String get quizGenderAverage;

  /// No description provided for @quizGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get quizGenderFemale;

  /// No description provided for @quizGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get quizGenderMale;

  /// No description provided for @quizGenderUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get quizGenderUnspecified;

  /// No description provided for @quizGoalFloor.
  ///
  /// In en, this message translates to:
  /// **'We won\'t set a goal below {floor} kg — that\'s the bottom of the healthy range for your height.'**
  String quizGoalFloor(String floor);

  /// No description provided for @quizGoalGain.
  ///
  /// In en, this message translates to:
  /// **'Gain weight'**
  String get quizGoalGain;

  /// No description provided for @quizGoalLose.
  ///
  /// In en, this message translates to:
  /// **'Lose weight'**
  String get quizGoalLose;

  /// No description provided for @quizGoalMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain weight'**
  String get quizGoalMaintain;

  /// Final button of the goal quiz
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get quizLetsGo;

  /// No description provided for @quizMacroCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get quizMacroCarbs;

  /// No description provided for @quizMacroFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get quizMacroFat;

  /// No description provided for @quizMacroProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get quizMacroProtein;

  /// No description provided for @quizMotivationHealthier.
  ///
  /// In en, this message translates to:
  /// **'Eat healthier'**
  String get quizMotivationHealthier;

  /// No description provided for @quizMotivationHealthierDetail.
  ///
  /// In en, this message translates to:
  /// **'Better food, not less of it'**
  String get quizMotivationHealthierDetail;

  /// No description provided for @quizMotivationLose.
  ///
  /// In en, this message translates to:
  /// **'Lose weight'**
  String get quizMotivationLose;

  /// No description provided for @quizMotivationLoseDetail.
  ///
  /// In en, this message translates to:
  /// **'Take it off and keep it off'**
  String get quizMotivationLoseDetail;

  /// No description provided for @quizMotivationMuscle.
  ///
  /// In en, this message translates to:
  /// **'Build muscle'**
  String get quizMotivationMuscle;

  /// No description provided for @quizMotivationMuscleDetail.
  ///
  /// In en, this message translates to:
  /// **'Eat enough to train hard'**
  String get quizMotivationMuscleDetail;

  /// No description provided for @quizMotivationUnderstand.
  ///
  /// In en, this message translates to:
  /// **'Understand my food'**
  String get quizMotivationUnderstand;

  /// No description provided for @quizMotivationUnderstandDetail.
  ///
  /// In en, this message translates to:
  /// **'See what is actually on the plate'**
  String get quizMotivationUnderstandDetail;

  /// No description provided for @quizObstacleConsistency.
  ///
  /// In en, this message translates to:
  /// **'Staying consistent'**
  String get quizObstacleConsistency;

  /// No description provided for @quizObstacleEatingOut.
  ///
  /// In en, this message translates to:
  /// **'Eating out and takeaways'**
  String get quizObstacleEatingOut;

  /// No description provided for @quizObstaclePortions.
  ///
  /// In en, this message translates to:
  /// **'Judging portion sizes'**
  String get quizObstaclePortions;

  /// No description provided for @quizObstacleSnacking.
  ///
  /// In en, this message translates to:
  /// **'Snacking between meals'**
  String get quizObstacleSnacking;

  /// No description provided for @quizOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track for {weight} kg by {date}.'**
  String quizOnTrack(String weight, String date);

  /// No description provided for @quizPerWeek.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get quizPerWeek;

  /// No description provided for @quizRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get quizRecommended;

  /// No description provided for @quizRemindNo.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get quizRemindNo;

  /// No description provided for @quizRemindNoDetail.
  ///
  /// In en, this message translates to:
  /// **'You can turn this on later'**
  String get quizRemindNoDetail;

  /// No description provided for @quizRemindYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, remind me'**
  String get quizRemindYes;

  /// No description provided for @quizRemindYesDetail.
  ///
  /// In en, this message translates to:
  /// **'Around your mealtimes'**
  String get quizRemindYesDetail;

  /// Running estimate pill, followed by a kcal figure; keep the trailing space
  ///
  /// In en, this message translates to:
  /// **'so far '**
  String get quizSoFar;

  /// No description provided for @quizStageAtRest.
  ///
  /// In en, this message translates to:
  /// **'Burn at rest'**
  String get quizStageAtRest;

  /// No description provided for @quizStageBurn.
  ///
  /// In en, this message translates to:
  /// **'Working out your burn'**
  String get quizStageBurn;

  /// No description provided for @quizStageDailyTarget.
  ///
  /// In en, this message translates to:
  /// **'Your daily target'**
  String get quizStageDailyTarget;

  /// No description provided for @quizStageMacroSplit.
  ///
  /// In en, this message translates to:
  /// **'Protein · carbs · fat'**
  String get quizStageMacroSplit;

  /// No description provided for @quizStageMacros.
  ///
  /// In en, this message translates to:
  /// **'Splitting the macros'**
  String get quizStageMacros;

  /// No description provided for @quizStageReading.
  ///
  /// In en, this message translates to:
  /// **'Reading your answers'**
  String get quizStageReading;

  /// No description provided for @quizStageTarget.
  ///
  /// In en, this message translates to:
  /// **'Setting your target'**
  String get quizStageTarget;

  /// No description provided for @quizStageWithMovement.
  ///
  /// In en, this message translates to:
  /// **'With how you move'**
  String get quizStageWithMovement;

  /// No description provided for @quizSubtitleActivity.
  ///
  /// In en, this message translates to:
  /// **'Be honest rather than optimistic — this sets your whole target.'**
  String get quizSubtitleActivity;

  /// No description provided for @quizSubtitleAge.
  ///
  /// In en, this message translates to:
  /// **'Energy needs fall gradually with age.'**
  String get quizSubtitleAge;

  /// No description provided for @quizSubtitleBuilding.
  ///
  /// In en, this message translates to:
  /// **'Working out what you burn, and what to eat.'**
  String get quizSubtitleBuilding;

  /// No description provided for @quizSubtitleDiet.
  ///
  /// In en, this message translates to:
  /// **'We will lead with a plan that suits how you eat.'**
  String get quizSubtitleDiet;

  /// No description provided for @quizSubtitleGender.
  ///
  /// In en, this message translates to:
  /// **'Your body uses energy differently, so this changes the number.'**
  String get quizSubtitleGender;

  /// No description provided for @quizSubtitleGoal.
  ///
  /// In en, this message translates to:
  /// **'This decides whether your target sits above or below what you burn.'**
  String get quizSubtitleGoal;

  /// No description provided for @quizSubtitleGoalMinor.
  ///
  /// In en, this message translates to:
  /// **'Under 18, your target is what your body needs to grow. We help you see what you eat, not cut it.'**
  String get quizSubtitleGoalMinor;

  /// No description provided for @quizSubtitleGoalWeight.
  ///
  /// In en, this message translates to:
  /// **'A steady pace is easier to keep than a fast one.'**
  String get quizSubtitleGoalWeight;

  /// No description provided for @quizSubtitleHeight.
  ///
  /// In en, this message translates to:
  /// **'Used only to work out your daily energy.'**
  String get quizSubtitleHeight;

  /// No description provided for @quizSubtitleMeals.
  ///
  /// In en, this message translates to:
  /// **'Used to space out reminders, not to police anything.'**
  String get quizSubtitleMeals;

  /// No description provided for @quizSubtitleMotivation.
  ///
  /// In en, this message translates to:
  /// **'So the plan we build answers the thing you actually came for.'**
  String get quizSubtitleMotivation;

  /// No description provided for @quizSubtitleObstacle.
  ///
  /// In en, this message translates to:
  /// **'Everyone has one. Yours decides the tip we leave you with.'**
  String get quizSubtitleObstacle;

  /// No description provided for @quizSubtitlePlan.
  ///
  /// In en, this message translates to:
  /// **'From your height, weight, age and how much you move.'**
  String get quizSubtitlePlan;

  /// No description provided for @quizSubtitleReminders.
  ///
  /// In en, this message translates to:
  /// **'A quiet reminder around mealtimes. Off is fine.'**
  String get quizSubtitleReminders;

  /// No description provided for @quizSubtitleWeight.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time in your profile.'**
  String get quizSubtitleWeight;

  /// No description provided for @quizTipConsistency.
  ///
  /// In en, this message translates to:
  /// **'Two meals logged keeps your streak. Missing one does not end it.'**
  String get quizTipConsistency;

  /// No description provided for @quizTipDefault.
  ///
  /// In en, this message translates to:
  /// **'Scan a meal to get started.'**
  String get quizTipDefault;

  /// No description provided for @quizTipEatingOut.
  ///
  /// In en, this message translates to:
  /// **'No photo? Describe the meal instead — same result, no camera.'**
  String get quizTipEatingOut;

  /// No description provided for @quizTipPortions.
  ///
  /// In en, this message translates to:
  /// **'Use the portion buttons on a scan. An estimate you correct beats one you accept.'**
  String get quizTipPortions;

  /// No description provided for @quizTipSnacking.
  ///
  /// In en, this message translates to:
  /// **'Log the snack before you eat it — that is the one that gets forgotten.'**
  String get quizTipSnacking;

  /// No description provided for @quizTitleActivity.
  ///
  /// In en, this message translates to:
  /// **'How active are you?'**
  String get quizTitleActivity;

  /// No description provided for @quizTitleAge.
  ///
  /// In en, this message translates to:
  /// **'How old are you?'**
  String get quizTitleAge;

  /// No description provided for @quizTitleBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building your plan'**
  String get quizTitleBuilding;

  /// No description provided for @quizTitleDiet.
  ///
  /// In en, this message translates to:
  /// **'How do you eat?'**
  String get quizTitleDiet;

  /// No description provided for @quizTitleGender.
  ///
  /// In en, this message translates to:
  /// **'Tell us about you'**
  String get quizTitleGender;

  /// No description provided for @quizTitleGoal.
  ///
  /// In en, this message translates to:
  /// **'What is your goal?'**
  String get quizTitleGoal;

  /// No description provided for @quizTitleGoalWeight.
  ///
  /// In en, this message translates to:
  /// **'Where are you heading?'**
  String get quizTitleGoalWeight;

  /// No description provided for @quizTitleHeight.
  ///
  /// In en, this message translates to:
  /// **'How tall are you?'**
  String get quizTitleHeight;

  /// No description provided for @quizTitleMeals.
  ///
  /// In en, this message translates to:
  /// **'How many meals a day?'**
  String get quizTitleMeals;

  /// No description provided for @quizTitleMotivation.
  ///
  /// In en, this message translates to:
  /// **'What brings you here?'**
  String get quizTitleMotivation;

  /// No description provided for @quizTitleObstacle.
  ///
  /// In en, this message translates to:
  /// **'What trips you up?'**
  String get quizTitleObstacle;

  /// No description provided for @quizTitlePlan.
  ///
  /// In en, this message translates to:
  /// **'Your daily plan'**
  String get quizTitlePlan;

  /// No description provided for @quizTitleReminders.
  ///
  /// In en, this message translates to:
  /// **'Want a nudge?'**
  String get quizTitleReminders;

  /// No description provided for @quizTitleWeight.
  ///
  /// In en, this message translates to:
  /// **'What do you weigh?'**
  String get quizTitleWeight;

  /// Caption under the goal-weight number; kg stays as the unit
  ///
  /// In en, this message translates to:
  /// **'kg goal'**
  String get quizUnitGoalKg;

  /// Caption under the meals-a-day slider's number
  ///
  /// In en, this message translates to:
  /// **'a day'**
  String get quizUnitPerDay;

  /// Caption under the age slider's number
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get quizUnitYears;

  /// No description provided for @quizUnitsToImperial.
  ///
  /// In en, this message translates to:
  /// **'Use feet & pounds'**
  String get quizUnitsToImperial;

  /// No description provided for @quizUnitsToMetric.
  ///
  /// In en, this message translates to:
  /// **'Use cm & kg'**
  String get quizUnitsToMetric;

  /// Body under the recap headline on a wide window
  ///
  /// In en, this message translates to:
  /// **'Just your photos — no numbers about what you ate. Share it, or keep it for yourself.'**
  String get recapBody;

  /// Counts on the recap card: plates and days
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{plates} plates across 1 day} other{{plates} plates across {days} days}}'**
  String recapCardCounts(int plates, int days);

  /// Title on the shareable recap card
  ///
  /// In en, this message translates to:
  /// **'{month}, on a plate'**
  String recapCardTitle(String month);

  /// Empty state body
  ///
  /// In en, this message translates to:
  /// **'Snap at least {minimum} meals in {month} and your recap appears here.'**
  String recapEmptyBody(int minimum, String month);

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'Not enough plates yet'**
  String get recapEmptyTitle;

  /// Caption of the Plate Recap card on Analysis
  ///
  /// In en, this message translates to:
  /// **'Your {month}, on a plate — one card to share.'**
  String recapEntryBody(String month);

  /// Spoken label of the Plate Recap card on Analysis
  ///
  /// In en, this message translates to:
  /// **'Plate Recap. Your {month}, on a plate.'**
  String recapEntrySemantics(String month);

  /// Headline beside the card on a wide window
  ///
  /// In en, this message translates to:
  /// **'Your {month}, on a plate'**
  String recapHeadline(String month);

  /// Button that shares the recap card
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get recapShare;

  /// Toast when sharing the recap fails
  ///
  /// In en, this message translates to:
  /// **'That could not be shared. Try again.'**
  String get recapShareFailed;

  /// Text shared alongside the recap image
  ///
  /// In en, this message translates to:
  /// **'My {month}, on a plate. Logged with Carbs AI.'**
  String recapShareText(String month);

  /// Tagline at the foot of the recap card
  ///
  /// In en, this message translates to:
  /// **'Snap. Log. Done.'**
  String get recapTagline;

  /// Name of the monthly photo recap feature
  ///
  /// In en, this message translates to:
  /// **'Plate Recap'**
  String get recapTitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Photo source chooser title
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get scanAddPhoto;

  /// Toast when the shutter is tapped before the camera is ready
  ///
  /// In en, this message translates to:
  /// **'The camera is still starting…'**
  String get scanCameraStarting;

  /// Toast when a capture fails
  ///
  /// In en, this message translates to:
  /// **'That photo could not be taken. Try again.'**
  String get scanCaptureFailed;

  /// Scanning screen text link to describe a meal
  ///
  /// In en, this message translates to:
  /// **'Describe it'**
  String get scanDescribeIt;

  /// AI disclosure sheet: agree button
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get scanDisclosureAgree;

  /// AI disclosure sheet, first paragraph
  ///
  /// In en, this message translates to:
  /// **'To work out what is on your plate, the photo you take — or the description you type — is sent to our AI provider, OpenRouter, which routes it to OpenAI. The same happens with your targets and your answers when you build a meal plan.'**
  String get scanDisclosureBody;

  /// AI disclosure sheet: decline link
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get scanDisclosureNotNow;

  /// AI disclosure sheet, second paragraph
  ///
  /// In en, this message translates to:
  /// **'Your name, your email and your account are never sent with it. Nothing is used to train AI models. Barcode, search and typing a food in by hand never leave anything with the AI provider.'**
  String get scanDisclosurePrivacy;

  /// Title of the one-time AI data disclosure sheet
  ///
  /// In en, this message translates to:
  /// **'Before your first scan'**
  String get scanDisclosureTitle;

  /// Scan mode tile and title: read a barcode
  ///
  /// In en, this message translates to:
  /// **'AI Barcode'**
  String get scanModeBarcode;

  /// Scan mode tile and title: photograph a meal
  ///
  /// In en, this message translates to:
  /// **'AI Camera'**
  String get scanModeCamera;

  /// Scan mode tile and title: pick a photo
  ///
  /// In en, this message translates to:
  /// **'AI Gallery'**
  String get scanModeGallery;

  /// Note sheet example chip; appended to the note sent to the AI
  ///
  /// In en, this message translates to:
  /// **'Fried in 2 tbsp oil'**
  String get scanNoteExampleFried;

  /// Note sheet example chip
  ///
  /// In en, this message translates to:
  /// **'Cooked in ghee'**
  String get scanNoteExampleGhee;

  /// Note sheet example chip
  ///
  /// In en, this message translates to:
  /// **'Half of what you see'**
  String get scanNoteExampleHalf;

  /// Note sheet example chip
  ///
  /// In en, this message translates to:
  /// **'No sugar'**
  String get scanNoteExampleNoSugar;

  /// Note sheet field hint
  ///
  /// In en, this message translates to:
  /// **'Grilled, no oil…'**
  String get scanNoteHint;

  /// Scanning screen note pill when empty (one line)
  ///
  /// In en, this message translates to:
  /// **'Add a note — oil, sauce, how it was cooked'**
  String get scanNotePrompt;

  /// Note sheet subtitle
  ///
  /// In en, this message translates to:
  /// **'Oil, butter and sauce are invisible in a photo, and they are where the estimate usually goes wrong.'**
  String get scanNoteSubtitle;

  /// Note sheet title
  ///
  /// In en, this message translates to:
  /// **'What can’t the camera see?'**
  String get scanNoteTitle;

  /// Toast when a picked photo fails
  ///
  /// In en, this message translates to:
  /// **'That photo could not be opened.'**
  String get scanPickFailed;

  /// Scan failure with no specific reason
  ///
  /// In en, this message translates to:
  /// **'We could not read that one. Try again, or describe your meal.'**
  String get scanReadFailed;

  /// Button adding a tablespoon of cooking fat
  ///
  /// In en, this message translates to:
  /// **'+ Oil or ghee'**
  String get scanResultAddOil;

  /// Screen-reader label of the oil button
  ///
  /// In en, this message translates to:
  /// **'Add a tablespoon of oil or ghee'**
  String get scanResultAddOilSemantics;

  /// Scan result main button
  ///
  /// In en, this message translates to:
  /// **'Add to My Diet'**
  String get scanResultAddToDiet;

  /// Scan result macro card label
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get scanResultCalories;

  /// Scan result macro card label
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get scanResultCarbs;

  /// Chip on a low-confidence food
  ///
  /// In en, this message translates to:
  /// **'Check this'**
  String get scanResultCheckThis;

  /// Result screen: barcode not found
  ///
  /// In en, this message translates to:
  /// **'Nothing found for that barcode'**
  String get scanResultEmptyBarcode;

  /// Result screen: nothing recognised in a typed description
  ///
  /// In en, this message translates to:
  /// **'No food found in that description'**
  String get scanResultEmptyDescription;

  /// Result screen hint after an unknown barcode
  ///
  /// In en, this message translates to:
  /// **'That product is not in the database yet. Try describing it in words, or search for it by name.'**
  String get scanResultEmptyHintBarcode;

  /// Result screen hint after an empty description
  ///
  /// In en, this message translates to:
  /// **'Try naming each food and roughly how much, for example \"two eggs and a slice of toast\".'**
  String get scanResultEmptyHintDescription;

  /// Result screen hint after an empty photo scan
  ///
  /// In en, this message translates to:
  /// **'Try again with the plate filling more of the frame, or describe the meal in words.'**
  String get scanResultEmptyHintPhoto;

  /// Result screen hint after an empty search; the example stays English because the database is English
  ///
  /// In en, this message translates to:
  /// **'Try a simpler name, like \"chicken breast\".'**
  String get scanResultEmptyHintSearch;

  /// Result screen: nothing recognised in a photo
  ///
  /// In en, this message translates to:
  /// **'No food found in that photo'**
  String get scanResultEmptyPhoto;

  /// Result screen: search returned nothing
  ///
  /// In en, this message translates to:
  /// **'No food found'**
  String get scanResultEmptySearch;

  /// Scan result macro card label
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get scanResultFat;

  /// Line under a barcode result's food list
  ///
  /// In en, this message translates to:
  /// **'From the product label — adjust the portion if you ate less.'**
  String get scanResultFootnoteBarcode;

  /// Line under an AI estimate's food list
  ///
  /// In en, this message translates to:
  /// **'AI estimate — adjust portions when you know better.'**
  String get scanResultFootnoteEstimate;

  /// Line under a search result's food list
  ///
  /// In en, this message translates to:
  /// **'From the USDA database — adjust the portion to what you ate.'**
  String get scanResultFootnoteSearch;

  /// Out-of-scans overlay primary button
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get scanResultGoPremium;

  /// Caption beside the oil button after adding
  ///
  /// In en, this message translates to:
  /// **'Added {spoons} tbsp. Tap again for more.'**
  String scanResultOilAdded(int spoons);

  /// Caption beside the oil button before any is added
  ///
  /// In en, this message translates to:
  /// **'Cooked in more than the photo shows? 1 tbsp ≈ 120 kcal'**
  String get scanResultOilPrompt;

  /// Scan result macro card label
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get scanResultProtein;

  /// Toast after a rewarded ad
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 scan added.} other{{count} scans added.}}'**
  String scanResultScansAdded(int count);

  /// Result screen title after a barcode lookup
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get scanResultTitleBarcode;

  /// Result screen title after describing a meal in words
  ///
  /// In en, this message translates to:
  /// **'Described'**
  String get scanResultTitleDescribed;

  /// Result screen title after a food search
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get scanResultTitleFood;

  /// Result screen title after a photo scan
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanResultTitleScan;

  /// Out-of-scans overlay: rewarded ad button
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Or watch an ad for 1 scan} other{Or watch an ad for {count} scans}}'**
  String scanResultWatchAd(int count);

  /// Scanning screen text link to food search
  ///
  /// In en, this message translates to:
  /// **'Search foods'**
  String get scanSearchFoods;

  /// Photo source: file picker
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get scanSourceFiles;

  /// Photo source: file picker detail
  ///
  /// In en, this message translates to:
  /// **'Downloads, folders, SD card'**
  String get scanSourceFilesDetail;

  /// Photo source: camera roll
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get scanSourcePhotos;

  /// Photo source: camera roll detail
  ///
  /// In en, this message translates to:
  /// **'Your camera roll'**
  String get scanSourcePhotosDetail;

  /// Analysing overlay, stage 2
  ///
  /// In en, this message translates to:
  /// **'Finding the foods'**
  String get scanStageFinding;

  /// Analysing overlay, stage 4
  ///
  /// In en, this message translates to:
  /// **'Working out the nutrition'**
  String get scanStageNutrition;

  /// Analysing overlay, stage 3
  ///
  /// In en, this message translates to:
  /// **'Estimating portions'**
  String get scanStagePortions;

  /// Analysing overlay, stage 1
  ///
  /// In en, this message translates to:
  /// **'Preparing your photo'**
  String get scanStagePreparing;

  /// Screen-reader label of the torch button when on
  ///
  /// In en, this message translates to:
  /// **'Turn the flashlight off'**
  String get scanTorchOff;

  /// Screen-reader label of the torch button when off
  ///
  /// In en, this message translates to:
  /// **'Turn the flashlight on'**
  String get scanTorchOn;

  /// Food search pinned button
  ///
  /// In en, this message translates to:
  /// **'Add {count} to My Diet'**
  String searchAddToDiet(int count);

  /// Food search: how many picked and their total energy, e.g. '2 added · 320 kcal'
  ///
  /// In en, this message translates to:
  /// **'{count} added · {calories}'**
  String searchAddedSummary(int count, String calories);

  /// Button after a failed search
  ///
  /// In en, this message translates to:
  /// **'Describe it instead'**
  String get searchDescribeInstead;

  /// Screen-reader label of the describe-instead button
  ///
  /// In en, this message translates to:
  /// **'Describe this meal instead'**
  String get searchDescribeInsteadSemantics;

  /// Food search: note under a failed search
  ///
  /// In en, this message translates to:
  /// **'These databases are strongest on packaged and Western foods. For a home-cooked dish, describe it instead — that goes to the AI, which knows it.'**
  String get searchDescribeNote;

  /// Food search field hint
  ///
  /// In en, this message translates to:
  /// **'Search a food or brand'**
  String get searchHint;

  /// Food search: no results
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”.'**
  String searchNothingFound(String query);

  /// Food search caption above the recent foods list
  ///
  /// In en, this message translates to:
  /// **'Foods you log often. Tap to add one again, or search for something else.'**
  String get searchRecentCaption;

  /// Food search caption naming the database
  ///
  /// In en, this message translates to:
  /// **'Results come from USDA FoodData Central, the lab-analysed reference database. Packaged products are easier to find by barcode.'**
  String get searchSourceCaption;

  /// Heading over starter search terms
  ///
  /// In en, this message translates to:
  /// **'Try one of these'**
  String get searchSuggestionsHeading;

  /// Screen-reader label of a starter search chip; the term stays English
  ///
  /// In en, this message translates to:
  /// **'Search {term}'**
  String searchTermSemantics(String term);

  /// Top bar of the food search screen
  ///
  /// In en, this message translates to:
  /// **'Search Foods'**
  String get searchTitle;

  /// No description provided for @settingsAccessUntil.
  ///
  /// In en, this message translates to:
  /// **'Access until'**
  String get settingsAccessUntil;

  /// No description provided for @settingsBillingActive.
  ///
  /// In en, this message translates to:
  /// **'{store} handles billing. Cancel or change your plan there at any time — you keep premium until the end of the period you paid for.'**
  String settingsBillingActive(String store);

  /// No description provided for @settingsBillingFree.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to unlock more scans, full nutrient analysis and premium diet plans.'**
  String get settingsBillingFree;

  /// Followed by the 'Email us' link; keep the trailing space
  ///
  /// In en, this message translates to:
  /// **'A billing question? '**
  String get settingsBillingQuestion;

  /// Settings row and the title of its screen
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get settingsChangePassword;

  /// No description provided for @settingsConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get settingsConfirmPassword;

  /// No description provided for @settingsConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get settingsConfirmPasswordHint;

  /// No description provided for @settingsCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get settingsCurrentPassword;

  /// No description provided for @settingsCurrentPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Current Password'**
  String get settingsCurrentPasswordHint;

  /// No description provided for @settingsEmailUs.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get settingsEmailUs;

  /// No description provided for @settingsErrConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your new password'**
  String get settingsErrConfirmPassword;

  /// No description provided for @settingsErrCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get settingsErrCurrentPassword;

  /// No description provided for @settingsErrNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password'**
  String get settingsErrNewPassword;

  /// No description provided for @settingsErrPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get settingsErrPasswordMismatch;

  /// Settings row that opens favourite plans
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get settingsFavorite;

  /// Plan value when there is no subscription
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get settingsFree;

  /// No description provided for @settingsGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get settingsGoBack;

  /// Settings row and the confirming button of the log-out dialog
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get settingsLogOut;

  /// Log-out confirmation body
  ///
  /// In en, this message translates to:
  /// **'Log out will remove your access to personalized tracking and saved data until you log back in.'**
  String get settingsLogOutBody;

  /// Log-out confirmation title
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want \nto log out?'**
  String get settingsLogOutTitle;

  /// No description provided for @settingsManageIn.
  ///
  /// In en, this message translates to:
  /// **'Manage in {store}'**
  String settingsManageIn(String store);

  /// No description provided for @settingsManageOrCancel.
  ///
  /// In en, this message translates to:
  /// **'Manage or Cancel'**
  String get settingsManageOrCancel;

  /// Shown when the store's subscription page cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Open {store}, then your account, then Subscriptions.'**
  String settingsManageToast(String store);

  /// Settings row and the title of the More screen
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get settingsMore;

  /// No description provided for @settingsNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get settingsNewPassword;

  /// No description provided for @settingsNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get settingsNewPasswordHint;

  /// Settings row and the title of the notification settings screen
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get settingsNotification;

  /// No description provided for @settingsPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get settingsPasswordChanged;

  /// No description provided for @settingsPasswordChangedBody.
  ///
  /// In en, this message translates to:
  /// **'Congratulation! Your password \nhas been updated!'**
  String get settingsPasswordChangedBody;

  /// Subscription screen row label
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get settingsPlan;

  /// No description provided for @settingsPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get settingsPrice;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsRenews.
  ///
  /// In en, this message translates to:
  /// **'Renews'**
  String get settingsRenews;

  /// No description provided for @settingsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get settingsStatus;

  /// No description provided for @settingsStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get settingsStatusActive;

  /// No description provided for @settingsStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get settingsStatusCancelled;

  /// No description provided for @settingsStatusEndsSoon.
  ///
  /// In en, this message translates to:
  /// **'Ends soon'**
  String get settingsStatusEndsSoon;

  /// No description provided for @settingsStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get settingsStatusExpired;

  /// No description provided for @settingsStatusNone.
  ///
  /// In en, this message translates to:
  /// **'No subscription'**
  String get settingsStatusNone;

  /// Store name, at the start of a sentence and after 'in'
  ///
  /// In en, this message translates to:
  /// **'The App Store'**
  String get settingsStoreApple;

  /// Store name; a brand, left in English
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get settingsStoreGoogle;

  /// Settings row and the title of the subscription screen
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get settingsSubscription;

  /// Top bar of the Settings tab
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// Avoidance chip
  ///
  /// In en, this message translates to:
  /// **'Beef'**
  String get tasteAvoidBeef;

  /// Avoidance chip
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get tasteAvoidDairy;

  /// Avoidance chip
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get tasteAvoidEggs;

  /// Avoidance chip
  ///
  /// In en, this message translates to:
  /// **'Gluten'**
  String get tasteAvoidGluten;

  /// Avoidance chip
  ///
  /// In en, this message translates to:
  /// **'Nuts'**
  String get tasteAvoidNuts;

  /// Avoidance chip
  ///
  /// In en, this message translates to:
  /// **'Pork'**
  String get tasteAvoidPork;

  /// Avoidance chip
  ///
  /// In en, this message translates to:
  /// **'Seafood'**
  String get tasteAvoidSeafood;

  /// Error card
  ///
  /// In en, this message translates to:
  /// **'The plan could not be built. Try again in a moment.'**
  String get tasteBuildFailed;

  /// Taste quiz CTA on the last question
  ///
  /// In en, this message translates to:
  /// **'Build my plan'**
  String get tasteBuildMyPlan;

  /// Cook time option
  ///
  /// In en, this message translates to:
  /// **'Mostly eating out'**
  String get tasteCookEatingOut;

  /// Cook time option detail
  ///
  /// In en, this message translates to:
  /// **'Point me at good choices'**
  String get tasteCookEatingOutDetail;

  /// Cook time option
  ///
  /// In en, this message translates to:
  /// **'I like cooking'**
  String get tasteCookLikes;

  /// Cook time option detail
  ///
  /// In en, this message translates to:
  /// **'Time is not the constraint'**
  String get tasteCookLikesDetail;

  /// Cook time option
  ///
  /// In en, this message translates to:
  /// **'Under 15 min'**
  String get tasteCookUnder15;

  /// Cook time option detail
  ///
  /// In en, this message translates to:
  /// **'Quick things, mostly assembled'**
  String get tasteCookUnder15Detail;

  /// Cook time option
  ///
  /// In en, this message translates to:
  /// **'15–30 min'**
  String get tasteCookUpTo30;

  /// Cook time option detail
  ///
  /// In en, this message translates to:
  /// **'A proper cook, but not a project'**
  String get tasteCookUpTo30Detail;

  /// Cuisine
  ///
  /// In en, this message translates to:
  /// **'East Asian'**
  String get tasteCuisineEastAsian;

  /// Cuisine
  ///
  /// In en, this message translates to:
  /// **'Mexican & Latin'**
  String get tasteCuisineLatin;

  /// Cuisine
  ///
  /// In en, this message translates to:
  /// **'Mediterranean'**
  String get tasteCuisineMediterranean;

  /// Cuisine
  ///
  /// In en, this message translates to:
  /// **'Middle Eastern'**
  String get tasteCuisineMiddleEastern;

  /// Cuisine
  ///
  /// In en, this message translates to:
  /// **'South Asian'**
  String get tasteCuisineSouthAsian;

  /// Cuisine
  ///
  /// In en, this message translates to:
  /// **'Western'**
  String get tasteCuisineWestern;

  /// Neither button on a this-or-that pair
  ///
  /// In en, this message translates to:
  /// **'Either way'**
  String get tasteEitherWay;

  /// Taste quiz CTA
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tasteNext;

  /// Build step value when no cook time was picked
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get tasteNoLimit;

  /// Under the notes box
  ///
  /// In en, this message translates to:
  /// **'Written for your targets. It is a suggestion, not medical advice.'**
  String get tasteNotesDisclaimer;

  /// Hint in the optional notes box
  ///
  /// In en, this message translates to:
  /// **'e.g. no mushrooms · love Thai · big dinners'**
  String get tasteNotesHint;

  /// Avoidance chip, and the build line when nothing is avoided
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get tasteNothing;

  /// Build step value when no cuisine was picked
  ///
  /// In en, this message translates to:
  /// **'Open to anything'**
  String get tasteOpenToAnything;

  /// Badge between the two dishes of a pair; very small circle
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get tasteOr;

  /// Plan purpose
  ///
  /// In en, this message translates to:
  /// **'Eating better'**
  String get tastePurposeEatBetter;

  /// Plan purpose
  ///
  /// In en, this message translates to:
  /// **'Weight gain'**
  String get tastePurposeGain;

  /// Plan purpose
  ///
  /// In en, this message translates to:
  /// **'Weight loss'**
  String get tastePurposeLoss;

  /// Plan purpose
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get tastePurposeMaintenance;

  /// Plan purpose
  ///
  /// In en, this message translates to:
  /// **'Building muscle'**
  String get tastePurposeMuscle;

  /// Error card
  ///
  /// In en, this message translates to:
  /// **'The plan was built but could not be saved. Try again.'**
  String get tasteSaveFailed;

  /// Neither button on the breakfast pair
  ///
  /// In en, this message translates to:
  /// **'I skip breakfast'**
  String get tasteSkipBreakfast;

  /// Build step line before the calorie target
  ///
  /// In en, this message translates to:
  /// **'Adding up to'**
  String get tasteStageAddingUp;

  /// Build step line: the plan's purpose, e.g. 'For weight loss'
  ///
  /// In en, this message translates to:
  /// **'For {purpose}'**
  String tasteStageFor(String purpose);

  /// Build step line
  ///
  /// In en, this message translates to:
  /// **'Leaving out'**
  String get tasteStageLeavingOut;

  /// Build step line
  ///
  /// In en, this message translates to:
  /// **'Reading your taste'**
  String get tasteStageTaste;

  /// Build step line
  ///
  /// In en, this message translates to:
  /// **'Fitting your time'**
  String get tasteStageTime;

  /// Taste quiz subtitle; one line
  ///
  /// In en, this message translates to:
  /// **'The plan will never include these.'**
  String get tasteSubAvoid;

  /// Taste quiz subtitle; one line
  ///
  /// In en, this message translates to:
  /// **'From your taste, to your targets.'**
  String get tasteSubBuilding;

  /// Taste quiz subtitle; one line
  ///
  /// In en, this message translates to:
  /// **'On a normal weekday.'**
  String get tasteSubCookTime;

  /// Taste quiz subtitle; one line
  ///
  /// In en, this message translates to:
  /// **'Tap as many as you like.'**
  String get tasteSubGridA;

  /// Taste quiz subtitle; one line
  ///
  /// In en, this message translates to:
  /// **'A different corner of the map.'**
  String get tasteSubGridB;

  /// Taste quiz subtitle; one line
  ///
  /// In en, this message translates to:
  /// **'Optional. What the pictures miss.'**
  String get tasteSubNotes;

  /// Taste quiz subtitle; one line
  ///
  /// In en, this message translates to:
  /// **'Tap the one you\'d rather eat.'**
  String get tasteSubPair;

  /// Taste quiz title
  ///
  /// In en, this message translates to:
  /// **'Anything to leave out?'**
  String get tasteTitleAvoid;

  /// Taste quiz title
  ///
  /// In en, this message translates to:
  /// **'Big breakfast, or light?'**
  String get tasteTitleBreakfast;

  /// Taste quiz title on the build step
  ///
  /// In en, this message translates to:
  /// **'Building your plan'**
  String get tasteTitleBuilding;

  /// Taste quiz title
  ///
  /// In en, this message translates to:
  /// **'How much time to cook?'**
  String get tasteTitleCookTime;

  /// Taste quiz title; one line at most
  ///
  /// In en, this message translates to:
  /// **'Tap what looks good'**
  String get tasteTitleGridA;

  /// Taste quiz title
  ///
  /// In en, this message translates to:
  /// **'And these?'**
  String get tasteTitleGridB;

  /// Taste quiz title
  ///
  /// In en, this message translates to:
  /// **'Anything else?'**
  String get tasteTitleNotes;

  /// Taste quiz title
  ///
  /// In en, this message translates to:
  /// **'Cook it, or build it?'**
  String get tasteTitlePrep;

  /// Taste quiz title
  ///
  /// In en, this message translates to:
  /// **'Meat, or plants?'**
  String get tasteTitleProtein;

  /// Taste quiz title
  ///
  /// In en, this message translates to:
  /// **'Heat, or not?'**
  String get tasteTitleSpice;

  /// Taste quiz title
  ///
  /// In en, this message translates to:
  /// **'Rice, or bread?'**
  String get tasteTitleStarch;

  /// Caption while the model writes
  ///
  /// In en, this message translates to:
  /// **'Writing your day — usually 15 to 20 seconds.'**
  String get tasteWaiting;

  /// Caption after 30 s
  ///
  /// In en, this message translates to:
  /// **'Taking longer than usual. Still working.'**
  String get tasteWaitingLong;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Screen-reader label of a quick-add water button; amount is like +250
  ///
  /// In en, this message translates to:
  /// **'Add {amount} of water'**
  String waterAddSpoken(String amount);

  /// Water card when the read failed
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get waterLoadFailed;

  /// Heading of the water card on Home
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get waterTitle;

  /// Screen-reader label of the undo button on the water card
  ///
  /// In en, this message translates to:
  /// **'Undo last drink'**
  String get waterUndo;

  /// Weight card action with no readings yet
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get weightAdd;

  /// Caption when the trend is at the goal weight
  ///
  /// In en, this message translates to:
  /// **'7-day average · at your goal'**
  String get weightAtGoal;

  /// Caption under the trend weight
  ///
  /// In en, this message translates to:
  /// **'7-day average'**
  String get weightAverage;

  /// Signed weight change over two weeks, e.g. +1.2 kg
  ///
  /// In en, this message translates to:
  /// **'{change} {unit} in 2 weeks'**
  String weightChange(String change, String unit);

  /// Weight card with no readings
  ///
  /// In en, this message translates to:
  /// **'No readings yet. One a week is enough to see a direction.'**
  String get weightEmpty;

  /// Caption with distance from the goal weight
  ///
  /// In en, this message translates to:
  /// **'7-day average · {amount} {unit} from your goal'**
  String weightFromGoal(String amount, String unit);

  /// Error when the typed weight is not a number
  ///
  /// In en, this message translates to:
  /// **'Enter your weight as a number.'**
  String get weightNotANumber;

  /// Error for an out-of-range weight, metric
  ///
  /// In en, this message translates to:
  /// **'Weight must be between 25 and 350 kg.'**
  String get weightRangeKg;

  /// Error for an out-of-range weight, imperial
  ///
  /// In en, this message translates to:
  /// **'Weight must be between 55 and 770 lb.'**
  String get weightRangeLb;

  /// Caption in the weight sheet
  ///
  /// In en, this message translates to:
  /// **'First thing in the morning is the most comparable, but any time beats skipping it.'**
  String get weightSheetHint;

  /// Weight change over two weeks is near zero
  ///
  /// In en, this message translates to:
  /// **'steady over 2 weeks'**
  String get weightSteady;

  /// Heading of the weight card on Home
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightTitle;

  /// Title of the weight sheet
  ///
  /// In en, this message translates to:
  /// **'Today\'s weight'**
  String get weightToday;

  /// Weight card action once there are readings
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get weightUpdate;

  /// Switches weight units to kilograms
  ///
  /// In en, this message translates to:
  /// **'Use kilograms'**
  String get weightUseKilograms;

  /// Switches weight units to pounds
  ///
  /// In en, this message translates to:
  /// **'Use pounds'**
  String get weightUsePounds;

  /// Home-screen widget, under the big number of calories left
  ///
  /// In en, this message translates to:
  /// **'kcal left of {target}'**
  String widgetCaption(String target);

  /// Home-screen widget: meals logged today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meal today} other{{count} meals today}}'**
  String widgetMeals(int count);

  /// Home-screen widget on a day with no meals
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet'**
  String get widgetNothingYet;

  /// Home-screen widget before the app has run
  ///
  /// In en, this message translates to:
  /// **'Open the app to start'**
  String get widgetOpenToStart;

  /// Spoken label of the widget's camera button
  ///
  /// In en, this message translates to:
  /// **'Snap a meal'**
  String get widgetSnap;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
