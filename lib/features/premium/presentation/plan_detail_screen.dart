import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/models/models.dart';
import '../../../core/repositories/repositories.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';
import 'subscription_controller.dart';
import 'widgets/premium_widgets.dart';
import '../../../l10n/l10n.dart';

/// Plan details — Figma frames `18_Monthly Plan` (2002:1600) and
/// `19_Annual Plan` (2002:1505).
///
/// The two artboards are pixel-identical apart from the title, three of the
/// five feature lines, and the price in the CTA, so this is one screen driven
/// by a [SubscriptionPlan].
class PlanDetailScreen extends ConsumerStatefulWidget {
  const PlanDetailScreen({
    super.key,
    required this.plan,
    this.onBack,
    this.onExplore,
    this.onRestore,
    this.onTerms,
    this.onPrivacy,
    this.showSuccessInitially = false,
  });

  final SubscriptionPlan plan;
  final VoidCallback? onBack;

  /// After a purchase, from the confirmation's button: back into the app.
  final VoidCallback? onExplore;

  /// For previews and tests: open with the purchase confirmation showing.
  final bool showSuccessInitially;

  /// Restore is required by both stores on the screen that sells the
  /// subscription: someone who reinstalls, or switches device, has already
  /// paid and must be able to say so without paying again.
  final VoidCallback? onRestore;
  final VoidCallback? onTerms;
  final VoidCallback? onPrivacy;

  @override
  ConsumerState<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends ConsumerState<PlanDetailScreen> {
  late bool _showSuccess = widget.showSuccessInitially;
  String? _error;

  SubscriptionPlan get plan => widget.plan;

  /// Subscribe opens the store's own purchase sheet — the App Store's or
  /// Google Play's — and nothing of ours sits in between.
  ///
  /// There used to be a "Review Summary" step here, carrying the artboard's
  /// "Payment Method: Google Pay" row. It chose nothing — the store's sheet
  /// is where the payment method is, and it shows the person's own — and on
  /// iOS a subscription screen naming another way to pay is what Guideline
  /// 3.1.1 rejects. The entitlement is still granted by the server from the
  /// store's receipt, never by this screen.
  Future<void> _subscribe() async {
    final controller = ref.read(subscriptionControllerProvider.notifier);
    setState(() => _error = null);
    final ok = await controller.purchase(plan.id);
    if (!mounted) return;
    // Closing the store's sheet is a choice, not a failure — the same as
    // closing Google's or Apple's sign-in sheet — so it shows nothing.
    final failure = ref.read(subscriptionControllerProvider).error;
    final cancelled =
        failure is RepositoryException && failure.code == 'purchase-cancelled';
    setState(() {
      _showSuccess = ok;
      _error = ok || cancelled
          ? null
          : switch (controller.errorMessage) {
              final m? => context.content(m),
              null => null,
            };
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(subscriptionControllerProvider).isLoading;
    final l10n = context.l10n;
    final period = planPeriodOf(plan, l10n);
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
              ? 700
              : DesignCanvas.designHeight,
          children: DesignSpread.page(context, splitAt: 382, [
            PremiumTopBar(title: planNameOf(plan, l10n), onBack: widget.onBack),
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
                l10n.premiumUpgrade,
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
                  for (final (i, feature) in planFeaturesOf(
                    plan,
                    l10n,
                  ).indexed) ...[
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
                l10n.premiumRenewal(plan.priceLabel, period),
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
                label: l10n.premiumSubscribe(plan.priceLabel, period),
                onPressed: _subscribe,
                busy: busy,
              ),
            ),
            Positioned(
              left: 20,
              top: 872,
              width: 388,
              height: 30,
              // Three required links on one line, so at a large text scale
              // they shrink rather than overflow — the same contained
              // compromise the plan cards make. Wrapping instead
              // would take a second line the 30pt box does not have.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _FooterLink(
                      label: l10n.premiumRestore,
                      onTap: widget.onRestore,
                    ),
                    const _FooterDot(),
                    _FooterLink(
                      label: l10n.premiumTerms,
                      onTap: widget.onTerms,
                    ),
                    const _FooterDot(),
                    _FooterLink(
                      label: l10n.premiumPrivacy,
                      onTap: widget.onPrivacy,
                    ),
                  ],
                ),
              ),
            ),
            // What went wrong with a purchase, above the price line. Store
            // cancellations say nothing: closing the sheet is a choice.
            if (_error != null)
              Positioned(
                left: 20,
                top: 716,
                width: 388,
                height: 40,
                child: Text(
                  _error!,
                  style: AppTypography.errorMessage(),
                  textAlign: TextAlign.center,
                ),
              ),
            if (_showSuccess)
              _CongratulationDialog(
                planName: planShortNameOf(plan, l10n),
                onExplore: widget.onExplore,
              ),
          ]),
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
  Widget build(BuildContext context) =>
      Text(' · ', style: AppTypography.meta(color: AppColors.controlMuted));
}

/// Confirmation overlay — frame 22's scrim and `Message` card.
///
/// Lives inside the screen's own [DesignCanvas] so it shares one transform;
/// a separately-positioned overlay drifts out of register once the canvas is
/// scaled or scrolled on a non-artboard size.
class _CongratulationDialog extends StatelessWidget {
  const _CongratulationDialog({required this.planName, this.onExplore});

  final String planName;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            // Black at 50% fill opacity over a 6pt backdrop blur. The node's
            // colour alpha is 1 — the transparency is on the fill.
            Positioned.fill(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: const ColoredBox(
                  color: Color(0x80000000),
                  // The same dimming over the Duo's status column; see
                  // SideInsetScrim.
                  child: SideInsetScrim(),
                ),
              ),
            ),
            // Centred on a canvas wider than the phone's — a two-column
            // screen on the open iPhone Duo — rather than left in its left
            // column; at the design's (20, 332) on a phone.
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, box) {
                  final wide = box.maxWidth > DesignCanvas.designWidth + 1;
                  return Stack(
                    children: [
                      Positioned(
                        left: wide ? (box.maxWidth - 388) / 2 : 20,
                        top: wide
                            ? math.min(332.0, (box.maxHeight - 262) / 2)
                            : 332,
                        width: 388,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 262),
                          decoration: BoxDecoration(
                            color: AppColors.inkMuted,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.outline),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 40,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                context.l10n.premiumCongrats,
                                style: AppTypography.cardTitle(),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                context.l10n.premiumCongratsBody(planName),
                                style: AppTypography.socialLabel(),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 32),
                              SizedBox(
                                width: 226,
                                child: PrimaryButton(
                                  label: context.l10n.premiumExplore,
                                  onPressed: onExplore,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
