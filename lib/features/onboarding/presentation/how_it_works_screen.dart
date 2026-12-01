import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/models/nutrition_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/l10n.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';

/// How it works — a twelve-second demonstration of the scan loop, shown once
/// between the last onboarding page and sign-up.
///
/// **Not in the Figma file.** The three onboarding pages say what the app is
/// for and none of them shows it doing anything; the first time anyone saw a
/// scan was after an account, a quiz and a camera permission. This plays the
/// loop — photograph, read, itemise, correct — before any of that is asked
/// for.
///
/// It is drawn, not recorded. A video file adds megabytes, needs a player
/// plugin, and is wrong the first time a screen changes; this is the app's
/// own colours and type moving on one [AnimationController], so it costs a few
/// kilobytes and cannot go stale in a way a screenshot test would not catch.
///
/// Three things keep it honest, and each is deliberate:
///
///  * The plate is labelled **Example meal** for the whole run. Nothing here
///    came from the model, and a demonstration that reads as a result is the
///    fabricated-figure problem the release build refuses to have.
///  * No time is shown and nothing claims accuracy. The last step is the
///    *correction* — the estimate being wrong and fixed in one tap — because
///    that is the product's actual promise.
///  * It never blocks. "Get Started" is live from the first frame, so the
///    demonstration is something to watch rather than something to sit
///    through.
///
/// One shot, not a loop: a repeating animation never settles, and it would
/// keep moving under someone reading the last step. Under
/// `MediaQuery.disableAnimations` it opens on the finished state.
class HowItWorksScreen extends StatefulWidget {
  const HowItWorksScreen({super.key, this.onFinished, this.preview});

  /// Invoked from "Get Started".
  final VoidCallback? onFinished;

  /// Pins the timeline at a point in 0–1 and stops it there, so a test or a
  /// preview can render any step — the finished state is the tallest, and a
  /// default render would only ever reach the first frame.
  final double? preview;

  /// The whole run. Long enough to read four short lines, short enough that
  /// nobody reaches for the button out of impatience.
  static const Duration length = Duration(seconds: 12);

  @override
  State<HowItWorksScreen> createState() => _HowItWorksScreenState();
}

class _HowItWorksScreenState extends State<HowItWorksScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: HowItWorksScreen.length,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final pinned = widget.preview;
    if (pinned != null) {
      _run.value = pinned.clamp(0.0, 1.0);
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _run.value = 1;
    } else {
      _run.forward();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The same system-bar style as the auth screens that follow. Without it
    // this screen inherited onboarding's: dark status icons on a dark ground,
    // nearly invisible, and the last page's orange in the gesture-bar strip.
    // Found on a Pixel 4a — a test render has no system bars to show it.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: AnimatedBuilder(
          animation: _run,
          builder: (context, _) => _frame(context, _run.value),
        ),
      ),
    );
  }

  // The four steps and where each begins on the 0–1 timeline.
  static const List<double> _starts = [0, 0.22, 0.50, 0.78];
  static List<(String, String)> _copy(AppLocalizations l) => [
    (l.onboardingDemoStep1Title, l.onboardingDemoStep1Body),
    (l.onboardingDemoStep2Title, l.onboardingDemoStep2Body),
    (l.onboardingDemoStep3Title, l.onboardingDemoStep3Body),
    (l.onboardingDemoStep4Title, l.onboardingDemoStep4Body),
  ];

  int _stepAt(double t) {
    var step = 0;
    for (var i = 0; i < _starts.length; i++) {
      if (t >= _starts[i]) step = i;
    }
    return step;
  }

  /// 0 before [from], 1 after [to], eased between.
  double _span(double t, double from, double to) =>
      Curves.easeOut.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

  /// Which composition this window gets.
  ///
  /// The phone artboard on anything taller than it is wide — every phone, and
  /// the folded iPhone Duo. On a window wider than it is tall — the Duo open,
  /// which iOS hands to the app at 951x669 even though it asks for portrait —
  /// a composition of its own: photo on the left, the result and the button
  /// on the right. Contained onto that window the phone artboard shrank to a
  /// 309pt column of 11pt type in the middle of a 7.6" screen, which runs, and
  /// looks like an app that never expected to be there.
  ///
  /// Decided from the window, never from the device or its orientation, as
  /// Apple's Duo guidance asks: the same device produces both answers within
  /// one session, and folding mid-demo simply swaps composition without
  /// touching the animation's state.
  static _Geometry _geometryFor(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final sides = DesignCanvas.sideInsets(context);
    final wide = size.width - sides.horizontal > size.height;
    return wide ? _Geometry.wide : _Geometry.tall;
  }

  Widget _frame(BuildContext context, double t) {
    final g = _geometryFor(context);
    final step = _stepAt(t);
    final corrected = t >= 0.88;
    // The correction moves one figure and the total with it, over a beat, so
    // the eye can follow which number changed and why.
    final shift = _span(t, 0.88, 0.94);
    final beef = (280 + 140 * shift).round();
    final total = (610 * _span(t, 0.52, 0.72) + 140 * shift).round();

    return DesignCanvas(
      background: AppColors.background,
      // The whole composition on screen at once, everywhere — see
      // DesignFit.contain. Under `fit` Get Started fell below the fold on an
      // iPhone SE and on both iPhone Duo displays.
      fit: DesignFit.contain,
      width: g.width,
      height: g.height,
      children: [
        // Step dots. Four of them, so the length of the thing is visible
        // from its first second.
        Positioned(
          left: g.dots.left,
          top: g.dots.top,
          width: g.dots.width,
          height: 6,
          child: Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: i <= step ? AppColors.primary : AppColors.outline,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const SizedBox(height: 6),
                  ),
                ),
                if (i < 3) const SizedBox(width: 8),
              ],
            ],
          ),
        ),

        Positioned(
          left: g.copy.left,
          top: g.copy.top,
          width: g.copy.width,
          height: g.copy.height,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topLeft,
              children: [...previous, ?current],
            ),
            child: Column(
              key: ValueKey(step),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _copy(context.l10n)[step].$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.onboardingTitle(color: AppColors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  _copy(context.l10n)[step].$2,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(color: AppColors.placeholder),
                ),
              ],
            ),
          ),
        ),

        // The plate.
        Positioned(
          left: g.plate.left,
          top: g.plate.top,
          width: g.plate.width,
          height: g.plate.height,
          child: Opacity(
            opacity: _span(t, 0, 0.06),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/app/scan_food.webp',
                    fit: BoxFit.cover,
                  ),
                  // The shutter: one white frame, fading.
                  if (t > 0.14 && t < 0.22)
                    ColoredBox(
                      color: Colors.white.withValues(
                        alpha: 0.7 * (1 - _span(t, 0.14, 0.22)),
                      ),
                    ),
                  // The read: a band travelling down the photograph, twice.
                  if (step == 1)
                    Positioned(
                      left: 0,
                      right: 0,
                      // Enters above the photo and leaves below it: the
                      // travel is the photo's height plus the band's own.
                      top: -70 +
                          (g.plate.height + 70) *
                              (((t - 0.22) / 0.14) % 1.0),
                      height: 70,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x0045C588), Color(0xAA45C588)],
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xCC121212),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Text(
                          context.l10n.onboardingDemoExampleMeal,
                          style: AppTypography.divider(color: AppColors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // The result. One card that sizes to its rows — a fixed height here
        // is exactly the fitted-to-the-pixel box this codebase keeps paying
        // for at the 1.15x text ceiling.
        Positioned(
          left: g.result.left,
          top: g.result.top,
          width: g.result.width,
          child: Opacity(
            opacity: _span(t, 0.50, 0.55),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.inkMuted,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.outline),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.onboardingDemoEstimatedTotal,
                            style: AppTypography.socialLabel(
                              color: AppColors.placeholder,
                            ),
                          ),
                        ),
                        Text(
                          '$total ${NutritionFormat.kcalUnit}',
                          style: AppTypography.sectionTitle(
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _FoodRow(
                      name: 'Grilled beef',
                      kcal: beef,
                      portion: corrected ? '1½×' : '1×',
                      highlighted: corrected,
                      visible: _span(t, 0.54, 0.60),
                    ),
                    _FoodRow(
                      name: 'Roast potatoes',
                      kcal: 240,
                      portion: '1×',
                      visible: _span(t, 0.60, 0.66),
                    ),
                    _FoodRow(
                      name: 'Peppers and herbs',
                      kcal: 90,
                      portion: '1×',
                      visible: _span(t, 0.66, 0.72),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        Positioned(
          left: g.button.left,
          top: g.button.top,
          width: g.button.width,
          height: 50,
          child: PrimaryButton(
            label: context.l10n.onboardingGetStarted,
            onPressed: widget.onFinished,
          ),
        ),
      ],
    );
  }
}

/// One food in the demonstration's result card.
class _FoodRow extends StatelessWidget {
  const _FoodRow({
    required this.name,
    required this.kcal,
    required this.portion,
    required this.visible,
    this.highlighted = false,
  });

  final String name;
  final int kcal;
  final String portion;
  final double visible;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: visible,
      child: ConstrainedBox(
        // A floor, not a height: 22 + padding is this row's natural size and
        // therefore has no slack at a larger text scale.
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.content(name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.socialLabel(color: AppColors.white),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: highlighted ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: highlighted ? AppColors.primary : AppColors.outline,
                ),
              ),
              child: Text(
                portion,
                style: AppTypography.divider(color: AppColors.white),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 76,
              child: Text(
                '$kcal ${NutritionFormat.kcalUnit}',
                textAlign: TextAlign.right,
                maxLines: 1,
                style: AppTypography.socialLabel(color: AppColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where each piece of the demonstration sits, per composition.
///
/// Both are artboards in their own right, scaled by [DesignCanvas] like any
/// other — the tall one is the phone artboard, the wide one exists for windows
/// wider than they are tall. Every position lives here rather than in the
/// widget tree, so the two cannot disagree about which pieces exist.
class _Geometry {
  const _Geometry({
    required this.width,
    required this.height,
    required this.dots,
    required this.copy,
    required this.plate,
    required this.result,
    required this.button,
  });

  final double width;
  final double height;
  final Rect dots;
  final Rect copy;
  final Rect plate;

  /// Only left, top and width are used: the card sizes to its rows.
  final Rect result;
  final Rect button;

  static const tall = _Geometry(
    width: DesignCanvas.designWidth,
    height: DesignCanvas.designHeight,
    dots: Rect.fromLTWH(20, 74, 388, 6),
    copy: Rect.fromLTWH(20, 104, 388, 112),
    plate: Rect.fromLTWH(20, 232, 388, 236),
    result: Rect.fromLTWH(20, 484, 388, 0),
    button: Rect.fromLTWH(20, 826, 388, 50),
  );

  /// Photo left, result and button right; the button's bottom edge lines up
  /// with the photo's so the two columns end together.
  static const wide = _Geometry(
    width: 926,
    height: 540,
    dots: Rect.fromLTWH(40, 48, 846, 6),
    copy: Rect.fromLTWH(40, 72, 846, 100),
    plate: Rect.fromLTWH(40, 186, 420, 300),
    result: Rect.fromLTWH(486, 186, 400, 0),
    button: Rect.fromLTWH(486, 436, 400, 50),
  );
}
