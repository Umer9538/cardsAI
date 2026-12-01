import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';
import 'widgets/premium_widgets.dart';
import '../../../l10n/l10n.dart';

/// Premium offer — Figma frame `16_Premium offer` (2002:1713).
///
/// The only frame in the flow with a close button rather than a back button,
/// and the only one offering a way past the paywall ("Skip").
class PremiumOfferScreen extends StatelessWidget {
  const PremiumOfferScreen({
    super.key,
    this.onClose,
    this.onUpgrade,
    this.onSkip,
  });

  final VoidCallback? onClose;
  final VoidCallback? onUpgrade;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final wide = DesignSpread.wanted(context);
    final l10n = context.l10n;
    final art = <Widget>[
      // Decorative wash behind the header, at 30% opacity in the file.
      const DesignImage(
        asset: 'assets/images/premium/bg_graphics.png',
        left: 34,
        top: 86,
        width: 364.33,
        height: 231,
        opacity: 0.3,
      ),
      Positioned(
        left: 53,
        top: 173,
        width: 322,
        height: 42,
        child: Text(
          l10n.premiumOneTimeOffer,
          style: AppTypography.authTitle(),
          textAlign: TextAlign.center,
        ),
      ),
      Positioned(
        left: 53,
        top: 227,
        width: 322,
        height: 50,
        child: Text(
          l10n.premiumOfferBody,
          style: AppTypography.body(),
          textAlign: TextAlign.center,
        ),
      ),
      const DesignImage(
        asset: 'assets/images/premium/illus_gifts.png',
        left: 55,
        top: 366,
        width: 318,
        height: 199,
      ),
    ];
    final offer = <Widget>[
      // Full content width, no fixed height, and it starts higher.
      //
      // The artboard's 322 x 42 box held "50% OFF Your First Year" — the
      // line that had to go, because there is no introductory offer
      // behind it. The replacement is longer, wraps to two lines at 28pt,
      // and the 42pt box is exactly one line tall, so the second line was
      // clipped: the screen read "Everything, without the" and stopped.
      // A sentence that ends mid-phrase on the paywall is worse than the
      // claim it replaced.
      //
      // It sizes to its own content now. The gap between the artwork
      // (ends y=565) and the button (y=693) is 128pt, which is three
      // lines of room for a two-line sentence.
      Positioned(
        left: 20,
        top: 597,
        width: 388,
        child: Text(
          l10n.premiumOfferHeadline,
          style: AppTypography.authTitle(),
          textAlign: TextAlign.center,
        ),
      ),
      Positioned(
        left: 20,
        top: 693,
        width: 388,
        height: 50,
        child: PrimaryButton(label: l10n.premiumGoWith, onPressed: onUpgrade),
      ),
      Positioned(
        left: 20,
        top: 767,
        width: 388,
        height: 27,
        child: GestureDetector(
          onTap: onSkip,
          behavior: HitTestBehavior.opaque,
          child: Text(
            l10n.skip,
            style: AppTypography.buttonLabel(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: DesignCanvas(
          background: AppColors.background,
          width: wide ? DesignSpread.width : DesignCanvas.designWidth,
          height: wide ? _wideHeight : DesignCanvas.designHeight,
          children: wide
              ? [
                  ...DesignSpread.children(
                    left: art,
                    right: offer,
                    rightFrom: 597,
                    rightTo: _wideOfferTop,
                    height: DesignCanvas.designHeight,
                  ),
                  // The close button stays in the top corner of the screen,
                  // which on the spread is the right column's.
                  Positioned(
                    left: DesignSpread.column,
                    top: 0,
                    width: DesignCanvas.designWidth,
                    height: 160,
                    child: PremiumTopBar(onClose: onClose),
                  ),
                ]
              : [...art, PremiumTopBar(onClose: onClose), ...offer],
        ),
      ),
    );
  }

  /// On a window wider than tall — the open iPhone Duo — the heading and
  /// artwork take the left column and the offer the right, centred down it,
  /// so the button is beside the picture rather than a scroll below it.
  static const double _wideHeight = 660;

  /// The offer block (heading, button, Skip) is about 200 tall.
  static const double _wideOfferTop = 230;
}
