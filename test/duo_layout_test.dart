import 'package:carbsai/core/design/design_canvas.dart';
import 'package:carbsai/features/app/presentation/home_screen.dart';
import 'package:carbsai/features/app/presentation/widgets/bottom_nav.dart';
import 'package:carbsai/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:carbsai/features/onboarding/presentation/how_it_works_screen.dart';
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
}
