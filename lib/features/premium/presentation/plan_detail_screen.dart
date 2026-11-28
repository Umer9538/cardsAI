import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';
import 'widgets/premium_widgets.dart';

/// Plan details — Figma frames `18_Monthly Plan` (2002:1600) and
/// `19_Annual Plan` (2002:1505).
///
/// The two artboards are pixel-identical apart from the title, three of the
/// five feature lines, and the price in the CTA, so this is one screen driven
/// by a [SubscriptionPlan].
class PlanDetailScreen extends StatelessWidget {
  const PlanDetailScreen({
    super.key,
    required this.plan,
    this.onBack,
    this.onContinue,
    this.onRestore,
    this.onTerms,
    this.onPrivacy,
  });

  final SubscriptionPlan plan;
  final VoidCallback? onBack;
  final VoidCallback? onContinue;

  /// Restore is required by both stores on the screen that sells the
  /// subscription: someone who reinstalls, or switches device, has already
  /// paid and must be able to say so without paying again.
  final VoidCallback? onRestore;
  final VoidCallback? onTerms;
  final VoidCallback? onPrivacy;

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
        body: DesignCanvas(
          width: DesignSpread.pageWidth(context),
          background: AppColors.background,
          height: DesignSpread.wanted(context) ? 700 : DesignCanvas.designHeight,
          children: DesignSpread.page(
            context,
            splitAt: 382,
            [
            PremiumTopBar(title: plan.name, onBack: onBack),
            const DesignImage(
              asset: 'assets/images/premium/illus_upgrade.png',
              left: 67,
              top: 177,
              width: 295,
              height: 151,
            ),
            Positioned(
              left: 20,
              top: 382,
              width: 388,
              height: 42,
              child: Text(
                'Upgrade to Premium',
                style: AppTypography.authTitle(),
                textAlign: TextAlign.center,
              ),
            ),
            Positioned(
              left: 32,
              top: 456,
              width: 376,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, feature) in plan.features.indexed) ...[
                    if (i > 0) const SizedBox(height: 16),
                    FeatureRow(text: feature),
                  ],
                ],
              ),
            ),
            // Both stores require the billing period beside the price, an
            // auto-renew statement, and a way to reach the terms, on the
            // screen that takes the money. None of it was here.
            Positioned(
              left: 20,
              top: 762,
              width: 388,
              height: 40,
              child: Text(
                '${plan.priceLabel} ${plan.periodLabel}, renewing automatically '
                'until you cancel. Cancel any time in your store account.',
                style: AppTypography.meta(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ),
            Positioned(
              left: 20,
              top: 810,
              width: 388,
              height: 50,
              child: PrimaryButton(
                label: 'Subscribe · ${plan.priceLabel} ${plan.periodLabel}',
                onPressed: onContinue,
              ),
            ),
            Positioned(
              left: 20,
              top: 872,
              width: 388,
              height: 30,
              // Three required links on one line, so at a large text scale
              // they shrink rather than overflow — the same contained
              // compromise the review summary card makes. Wrapping instead
              // would take a second line the 30pt box does not have.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _FooterLink(label: 'Restore Purchases', onTap: onRestore),
                    const _FooterDot(),
                    _FooterLink(label: 'Terms', onTap: onTerms),
                    const _FooterDot(),
                    _FooterLink(label: 'Privacy', onTap: onPrivacy),
                  ],
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

/// A quiet underlined action in the paywall footer.
class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      // A nullable callback must not render as a live control. These are
      // always wired in the app, but a screen that forgot to pass one would
      // otherwise ship a button that looks and announces exactly like a
      // working one and does nothing — which is the failure
      // `no_dead_controls_test` exists to make impossible.
      enabled: onTap != null,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Text(
            label,
            style: AppTypography.meta(color: AppColors.placeholder),
          ),
        ),
      ),
    );
  }
}

class _FooterDot extends StatelessWidget {
  const _FooterDot();

  @override
  Widget build(BuildContext context) => Text(
        ' · ',
        style: AppTypography.meta(color: AppColors.controlMuted),
      );
}
