import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/l10n.dart';
import 'widgets/round_next_button.dart';

/// The content that varies between Figma frames `02`–`04`. Everything else on
/// those three artboards is identical down to the pixel, so the layout lives in
/// [_OnboardingPage] and only this record changes per page.
class _Page {
  const _Page({
    required this.background,
    required this.illustration,
    required this.illustrationLeft,
    required this.illustrationWidth,
    required this.title,
    required this.body,
  });

  final Color background;
  final String illustration;
  final double illustrationLeft;
  final double illustrationWidth;
  /// Read from the localisations at build time, so the list stays a plain
  /// table rather than something rebuilt per locale.
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) body;
}

final List<_Page> _pages = [
  _Page(
    background: AppColors.lilac,
    illustration: 'assets/images/onboarding/illus_1.png',
    illustrationLeft: 62,
    illustrationWidth: 304.33,
    title: (l) => l.onboardingPage1Title,
    body: (l) => l.onboardingPage1Body,
  ),
  _Page(
    background: AppColors.accentGreen,
    illustration: 'assets/images/onboarding/illus_2.png',
    illustrationLeft: 84,
    illustrationWidth: 260,
    title: (l) => l.onboardingPage2Title,
    // Back to the artboard's promise, and now every word of it is true: the
    // app logs calories and macros through the scan pipeline, water through
    // `WaterCard`, and activity through `ActivityCard`. The sentence was
    // briefly narrowed to "calories, macros and weight" because two thirds of
    // it was untrue — a first screen that overstates is what store reviews
    // call bait — and widening it again was a reason to build the features
    // rather than to edit the copy back.
    body: (l) => l.onboardingPage2Body,
  ),
  _Page(
    background: AppColors.accentOrange,
    illustration: 'assets/images/onboarding/illus_3.png',
    illustrationLeft: 81,
    illustrationWidth: 266.33,
    title: (l) => l.onboardingPage3Title,
    body: (l) => l.onboardingPage3Body,
  ),
];

/// Onboarding — Figma frames `02_Onboarding Screen 1` (2002:2213),
/// `03_Onboarding Screen 2` (2002:2085) and `04_Onboarding Screen 3`
/// (2002:1971).
///
/// The artboards carry no page-dot indicator, so the only way forward is the
/// round button; it is wired to advance the [PageView] and, on the last page,
/// to call [onFinished].
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.onFinished, this.initialPage = 0});

  /// Invoked from "Get Started" on the final page. Left null until the auth
  /// flow (frames 05–15) exists.
  final VoidCallback? onFinished;

  /// Page to open on. Exists so each artboard can be rendered in isolation by
  /// the design-comparison test.
  final int initialPage;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _controller =
      PageController(initialPage: widget.initialPage);
  late int _index = widget.initialPage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _advance() {
    if (_index == _pages.length - 1) {
      widget.onFinished?.call();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Every onboarding background is light, so the system status bar needs
      // dark glyphs on all three pages.
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _pages[_index].background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _pages[_index].background,
        body: PageView.builder(
          controller: _controller,
          itemCount: _pages.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (context, i) => _OnboardingPage(
            page: _pages[i],
            isLast: i == _pages.length - 1,
            onNext: _advance,
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.page,
    required this.isLast,
    required this.onNext,
  });

  final _Page page;
  final bool isLast;
  final VoidCallback onNext;

  /// The landscape composition's artboard: the open iPhone Duo's own
  /// proportions once its status column is set aside (867x669), so `cover`
  /// fills it edge to edge with almost nothing cropped.
  static const double _wideWidth = 926;
  static const double _wideHeight = 714;

  /// How much larger the illustration draws in the landscape composition.
  /// It has the whole left half to itself there.
  static const double _wideArt = 1.45;

  @override
  Widget build(BuildContext context) {
    if (DesignSpread.wanted(context)) return _wide(context);
    return DesignCanvas(
      background: page.background,
      // Full-bleed illustration; nothing sits near the bottom edge.
      fit: DesignFit.cover,
      children: [
        // The artboards mock up an iOS status bar at y=0..47. That region is
        // left empty here so the real system status bar shows through.
        Positioned(
          left: 20,
          top: 566,
          width: 388,
          height: 84,
          child: Text(
            page.title(context.l10n),
            style: AppTypography.onboardingTitle(),
            textAlign: TextAlign.center,
          ),
        ),
        Positioned(
          left: 20,
          top: 662,
          width: 388,
          height: 50,
          child: Text(
            page.body(context.l10n),
            style: AppTypography.onboardingBody(),
            textAlign: TextAlign.center,
          ),
        ),
        // White backing shape. Exported with its 32px drop shadow baked in,
        // which is why it sits at (109, 738) rather than the node's (141, 770).
        const DesignImage(
          asset: 'assets/images/onboarding/blob.png',
          left: 109,
          top: 738,
          width: 212,
          height: 188,
        ),
        Positioned(
          left: 165,
          top: 788,
          width: 100,
          height: 100,
          child: RoundNextButton(
            onTap: onNext,
            label: isLast
                ? context.l10n.onboardingGetStartedTwoLine
                : context.l10n.onboardingNext,
            showArrow: !isLast,
          ),
        ),
        DesignImage(
          asset: page.illustration,
          left: page.illustrationLeft,
          top: 105,
          width: page.illustrationWidth,
          height: 364,
        ),
      ],
    );
  }

  /// Onboarding on a window wider than tall — the open iPhone Duo.
  ///
  /// The phone composition drawn there was the phone, small, in the middle of
  /// a screen filled only by its background colour: correct, and plainly not
  /// made for the device. This is the same page laid out for the shape: the
  /// illustration large on the left, the words and the button on the right,
  /// with the white tab still rising from the bottom edge as the design has
  /// it. Every piece is the phone's own — same assets, same type, same button.
  Widget _wide(BuildContext context) {
    const columnLeft = 470.0;
    const columnWidth = 416.0;
    const columnCentre = columnLeft + columnWidth / 2;
    final artWidth = page.illustrationWidth * _wideArt;
    const artHeight = 364 * _wideArt;

    // The tab and the button keep the phone's offset from each other: the
    // shape was exported with its shadow, so the button sits 56 across and 50
    // down from the image's corner.
    const blobLeft = columnCentre - 106;
    const blobTop = _wideHeight - 188;

    return DesignCanvas(
      background: page.background,
      fit: DesignFit.cover,
      width: _wideWidth,
      height: _wideHeight,
      children: [
        DesignImage(
          asset: page.illustration,
          left: 233 - artWidth / 2,
          top: (_wideHeight - artHeight) / 2,
          width: artWidth,
          height: artHeight,
        ),
        // One column rather than two fixed boxes: at this width a title is
        // one line or two depending on the page, and a body pinned 96 below
        // the title's top left a hole under every one-line title.
        Positioned(
          left: columnLeft,
          top: 200,
          width: columnWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                page.title(context.l10n),
                style: AppTypography.onboardingTitle(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Text(
                page.body(context.l10n),
                style: AppTypography.onboardingBody(),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const DesignImage(
          asset: 'assets/images/onboarding/blob.png',
          left: blobLeft,
          top: blobTop,
          width: 212,
          height: 188,
        ),
        Positioned(
          left: blobLeft + 56,
          top: blobTop + 50,
          width: 100,
          height: 100,
          child: RoundNextButton(
            onTap: onNext,
            label: isLast
                ? context.l10n.onboardingGetStartedTwoLine
                : context.l10n.onboardingNext,
            showArrow: !isLast,
          ),
        ),
      ],
    );
  }
}
