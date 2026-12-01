import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../premium/presentation/widgets/premium_widgets.dart';
import '../../../core/nutrition/dish_photo_credits.dart';
import '../../../core/nutrition/regional_foods.dart';
import 'legal_content.dart';
import '../../../l10n/l10n.dart';

/// Long-form text page — Figma frames `43_Terms and Conditions` (2002:804),
/// `44_Privacy Policy` (2002:781) and `45_Help` (2002:757).
///
/// One screen for all three: they differ only in title and copy. Content runs
/// well past the artboard, so the canvas is sized from the text and scrolls.
class LegalPageScreen extends StatelessWidget {
  const LegalPageScreen({
    super.key,
    required this.title,
    required this.blocks,
    this.onBack,
  }) : _page = null;

  const LegalPageScreen._({
    required this.title,
    required this.blocks,
    required _LegalPage page,
    this.onBack,
  }) : _page = page;

  /// The English title. Tests read it; the screen shows [_page]'s translation
  /// where there is one.
  final String title;

  /// Which of the three artboards this is, so the top bar can be translated
  /// — the factories below have no [BuildContext] to do it with. The policy
  /// text itself stays in English (see legal_content.dart).
  final _LegalPage? _page;
  final List<LegalBlock> blocks;
  final VoidCallback? onBack;

  /// Convenience constructors for the three artboards.
  factory LegalPageScreen.terms({VoidCallback? onBack}) => LegalPageScreen._(
    title: 'Terms and Conditions',
    page: _LegalPage.terms,
    blocks: termsAndConditions,
    onBack: onBack,
  );

  factory LegalPageScreen.privacy({VoidCallback? onBack}) => LegalPageScreen._(
    title: 'Privacy Policy',
    page: _LegalPage.privacy,
    blocks: privacyPolicy,
    onBack: onBack,
  );

  factory LegalPageScreen.help({VoidCallback? onBack}) => LegalPageScreen._(
    title: 'Help',
    page: _LegalPage.help,
    // Photo credits at the foot: CC BY requires the creator to be named
    // somewhere a person can read, and Help is the page people open.
    blocks: [...help, ...DishPhotoCredits.blocks, ...RegionalFood.credits],
    onBack: onBack,
  );

  /// Room the canvas has to reserve for the copy.
  ///
  /// An estimate, because `DesignCanvas` needs its height before the text is
  /// laid out. Deliberately generous: surplus is background you can scroll
  /// past, whereas an under-estimate clips the end of the document — and the
  /// end of a policy is where the contact address is.
  ///
  /// 44 characters a line, not 58. 15pt Space Grotesk across the 388pt column
  /// wraps at around 46, and the old figure only looked right because the
  /// original copy was made of short lines. Rewriting the policy into real
  /// paragraphs was exactly the case it got wrong.
  double get _contentHeight => 147.0 + _height(blocks) + 120;

  static double _blockHeight(LegalBlock b) =>
      b.isHeading ? 33 : 22.0 * (1 + b.text.length ~/ 44) + 12;

  static double _height(Iterable<LegalBlock> blocks) =>
      blocks.fold(0.0, (h, b) => h + _blockHeight(b));

  /// Where a wide window's second column starts: the heading nearest the
  /// middle of the text, so no section is split across the two columns.
  int get _splitIndex {
    final half = _height(blocks) / 2;
    var best = blocks.length;
    var bestDistance = double.infinity;
    var h = 0.0;
    for (final (i, b) in blocks.indexed) {
      if (b.isHeading && i > 0 && (h - half).abs() < bestDistance) {
        best = i;
        bestDistance = (h - half).abs();
      }
      h += _blockHeight(b);
    }
    return best;
  }

  /// Two columns of the same text on a window wider than tall — the open
  /// iPhone Duo — so a policy reads like a printed page across the display
  /// rather than a phone strip down the middle of it.
  double get _wideHeight {
    final split = _splitIndex;
    return 147.0 +
        math.max(_height(blocks.take(split)), _height(blocks.skip(split))) +
        120;
  }

  Widget _text(Iterable<LegalBlock> blocks) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (i, block) in blocks.indexed) ...[
        if (i > 0) SizedBox(height: block.isHeading ? 12 : 8),
        Text(
          block.text,
          style: block.isHeading
              ? AppTypography.body(color: AppColors.placeholder)
              : AppTypography.socialLabel(color: AppColors.placeholder),
        ),
      ],
    ],
  );

  /// Exposed so a test can check the estimate against what actually rendered.
  @visibleForTesting
  double get reservedHeight => _contentHeight;

  /// Artboard height of the pinned band: the bar sits at y=71 and is 40 tall.
  static const double _barBand = 130;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // The scale has to be known here so the pinned bar can be given a real
      // height. A full-bleed overlay would swallow every scroll gesture on the
      // page underneath — which it did, on the first attempt at this.
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = DesignSpread.wanted(context);
          final canvasWidth = DesignSpread.pageWidth(context);
          // The bar's canvas scales exactly as the page's does, so the title
          // sits over the text on every width; the side insets come off first
          // because the canvas keeps clear of them (zero on a phone).
          final scale =
              ((constraints.maxWidth -
                          DesignCanvas.sideInsets(context).horizontal) /
                      canvasWidth)
                  .clamp(0.0, DesignCanvas.defaultMaxScale);
          final band = _barBand * scale;

          return Stack(
            children: [
              DesignCanvas(
                background: AppColors.background,
                width: canvasWidth,
                height: wide ? _wideHeight : _contentHeight,
                children: [
                  if (wide) ...[
                    Positioned(
                      left: 20,
                      top: 147,
                      width: 388,
                      child: _text(blocks.take(_splitIndex)),
                    ),
                    Positioned(
                      left: DesignSpread.column + 20,
                      top: 147,
                      width: 388,
                      child: _text(blocks.skip(_splitIndex)),
                    ),
                  ] else
                    Positioned(
                      left: 20,
                      top: 147,
                      width: 388,
                      child: _text(blocks),
                    ),
                ],
              ),

              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: band,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.background,
                          AppColors.background,
                          AppColors.background.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.66, 1],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: band,
                child: DesignCanvas(
                  background: Colors.transparent,
                  width: canvasWidth,
                  height: _barBand,
                  children: [
                    PremiumTopBar(
                      title: switch (_page) {
                        _LegalPage.terms => context.l10n.moreTerms,
                        _LegalPage.privacy => context.l10n.morePrivacy,
                        _LegalPage.help => context.l10n.moreHelp,
                        null => title,
                      },
                      onBack: onBack,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

enum _LegalPage { terms, privacy, help }
