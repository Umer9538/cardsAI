import 'dart:math' as math;
import '../../../l10n/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../diets/presentation/diets_screen.dart';
import '../../premium/presentation/widgets/premium_widgets.dart';

/// Favorites — Figma frames `40_Favorite-empty` (2002:853) and
/// `41_Favorite-empty` (2002:845).
///
/// Both artboards carry the name "Favorite-empty"; only frame 40 is actually
/// the empty state — 41 holds three saved plans. Treated here as the two
/// states of one screen.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key, this.plans, this.onBack});

  /// Overrides the repository, for tests that need a fixed list. Null means
  /// "read the real one".
  final List<DietPlan>? plans;

  final VoidCallback? onBack;

  static const double _cardHeight = 282;
  static const double _cardGap = 20;

  double _contentHeight(List<DietPlan> plans) {
    if (plans.isEmpty) return DesignCanvas.designHeight;
    final bottom =
        147 + plans.length * _cardHeight + (plans.length - 1) * _cardGap + 40;
    return bottom < DesignCanvas.designHeight
        ? DesignCanvas.designHeight
        : bottom;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved =
        plans ?? ref.watch(favoriteDietsProvider).value ?? const <DietPlan>[];

    final wide = DesignSpread.wanted(context);
    final empty = _emptyFavourites(context.l10n);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DesignCanvas(
        background: AppColors.background,
        width: DesignSpread.pageWidth(context),
        height: wide ? _wideHeight(saved) : _contentHeight(saved),
        children: [
          PremiumTopBar(title: context.l10n.favoritesTitle, onBack: onBack),
          // On a wide window the empty state is centred across both columns
          // and the saved plans are a two-column grid; see DesignSpread.
          if (saved.isEmpty && wide)
            Positioned(
              left: DesignSpread.column / 2,
              top: -_wideLift,
              width: DesignCanvas.designWidth,
              height: DesignCanvas.designHeight,
              child: Stack(clipBehavior: Clip.none, children: empty),
            )
          else if (saved.isEmpty)
            ...empty
          else
            for (final (i, plan) in saved.indexed)
              Positioned(
                left: 20 + (wide && i.isOdd ? DesignSpread.column : 0),
                top: 147 + (wide ? i ~/ 2 : i) * (_cardHeight + _cardGap),
                width: 388,
                child: DietCard(
                  plan: plan,
                  showFavourite: true,
                  // Un-hearting here removes the card from this very list.
                  onFavourite: () => ref
                      .read(dietRepositoryProvider)
                      .setFavorite(plan.id, favorite: false),
                ),
              ),
        ],
      ),
    );
  }

  /// How far the empty state moves up on a wide window, so the picture and
  /// its caption sit in the middle of a display about 660 tall.
  static const double _wideLift = 90;

  double _wideHeight(List<DietPlan> plans) {
    final rows = (plans.length + 1) ~/ 2;
    return plans.isEmpty
        ? 660
        : math.max(660, 147 + rows * _cardHeight + (rows - 1) * _cardGap + 40);
  }
}

List<Widget> _emptyFavourites(AppLocalizations l10n) => [
  const DesignImage(
    asset: 'assets/images/app/illus_no_notifications.png',
    left: 87,
    top: 289,
    width: 254,
    height: 216,
  ),
  Positioned(
    left: 87,
    top: 545,
    width: 254,
    height: 36,
    child: Text(
      l10n.favoritesEmptyTitle,
      style: AppTypography.cardTitle(),
      textAlign: TextAlign.center,
    ),
  ),
  Positioned(
    left: 87,
    top: 593,
    width: 254,
    height: 44,
    child: Text(
      l10n.favoritesEmptyBody,
      style: AppTypography.socialLabel(),
      textAlign: TextAlign.center,
    ),
  ),
];
