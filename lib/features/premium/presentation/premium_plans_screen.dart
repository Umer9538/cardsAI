import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/hero_card.dart';
import 'widgets/premium_widgets.dart';
import '../../../l10n/l10n.dart';

/// Plan chooser — Figma frame `17_Premium` (2002:1695).
class PremiumPlansScreen extends ConsumerWidget {
  const PremiumPlansScreen({super.key, this.onBack, this.onSelect});

  final VoidCallback? onBack;
  final ValueChanged<SubscriptionPlan>? onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(subscriptionRepositoryProvider).plans;
    final l10n = context.l10n;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: DesignCanvas(
          width: DesignSpread.pageWidth(context),
          background: AppColors.background,
          height: DesignSpread.wanted(context)
              ? 660
              : DesignCanvas.designHeight,
          children: DesignSpread.page(context, splitAt: 295, [
            PremiumTopBar(title: l10n.premiumTitle, onBack: onBack),

            // Lilac header card.
            Positioned(
              left: 20,
              top: 147,
              width: 388,
              height: 128,
              child: HeroCard(
                colour: AppColors.lilac,
                ink: AppColors.ink,
                title: l10n.premiumHeroTitle,
                body: l10n.premiumHeroBody,
              ),
            ),

            // Yellow plan card holding both rows and their divider.
            Positioned(
              left: 20,
              top: 295,
              width: 388,
              child: Container(
                constraints: const BoxConstraints(minHeight: 251),
                decoration: BoxDecoration(
                  color: AppColors.planYellow,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.outline),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, plan) in plans.indexed) ...[
                      if (i > 0) ...[
                        const SizedBox(height: 16),
                        // #121212 at 10% — the file's hairline between plans.
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0x1A121212),
                        ),
                        const SizedBox(height: 16),
                      ],
                      PlanRow(
                        title: planNameOf(plan, l10n),
                        amount: plan.priceLabel,
                        period: planPeriodOf(plan, l10n),
                        onTap: onSelect == null ? null : () => onSelect!(plan),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
