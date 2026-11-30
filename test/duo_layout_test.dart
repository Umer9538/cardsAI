import 'package:carbsai/core/design/design_canvas.dart';
import 'package:carbsai/features/analysis/presentation/analysis_screen.dart';
import 'package:carbsai/features/app/presentation/home_screen.dart';
import 'package:carbsai/features/diets/presentation/diet_detail_screen.dart';
import 'package:carbsai/features/diets/presentation/diets_screen.dart';
import 'package:carbsai/features/favorites/presentation/favorites_screen.dart';
import 'package:carbsai/features/app/presentation/widgets/bottom_nav.dart';
import 'package:carbsai/features/auth/presentation/forgot_password_screen.dart';
import 'package:carbsai/features/auth/presentation/login_screen.dart';
import 'package:carbsai/features/auth/presentation/sign_up_screen.dart';
import 'package:carbsai/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:carbsai/features/onboarding/presentation/how_it_works_screen.dart';
import 'package:carbsai/features/diets/presentation/taste_quiz_screen.dart';
import 'package:carbsai/features/onboarding/presentation/onboarding_quiz_screen.dart';
import 'package:carbsai/features/onboarding/presentation/onboarding_screen.dart';
import 'package:carbsai/features/settings/presentation/legal_content.dart';
import 'package:carbsai/features/settings/presentation/legal_page_screen.dart';
import 'package:carbsai/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:carbsai/features/splash/presentation/splash_screen.dart';
import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/data/local/seed_data.dart';
import 'package:carbsai/features/premium/presentation/plan_detail_screen.dart';
import 'package:carbsai/features/premium/presentation/premium_offer_screen.dart';
import 'package:carbsai/features/premium/presentation/premium_plans_screen.dart';
import 'package:carbsai/core/recap/plate_recap.dart';
import 'package:carbsai/features/recap/presentation/plate_recap_screen.dart';
import 'package:carbsai/features/scan/presentation/describe_meal_screen.dart';
import 'package:carbsai/features/settings/presentation/change_password_screen.dart';
import 'package:carbsai/features/settings/presentation/profile_screen.dart';
import 'package:carbsai/features/settings/presentation/settings_screen.dart';
import 'package:carbsai/features/scan/presentation/food_search_screen.dart';
import 'package:carbsai/features/scan/presentation/scan_result_screen.dart';
import 'package:carbsai/features/scan/presentation/scanning_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';

/// iPhone Duo, and the shapes it shares with phones that were already being
/// shipped to.
///
/// Found by walking the real app on the Duo simulator: on both displays the
/// status bar is an 84pt column down the right edge, and the canvas drew
/// through it; and on the outer display — and an iPhone SE — the
/// demonstration's Get Started was below the fold. Neither failure throws, so
/// the overflow sweep cannot see either one; these measure positions.
void main() {
  setUpAll(loadDesignFonts);

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    required Size size,
    double right = 0,
    double bottom = 0,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    tester.view.viewPadding = FakeViewPadding(right: right, bottom: bottom);
    tester.view.padding = FakeViewPadding(right: right, bottom: bottom);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await designScope(
        MaterialApp(debugShowCheckedModeBanner: false, home: screen),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  const shapes = [
    ('iPhone SE', Size(375, 667), 0.0, 0.0),
    ('iPhone Duo folded', Size(466, 678), 84.0, 34.0),
    ('iPhone Duo open', Size(951, 669), 84.0, 34.0),
    ('iPhone 15', Size(393, 852), 0.0, 34.0),
  ];

  for (final (name, size, right, bottom) in shapes) {
    testWidgets('the demonstration fits whole on $name', (tester) async {
      await pump(
        tester,
        const HowItWorksScreen(preview: 1),
        size: size,
        right: right,
        bottom: bottom,
      );
      final button = tester.getRect(
        find.ancestor(
          of: find.text('Get Started'),
          matching: find.byType(PrimaryButton),
        ),
      );
      expect(button.bottom, lessThanOrEqualTo(size.height + 0.5),
          reason: 'Get Started ends at ${button.bottom} on a ${size.height} '
              'display');
      expect(button.right, lessThanOrEqualTo(size.width - right + 0.5),
          reason: 'Get Started runs into the status column');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('nothing is drawn under the Duo status column', (tester) async {
    const size = Size(466, 678);
    await pump(tester, const HomeScreen(), size: size, right: 84, bottom: 34);
    // Every piece of text on Home stays left of the column.
    for (final element in find.byType(Text).evaluate()) {
      final box = element.renderObject! as RenderBox;
      if (!box.hasSize || !box.attached) continue;
      // Both corners through the transform: the canvas is scaled, so a
      // local size added to a global position measures nothing real.
      final rect = Rect.fromPoints(
        box.localToGlobal(Offset.zero),
        box.localToGlobal(box.size.bottomRight(Offset.zero)),
      );
      if (rect.width == 0) continue;
      expect(rect.right, lessThanOrEqualTo(size.width - 84 + 0.5),
          reason: '"${(element.widget as Text).data}" reaches '
              '${rect.right.toStringAsFixed(1)} into the status column');
    }
  });

  testWidgets('the tab bar centres on the canvas, not the window', (
    tester,
  ) async {
    const size = Size(466, 678);
    await pump(tester, const HomeScreen(), size: size, right: 84, bottom: 34);
    final bar = tester.getRect(find.byType(AppBottomNav));
    const usable = 466 - 84;
    expect((bar.center.dx - usable / 2).abs(), lessThan(1),
        reason: 'tab bar centre ${bar.center.dx} vs canvas centre ${usable / 2}');
    expect(bar.right, lessThanOrEqualTo(usable + 0.5));
  });

  testWidgets('phones held upright are drawn exactly as before', (
    tester,
  ) async {
    // Zero side insets must mean zero change: the canvas still spans the
    // full window width on an ordinary phone.
    await pump(tester, const HomeScreen(),
        size: const Size(393, 852), bottom: 34);
    final canvas = tester.getRect(find.byType(DesignCanvas).first);
    expect(canvas.left, 0);
    expect(canvas.width, 393);
  });

  testWidgets('the open Duo gets the side-by-side demonstration', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, const HowItWorksScreen(preview: 1),
        size: size, right: 84, bottom: 34);
    final photo = tester.getRect(find.text('Example meal'));
    final total = tester.getRect(find.text('750 kcal'));
    expect(total.left, greaterThan(photo.right),
        reason: 'the result should sit beside the photo, not under it');
    // And it uses the screen: the canvas spans nearly all of the width the
    // status column leaves, rather than a phone column in the middle.
    final canvas = tester.getRect(find.byType(DesignCanvas).first);
    final drawn = tester.getRect(
      find.descendant(of: find.byType(DesignCanvas).first,
          matching: find.byType(FittedBox)).first,
    );
    expect(drawn.width, greaterThan((canvas.width - 84) * 0.9));
  });

  testWidgets('phones keep the stacked demonstration', (tester) async {
    await pump(tester, const HowItWorksScreen(preview: 1),
        size: const Size(393, 852), bottom: 34);
    final photo = tester.getRect(find.text('Example meal'));
    final total = tester.getRect(find.text('750 kcal'));
    expect(total.top, greaterThan(photo.bottom));
  });

  testWidgets('Home on the open Duo is two columns that fill the display', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, const HomeScreen(), size: size, right: 84, bottom: 34);
    final calories = tester.getRect(find.text('Count Your Daily Calories'));
    final dietPlan = tester.getRect(find.text('Diet Plan'));
    expect(dietPlan.left, greaterThan(calories.right),
        reason: 'the rest of Home should sit beside the day at a glance');
    final drawn = tester.getRect(
      find.descendant(of: find.byType(DesignCanvas).first,
          matching: find.byType(FittedBox)).first,
    );
    expect(drawn.width, greaterThan((size.width - 84) * 0.97),
        reason: 'the spread leaves ${(size.width - 84 - drawn.width).round()}'
            'pt unused');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home on a phone stays one column', (tester) async {
    await pump(tester, const HomeScreen(),
        size: const Size(393, 852), bottom: 34);
    final calories = tester.getRect(find.text('Count Your Daily Calories'));
    final dietPlan = tester.getRect(find.text('Diet Plan'));
    expect(dietPlan.top, greaterThan(calories.bottom));
  });

  testWidgets('the camera on the open Duo fills the glass, controls clear of the clock', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, const ScanningScreen(), size: size, right: 84, bottom: 34);
    final picture = tester.getRect(find.byType(BackdropFilter).first);
    expect(picture.right, closeTo(size.width, 1),
        reason: 'the picture stops short of the glass under the clock');
    final shutter = tester.getRect(find.text('Describe it'));
    final camera = tester.getRect(find.text('AI Camera').first);
    expect(shutter.left, greaterThan(size.width / 2),
        reason: 'the controls should be a panel beside the window');
    expect(camera.top, lessThan(size.height / 2));
    for (final label in ['Describe it', 'Search foods', 'AI Gallery']) {
      expect(tester.getRect(find.text(label)).right,
          lessThanOrEqualTo(size.width - 84),
          reason: '$label reaches into the status column');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the camera on a phone keeps the sheet under the window', (
    tester,
  ) async {
    await pump(tester, const ScanningScreen(),
        size: const Size(393, 852), bottom: 34);
    final describe = tester.getRect(find.text('Describe it'));
    expect(describe.top, greaterThan(852 * 0.8));
  });

  testWidgets('onboarding on the open Duo puts the words beside the art', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, OnboardingScreen(onFinished: () {}),
        size: size, right: 84, bottom: 34);
    final next = tester.getRect(find.text('Next'));
    expect(next.left, greaterThan((size.width - 84) / 2),
        reason: 'the button should sit in the right-hand column');
    expect(next.bottom, lessThanOrEqualTo(size.height));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a scan result on the open Duo puts the photo beside the list', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(
      tester,
      ScanResultScreen(
        result: ScanResult(
          id: 'preview',
          capturedAt: DateTime(2026, 8, 27, 13),
          items: SeedData.scannedFoods,
          photoPath: 'assets/images/app/scan_food.webp',
          confidence: FoodConfidence.high,
        ),
      ),
      size: size,
      right: 84,
      bottom: 34,
    );
    final photo = tester.getRect(find.byType(Image).first);
    expect(photo.height, closeTo(size.height, 2),
        reason: 'the photograph should fill its column top to bottom');
    final calories = tester.getRect(find.text('Calories'));
    expect(calories.left, greaterThan(photo.right - 1));
    final add = tester.getRect(find.text('Add to My Diet'));
    expect(add.left, greaterThan(photo.right - 1),
        reason: 'the button belongs under the list, not across the photo');
    expect(add.right, lessThanOrEqualTo(size.width - 84));
    expect(add.bottom, lessThanOrEqualTo(size.height));
    expect(tester.takeException(), isNull);
  });

  testWidgets('describe on the open Duo keeps Analyse under the box', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, const DescribeMealScreen(),
        size: size, right: 84, bottom: 34);
    final analyse = tester.getRect(find.text('Analyse'));
    final examples = tester.getRect(find.text('Try something like'));
    expect(examples.left, greaterThan(analyse.right),
        reason: 'the examples should have the right column');
    expect(analyse.bottom, lessThan(size.height),
        reason: 'Analyse should be on screen without scrolling');
    expect(tester.takeException(), isNull);
  });

  testWidgets('search on the open Duo lists results beside the box', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, FoodSearchScreen(results: SeedData.scannedFoods),
        size: size, right: 84, bottom: 34);
    final box = tester.getRect(find.text('Search a food or brand'));
    final first = tester.getRect(find.text(SeedData.scannedFoods.first.name));
    expect(first.left, greaterThan(box.right));
    expect(first.top, lessThan(box.bottom + 20),
        reason: 'the list should start level with the search box');
    expect(tester.takeException(), isNull);
  });

  testWidgets('log in on the open Duo is all on the glass without scrolling', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, const LoginScreen(), size: size, right: 84, bottom: 34);
    final logIn = tester.getRect(find.text('Log In'));
    final google = tester.getRect(find.text('Continue with Google'));
    expect(logIn.bottom, lessThanOrEqualTo(size.height),
        reason: 'Log In is below the fold');
    expect(google.left, greaterThan(logIn.right),
        reason: 'Google and Apple should take the second column');
    expect(google.right, lessThanOrEqualTo(size.width - 84));
    expect(tester.takeException(), isNull);
  });

  for (final (name, screen, button) in [
    ('sign up', const SignUpScreen(), 'Sign Up'),
    ('forgot password', const ForgotPasswordScreen(), 'Send Reset Link'),
  ]) {
    testWidgets('$name on the open Duo puts the form beside the title', (
      tester,
    ) async {
      const size = Size(951, 669);
      await pump(tester, screen, size: size, right: 84, bottom: 34);
      final submit = tester.getRect(find.text(button));
      expect(submit.bottom, lessThanOrEqualTo(size.height),
          reason: '$button is below the fold');
      expect(submit.left, greaterThan((size.width - 84) / 2),
          reason: 'the form should take the right column');
      expect(submit.right, lessThanOrEqualTo(size.width - 84));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Analysis on the open Duo puts the breakdown beside the trend', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, const AnalysisScreen(), size: size, right: 84, bottom: 34);
    final trend = tester.getRect(find.text('Calorie Trends'));
    final macros = tester.getRect(find.text('Macro Distribution'));
    expect(macros.left, greaterThan(trend.right));
    expect(macros.top, lessThan(trend.top),
        reason: 'the right column should start level with the header');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Diets on the open Duo is a two-column grid', (tester) async {
    const size = Size(951, 669);
    final plans = SeedData.dietPlans;
    await pump(tester, DietsScreen(allPlans: plans),
        size: size, right: 84, bottom: 34);
    final first = tester.getRect(find.text(plans[0].name).first);
    final second = tester.getRect(find.text(plans[1].name).first);
    expect(second.left, greaterThan(first.right));
    expect(second.top, closeTo(first.top, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings on the open Duo puts More and Log Out beside the list', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, const SettingsScreen(), size: size, right: 84, bottom: 34);
    final profile = tester.getRect(find.text('Profile'));
    final logOut = tester.getRect(find.text('Log Out'));
    expect(logOut.left, greaterThan(profile.right));
    expect(logOut.bottom, lessThan(size.height / 2),
        reason: 'Log Out should be near the top, not below the fold');
    expect(tester.takeException(), isNull);
  });

  for (final (name, screen, left, right) in [
    ('change password', const ChangePasswordScreen(), 'Current Password',
        'Save'),
    ('profile', const ProfileScreen(), 'Name', 'Save'),
  ]) {
    testWidgets('$name on the open Duo is two columns, all on the glass', (
      tester,
    ) async {
      const size = Size(951, 669);
      await pump(tester, screen, size: size, right: 84, bottom: 34);
      final a = tester.getRect(find.text(left));
      final b = tester.getRect(find.text(right));
      expect(b.left, greaterThan(a.right),
          reason: '$right should be in the right column');
      expect(b.bottom, lessThanOrEqualTo(size.height),
          reason: '$right is below the fold');
      expect(b.right, lessThanOrEqualTo(size.width - 84));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a page on a phone is unchanged', (tester) async {
    await pump(tester, const ChangePasswordScreen(),
        size: const Size(393, 852), bottom: 34);
    final current = tester.getRect(find.text('Current Password'));
    final save = tester.getRect(find.text('Save'));
    expect(save.top, greaterThan(current.bottom + 300),
        reason: 'the phone keeps Save at the bottom of the artboard');
  });

  for (final (name, screen, left, right) in [
    ('premium offer', const PremiumOfferScreen(), 'One Time Offer',
        'Go With Premium'),
    ('premium plans', const PremiumPlansScreen(),
        'Take Nutrition to the Next Level', 'Annual Plan'),
  ]) {
    testWidgets('$name on the open Duo is two columns, all on the glass', (
      tester,
    ) async {
      const size = Size(951, 669);
      await pump(tester, screen, size: size, right: 84, bottom: 34);
      final a = tester.getRect(find.text(left));
      final b = tester.getRect(find.text(right));
      expect(b.left, greaterThan(a.right),
          reason: '$right should be in the right column');
      expect(b.bottom, lessThanOrEqualTo(size.height));
      expect(b.right, lessThanOrEqualTo(size.width - 84));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a diet plan on the open Duo puts the plan beside the numbers', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(tester, DietDetailScreen(plan: SeedData.dietPlans.first),
        size: size, right: 84, bottom: 34);
    final calories = tester.getRect(find.text('Calories'));
    final how = tester.getRect(find.text('How It Works'));
    expect(how.left, greaterThan(calories.right));
    expect(how.top, lessThan(size.height / 3),
        reason: 'the plan should start at the top of the right column');
    expect(tester.takeException(), isNull);
  });

  testWidgets('favourites on the open Duo are a two-column grid', (
    tester,
  ) async {
    const size = Size(951, 669);
    final plans = SeedData.dietPlans.take(2).toList();
    await pump(tester, FavoritesScreen(plans: plans),
        size: size, right: 84, bottom: 34);
    final first = tester.getRect(find.text(plans[0].name).first);
    final second = tester.getRect(find.text(plans[1].name).first);
    expect(second.left, greaterThan(first.right));
    expect(tester.takeException(), isNull);
  });

  for (final (name, screen, question, button) in [
    ('goal quiz', const OnboardingQuizScreen(), 'What brings you here?',
        'Continue'),
    ('taste quiz', const TasteQuizScreen(), 'Tap what looks good', 'Next'),
  ]) {
    testWidgets('the $name on the open Duo puts the answers beside the question',
        (tester) async {
      const size = Size(951, 669);
      await pump(tester, screen, size: size, right: 84, bottom: 34);
      final q = tester.getRect(find.text(question));
      final b = tester.getRect(find.text(button));
      expect(b.bottom, lessThanOrEqualTo(size.height),
          reason: '$button is below the fold');
      expect(b.left, lessThan(q.right),
          reason: '$button should sit in the question\'s column');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the splash on the open Duo fills the display', (tester) async {
    const size = Size(951, 669);
    await pump(tester, const SplashScreen(), size: size, right: 84, bottom: 34);
    await tester.pump(const Duration(seconds: 2));
    final drawn = tester.getRect(find.byType(DesignCanvas).first);
    expect(drawn.width, greaterThan(size.width - 84 - 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a policy on the open Duo reads in two columns', (tester) async {
    const size = Size(951, 669);
    await pump(
      tester,
      const LegalPageScreen(title: 'Privacy Policy', blocks: privacyPolicy),
      size: size,
      right: 84,
      bottom: 34,
    );
    final texts = find.descendant(
      of: find.byType(DesignCanvas).first,
      matching: find.byType(Text),
    );
    final lefts = {
      for (final e in texts.evaluate())
        (tester.getRect(find.byWidget(e.widget)).left / 100).floor(),
    };
    expect(lefts.length, greaterThanOrEqualTo(2),
        reason: 'the text should start in two places across the display');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a dialog on the open Duo dims the status column too', (
    tester,
  ) async {
    const size = Size(951, 669);
    await pump(
      tester,
      const Scaffold(
        body: DesignCanvas(
          background: Colors.black,
          children: [ConfirmDialog(title: 'Sure?', body: 'Really.', primaryLabel: 'Yes')],
        ),
      ),
      size: size,
      right: 84,
      bottom: 34,
    );
    final strip = find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == const Color(0x80000000),
    );
    final rects = [for (final e in strip.evaluate()) tester.getRect(find.byWidget(e.widget))];
    expect(rects.any((r) => r.right >= size.width - 1 && r.left >= size.width - 85),
        isTrue, reason: 'nothing dims the strip under the clock');
  });

  testWidgets('a dialog on a phone adds nothing beside the canvas', (
    tester,
  ) async {
    await pump(
      tester,
      const Scaffold(
        body: DesignCanvas(
          background: Colors.black,
          children: [ConfirmDialog(title: 'Sure?', body: 'Really.', primaryLabel: 'Yes')],
        ),
      ),
      size: const Size(393, 852),
      bottom: 34,
    );
    expect(tester.takeException(), isNull);
  });

  // Short windows: the folded Duo shows about 760 of the 926 artboard and an
  // iPhone SE about 761, so a button pinned near the artboard's bottom was
  // below the fold under an empty middle. Each must now be on the glass.
  for (final (shape, size, right) in const [
    ('the folded Duo', Size(466, 678), 84.0),
    ('an iPhone SE', Size(375, 667), 0.0),
  ]) {
    for (final (name, screen, button) in [
      ('log in', const LoginScreen(), 'Log In'),
      ('sign up', const SignUpScreen(), 'Sign Up'),
      ('forgot password', const ForgotPasswordScreen(), 'Send Reset Link'),
      ('change password', const ChangePasswordScreen(), 'Save'),
      ('describe', const DescribeMealScreen(), 'Analyse'),
      ('goal quiz', const OnboardingQuizScreen(), 'Continue'),
      ('taste quiz', const TasteQuizScreen(), 'Next'),
    ]) {
      testWidgets('$name on $shape has $button clear of the home indicator', (
        tester,
      ) async {
        // As iOS, so Log In carries its Apple button — run as Android the
        // stack is 70 shorter and this passed while Log In sat under the
        // indicator on a real Duo.
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await pump(tester, screen, size: size, right: right, bottom: 34);
        // The whole button, not its label: the label can be on the glass
        // while the lower half of the button is under the indicator.
        final rect = tester.getRect(
          find
              .ancestor(
                of: find.text(button).last,
                matching: find.byWidgetPredicate(
                  (w) => const {'PrimaryButton', 'StickerButton'}
                      .contains(w.runtimeType.toString()),
                ),
              )
              .first,
        );
        expect(rect.bottom, lessThanOrEqualTo(size.height - 34),
            reason: '$button reaches under the home indicator');
        expect(rect.right, lessThanOrEqualTo(size.width - right));
        expect(tester.takeException(), isNull);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  // Profile is genuinely longer than a short window — eight fields — so it
  // scrolls; what it must not do is leave the phone's empty middle above Save.
  testWidgets('profile on the folded Duo has no gap above Save', (tester) async {
    await pump(tester, const ProfileScreen(),
        size: const Size(466, 678), right: 84, bottom: 34);
    final goal = tester.getRect(find.text('Goal & targets'));
    final save = tester.getRect(find.text('Save'));
    // Text to text: the row's padding, the phone's gap, the button's inset.
    expect(save.top - goal.bottom, lessThan(110),
        reason: 'an empty band sits between the last field and Save');
  });

  testWidgets('folding mid-scan hands the camera over and lays out again', (
    tester,
  ) async {
    await pump(tester, const ScanningScreen(),
        size: const Size(466, 678), right: 84, bottom: 34);
    final folded = tester.getRect(find.text('Describe it'));
    tester.view.physicalSize = const Size(951, 669);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final open = tester.getRect(find.text('Describe it'));
    expect(open.left, greaterThan(folded.left + 100),
        reason: 'the open display should get the panel layout');
    expect(tester.takeException(), isNull);
  });

  // Folding while typing must keep the field: its text, its focus and so its
  // keyboard. Each of these used to rebuild the field on a fold, because the
  // field moved between the folded and open layouts' columns.
  for (final (name, screen, field) in [
    ('change password', const ChangePasswordScreen(), 2),
    ('profile', const ProfileScreen(), 4), // Height: moves column
    ('describe', const DescribeMealScreen(), 0),
    ('food search', const FoodSearchScreen(), 0),
    ('log in', const LoginScreen(), 1),
  ]) {
    for (final (from, to) in const [
      (Size(466, 678), Size(951, 669)),
      (Size(951, 669), Size(466, 678)),
    ]) {
      testWidgets(
          '$name keeps the field being typed in across a fold '
          '(${from.width.toInt()} to ${to.width.toInt()})', (tester) async {
        await pump(tester, screen, size: from, right: 84, bottom: 34);
        final target = find.byType(EditableText).at(field);
        await tester.tap(target, warnIfMissed: false);
        await tester.enterText(target, '123');
        await tester.pump();
        final before = tester.state<EditableTextState>(target);
        expect(before.widget.focusNode.hasFocus, isTrue);

        tester.view.physicalSize = to;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        final after = find.byWidgetPredicate(
          (w) => w is EditableText && w.controller.text == '123',
        );
        expect(after, findsOneWidget, reason: 'the typed text was lost');
        final state = tester.state<EditableTextState>(after);
        expect(state.widget.focusNode.hasFocus, isTrue,
            reason: 'the field lost focus, so the keyboard closed');
        expect(identical(state, before), isTrue,
            reason: 'the field was rebuilt from scratch');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Subscribe buys from plan detail, with no review step', (
    tester,
  ) async {
    await pump(
      tester,
      PlanDetailScreen(plan: SubscriptionPlan.catalogue[0]),
      size: const Size(393, 852),
      bottom: 34,
    );
    expect(find.text('Payment Method'), findsNothing);
    expect(find.textContaining('Google Pay'), findsNothing);
    await tester.tap(find.textContaining('Subscribe'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Congratulation!'), findsOneWidget,
        reason: 'a completed purchase should confirm on plan detail');
    expect(tester.takeException(), isNull);
  });

  // The recap's Share is the point of the screen; on every shape it has to be
  // on the glass, and so does the card's wordmark — the bottom of a shared card.
  for (final (shape, size, right) in const [
    ('a phone', Size(393, 852), 0.0),
    ('an iPhone SE', Size(375, 667), 0.0),
    ('the folded Duo', Size(466, 678), 84.0),
    ('the open Duo', Size(951, 669), 84.0),
  ]) {
    testWidgets('plate recap on $shape shows the whole card and Share', (
      tester,
    ) async {
      await pump(
        tester,
        PlateRecapScreen(
          month: DateTime(2026, 11),
          recap: PlateRecap(
            month: DateTime(2026, 11),
            photos: List.filled(12, 'assets/images/app/scan_food.webp'),
            plates: 41,
            days: 23,
          ),
        ),
        size: size,
        right: right,
        bottom: 34,
      );
      final share = tester.getRect(find.text('Share'));
      final wordmark = tester.getRect(find.text('Snap. Log. Done.'));
      expect(share.bottom, lessThanOrEqualTo(size.height - 34),
          reason: 'Share is under the home indicator or the fold');
      expect(wordmark.bottom, lessThanOrEqualTo(size.height),
          reason: 'the card is cut off above its wordmark');
      expect(tester.takeException(), isNull);
    });
  }

  // Apple's rule, and the Duo guidance: photos and backgrounds run to the edge
  // of the display, under the status column; only controls stay out of it.
  // These screens used to stop their picture at the column and leave a band.
  group('full-bleed pictures reach the glass on the folded Duo', () {
    const folded = Size(466, 678);

    testWidgets('the camera', (tester) async {
      await pump(tester, const ScanningScreen(), size: folded, right: 84, bottom: 34);
      final picture = tester.getRect(find.byType(BackdropFilter).first);
      expect(picture.right, closeTo(folded.width, 1),
          reason: 'the picture stops at the status column');
      for (final label in ['AI Camera', 'AI Gallery', 'Search foods']) {
        expect(tester.getRect(find.text(label).last).right,
            lessThanOrEqualTo(folded.width - 84),
            reason: '$label is under the status column');
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a scan result\'s photo', (tester) async {
      await pump(
        tester,
        ScanResultScreen(
          result: ScanResult(
            id: 'p',
            capturedAt: DateTime(2026, 8, 27, 13),
            items: SeedData.scannedFoods,
            photoPath: 'assets/images/app/scan_food.webp',
            confidence: FoodConfidence.high,
          ),
        ),
        size: folded,
        right: 84,
        bottom: 34,
      );
      final photo = tester.getRect(find.byType(Image).first);
      expect(photo.right, closeTo(folded.width, 1));
      expect(tester.getRect(find.text('Calories')).right,
          lessThanOrEqualTo(folded.width - 84));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a diet\'s photo', (tester) async {
      await pump(tester, DietDetailScreen(plan: SeedData.dietPlans.first),
          size: folded, right: 84, bottom: 34);
      final photo = tester.getRect(find.byType(Image).first);
      expect(photo.right, closeTo(folded.width, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('on a phone the photo is exactly the screen width', (tester) async {
      await pump(tester, DietDetailScreen(plan: SeedData.dietPlans.first),
          size: const Size(393, 852), bottom: 34);
      final photo = tester.getRect(find.byType(Image).first);
      expect(photo.left, closeTo(0, 0.5));
      expect(photo.right, closeTo(393, 0.5));
    });
  });
}
