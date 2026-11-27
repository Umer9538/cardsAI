import 'package:flutter/material.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _run,
        builder: (context, _) => _frame(_run.value),
      ),
    );
  }

  // The four steps and where each begins on the 0–1 timeline.
  static const List<double> _starts = [0, 0.22, 0.50, 0.78];
  static const List<(String, String)> _copy = [
    ('Snap your plate', 'Or describe it in words. Both work.'),
    ('CarbsAI reads it', 'It finds each food and estimates the portion.'),
    ('Every item, with its numbers', 'Calories and macros, food by food.'),
    ('Wrong? Fix it in one tap', 'Correcting an estimate is always free.'),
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

  Widget _frame(double t) {
    final step = _stepAt(t);
    final corrected = t >= 0.88;
    // The correction moves one figure and the total with it, over a beat, so
    // the eye can follow which number changed and why.
    final shift = _span(t, 0.88, 0.94);
    final beef = (280 + 140 * shift).round();
    final total = (610 * _span(t, 0.52, 0.72) + 140 * shift).round();

    return DesignCanvas(
      background: AppColors.background,
      children: [
        // Step dots. Four of them, so the length of the thing is visible
        // from its first second.
        Positioned(
          left: 20,
          top: 74,
          width: 388,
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
          left: 20,
          top: 104,
          width: 388,
          height: 112,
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
                  _copy[step].$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.onboardingTitle(color: AppColors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  _copy[step].$2,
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
          left: 20,
          top: 232,
          width: 388,
          height: 236,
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
                      top: -70 + 306 * (((t - 0.22) / 0.14) % 1.0),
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
                          'Example meal',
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
          left: 20,
          top: 484,
          width: 388,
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
                            'Estimated total',
                            style: AppTypography.socialLabel(
                              color: AppColors.placeholder,
                            ),
                          ),
                        ),
                        Text(
                          '$total kcal',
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
          left: 20,
          top: 826,
          width: 388,
          height: 50,
          child: PrimaryButton(
            label: 'Get Started',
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
                name,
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
                '$kcal kcal',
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
