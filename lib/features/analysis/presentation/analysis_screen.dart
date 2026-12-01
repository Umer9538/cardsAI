import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/providers/providers.dart';
import '../../../l10n/l10n.dart';
import '../../app/presentation/widgets/bottom_nav.dart';
import '../../app/presentation/widgets/segmented_tabs.dart';
import 'analysis_controller.dart';
import 'widgets/analysis_charts.dart';
import 'widgets/analysis_extras.dart';
import '../../recap/presentation/plate_recap_entry.dart';

/// Analysis — Figma frame `26_Analysis` (2002:1262).
///
/// Both charts are drawn from the diary now; the artboard's two rasters are no
/// longer used. See `widgets/analysis_charts.dart` for where the drawn versions
/// depart from the exports and why.
class AnalysisScreen extends ConsumerWidget {
  const AnalysisScreen({super.key, this.onNavSelected, this.onPlateRecap});

  final ValueChanged<AppTab>? onNavSelected;

  /// Opens this month's Plate Recap.
  final VoidCallback? onPlateRecap;

  /// Taller than the 926 artboard so the screen scrolls.
  ///
  /// The Macro Distribution card ends at y=863 and the floating tab bar covers
  /// 806-872, so on the artboard the percentages sit *behind* the bar. That is
  /// invisible in the design, where the card is a raster of mock numbers, and
  /// obvious the moment it holds figures someone needs to read. Giving the
  /// canvas room to scroll lets the card clear the bar, which is the same
  /// treatment Home already uses for its Diet Plan section.
  static const double _gap = 20;

  /// The two cards the artboard has no room for, below the ones it does.
  static const double _consistencyTop =
      _macroCardTop + MacroDistributionCard.height + _gap;
  static const double _habitsTop =
      _consistencyTop + ConsistencyCard.reserve + _gap;

  /// Below the habits card: the way into this month's Plate Recap.
  static const double _recapTop = _habitsTop + HabitsCard.reserve + _gap;

  static const double contentHeight =
      _recapTop + PlateRecapEntry.height + AppBottomNav.clearance;

  /// Where the left column of a spread ends: the trend card, plus the room
  /// the floating tab bar covers.
  static const double _leftEnd =
      368 + CalorieTrendsCard.height + AppBottomNav.clearance;

  /// Where the Macro Distribution card starts — the lowest thing on the screen.
  static const double _macroCardTop = 665;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(analysisPeriodProvider);
    final summary =
        ref.watch(analysisSummaryProvider).value ??
        AnalysisSummary.empty(period, ref.watch(targetsProvider));

    // See DesignSpread: the period, its hero and the trend on the left, the
    // breakdown cards beside them.
    final spread = DesignSpread.wanted(context);
    final glance = <Widget>[
      Positioned(
        left: 20,
        top: 71,
        width: 300,
        height: 36,
        child: Text(
          context.l10n.analysisTitle,
          style: AppTypography.topBarTitle(),
        ),
      ),
      Positioned(
        left: 20,
        top: 143,
        width: 388,
        height: 128,
        child: HeroCard(
          colour: AppColors.accentGreen,
          ink: AppColors.white,
          title: context.l10n.analysisHeroTitle,
          body: summary.isEmpty
              ? context.l10n.analysisHeroEmpty
              : context.l10n.analysisHeroBody(
                  summary.averageCalories.round(),
                  summary.loggedDays,
                ),
        ),
      ),
      Positioned(
        left: 20,
        top: 295,
        width: 388,
        height: SegmentedTabs.height,
        child: SegmentedTabs(
          labels: [
            for (final p in AnalysisPeriod.values) p.labelIn(context.l10n),
          ],
          selected: period.index,
          onChanged: (i) => ref
              .read(analysisPeriodProvider.notifier)
              .select(AnalysisPeriod.values[i]),
        ),
      ),
      Positioned(
        left: 20,
        top: 368,
        width: CalorieTrendsCard.width,
        height: CalorieTrendsCard.height,
        child: CalorieTrendsCard(summary: summary),
      ),
    ];
    final detail = <Widget>[
      Positioned(
        left: 20,
        top: _macroCardTop,
        width: MacroDistributionCard.width,
        height: MacroDistributionCard.height,
        child: MacroDistributionCard(summary: summary),
      ),

      // Not on the artboard. The design has three cards and no way
      // to answer "is any of this a full picture" or "where does my
      // day actually go" — both of which the diary already knew.
      Positioned(
        left: 20,
        top: _consistencyTop,
        width: ConsistencyCard.width,
        child: ConsistencyCard(summary: summary),
      ),
      Positioned(
        left: 20,
        top: _habitsTop,
        width: HabitsCard.width,
        child: HabitsCard(summary: summary),
      ),
      Positioned(
        left: 20,
        top: _recapTop,
        width: 388,
        child: PlateRecapEntry(onTap: onPlateRecap),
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
        body: Stack(
          children: [
            DesignCanvas(
              background: AppColors.background,
              width: spread ? DesignSpread.width : DesignCanvas.designWidth,
              height: spread
                  ? DesignSpread.heightFor(
                      leftEnd: _leftEnd,
                      rightFrom: _macroCardTop,
                      rightTo: 71,
                      height: contentHeight,
                    )
                  : contentHeight,
              children: spread
                  ? DesignSpread.children(
                      left: glance,
                      right: detail,
                      rightFrom: _macroCardTop,
                      rightTo: 71,
                      height: contentHeight,
                    )
                  : [...glance, ...detail],
            ),
            Positioned(
              // Centred on the canvas, not the window: see
              // DesignCanvas.sideInsets.
              left: DesignCanvas.sideInsets(context).left,
              right: DesignCanvas.sideInsets(context).right,
              bottom: 926 - AppBottomNav.top - AppBottomNav.height,
              child: Center(
                child: AppBottomNav(
                  current: AppTab.analysis,
                  onSelect: onNavSelected,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
