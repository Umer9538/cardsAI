import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design/design_canvas.dart';
import '../../../../core/design/design_spread.dart';
import '../../../splash/presentation/splash_screen.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'auth_widgets.dart';

/// Common chrome for the inner auth artboards (Figma frames 09–15): the dark
/// canvas, the circular back button at (20, 71), and the title/subtitle block
/// at (20, 135) and (20, 181).
///
/// Title and subtitle boxes are given the artboard's full 388pt content width
/// rather than the widths Figma reports. Those text nodes are
/// `textAutoResize: WIDTH_AND_HEIGHT`, so their boxes are sized to Figma's cut
/// of Space Grotesk; ours sets wider and would wrap inside them. Both are
/// left-aligned, so widening the box does not move the text.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.onBack,
    this.subtitleHeight = 25,
    this.showBack = true,
    this.overlay,
    this.wideHeight = 660,
    this.height = DesignCanvas.designHeight,
  });

  /// The artboard height on a phone. More than the artboard's 926 when the
  /// form runs past it — Sign Up with its password guide and the Google and
  /// Apple buttons — so the canvas scrolls rather than clipping the footer.
  final double height;

  /// The artboard height on a wide window. The open iPhone Duo shows about
  /// 660 units at once; a form that can grow — a password strength guide,
  /// two error lines — asks for more so its button can still be scrolled to.
  final double wideHeight;

  final String title;
  final String subtitle;

  /// 25 for a one-line subtitle, 50 for two — matching the artboard.
  final double subtitleHeight;

  final List<Widget> children;
  final VoidCallback? onBack;
  final bool showBack;

  /// Modal content drawn over this screen, inside the same canvas so it scales
  /// and scrolls with it. A separate full-screen overlay would be transformed
  /// independently and drift out of register on any non-artboard size.
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        // These artboards are fixed compositions with bottom-pinned CTAs;
        // letting the keyboard resize them would move those off their marks.
        // The keyboard must be allowed to shrink the viewport.
        //
        // With this false — which is what fidelity to the artboard wanted — the
        // canvas keeps its full height behind the keyboard and the submit
        // button, which the design pins near the bottom, becomes physically
        // unreachable while typing. Letting the viewport shrink makes
        // DesignCanvas taller than its space, which turns it into a scroll, so
        // the button is always reachable.
        resizeToAvoidBottomInset: true,
        body: DesignSpread.wanted(context) && _stackable
            ? _wide(context)
            : DesignCanvas(
                background: AppColors.background,
                height: height,
                children: [
                  if (showBack)
                    Positioned(
                      left: 20,
                      top: 71,
                      width: 40,
                      height: 40,
                      child: BackCircleButton(onTap: onBack),
                    ),
                  Positioned(
                    left: 20,
                    top: 135,
                    width: 388,
                    height: 42,
                    // One line, and it ellipsises rather than wrapping.
                    //
                    // 42 is exactly one line of 28/42, and the subtitle sits at 181 —
                    // 46pt below — so a second line has nowhere to go. Without the
                    // cap, `Text` wraps and the overflow is simply *cut off*: "Create
                    // Your Carbs AI Account" rendered as "Create Your Carbs AI" and
                    // the screen looked like it had bad grammar rather than a layout
                    // bug. Ellipsis makes the next too-long title obvious instead of
                    // silently dropping its last word.
                    child: Text(
                      title,
                      style: AppTypography.authTitle(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Positioned(
                    left: 20,
                    top: 181,
                    width: 388,
                    height: subtitleHeight,
                    child: Text(subtitle, style: AppTypography.body()),
                  ),
                  // A short window — the folded iPhone Duo, an iPhone SE —
                  // shows about 760 of the 926 artboard, which put every
                  // button here below the fold under an empty middle. The
                  // same children, stacked from where the form starts.
                  if (DesignSpread.short(context) && _stackable)
                    Positioned(
                      left: 20,
                      top: children
                          .cast<Positioned>()
                          .map((c) => c.top!)
                          .reduce((a, b) => a < b ? a : b),
                      width: 388,
                      child: DesignSpread.restack(
                        children.cast<Positioned>(),
                        owner: context,
                      ),
                    )
                  else
                    ...children,
                  ?overlay,
                ],
              ),
      ),
    );
  }

  /// Whether every child is a plain positioned box, which is what the wide
  /// layout knows how to restack. Anything else keeps the phone layout.
  bool get _stackable => DesignSpread.stackable(children);

  /// A sign-in screen on a window wider than tall — the open iPhone Duo.
  ///
  /// The phone pins each screen's button near the bottom of a 926 artboard,
  /// which on a display 669 tall put it a scroll below a small centred form.
  /// Here the title takes the left column over the splash screen's stickers,
  /// and the screen's own children are stacked down the right column in the
  /// order the phone has them: the form, then the button 32 below it rather
  /// than across the phone's empty middle, then everything after at the
  /// phone's own spacing. Stacked, not positioned, so an error line or the
  /// password guide pushes the button down instead of drawing under it.
  Widget _wide(BuildContext context) {
    final rise = wideHeight - DesignCanvas.designHeight;

    return DesignCanvas(
      background: AppColors.background,
      width: DesignSpread.width,
      height: wideHeight,
      children: [
        for (final (asset, left, top, w, h, _) in splashStickers)
          DesignImage(
            asset: 'assets/images/splash/$asset',
            left: left,
            top: top + rise,
            width: w,
            height: h,
          ),
        if (showBack)
          Positioned(
            left: 20,
            top: 71,
            width: 40,
            height: 40,
            child: BackCircleButton(onTap: onBack),
          ),
        Positioned(
          left: 20,
          top: 135,
          width: 388,
          height: 42,
          child: Text(
            title,
            style: AppTypography.authTitle(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Positioned(
          left: 20,
          top: 181,
          width: 388,
          height: subtitleHeight,
          child: Text(subtitle, style: AppTypography.body()),
        ),
        Positioned(
          left: DesignSpread.column + 20,
          top: 135,
          width: 388,
          // The form, then the button 32 below it rather than across the
          // phone's empty middle, then the rest at the phone's spacing.
          child: DesignSpread.restack(
            children.cast<Positioned>(),
            owner: context,
          ),
        ),
        // The dialog fills whatever stack it is given, so on the spread its
        // scrim covers both columns; its card keeps the phone's position.
        ?overlay,
      ],
    );
  }
}
