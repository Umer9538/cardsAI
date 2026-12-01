import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/app_toast.dart';
import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/links/store_links.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';
import '../../premium/presentation/subscription_controller.dart';
import '../../premium/presentation/widgets/premium_widgets.dart';
import 'legal_content.dart';
import 'widgets/settings_widgets.dart';
import '../../../l10n/l10n.dart';

/// Subscription — Figma frame `38_Payment Method` (2002:924).
///
/// The artboard lists saved cards and offers "Add New Card". Neither can exist
/// in an app that sells subscriptions through the App Store or Play Store: the
/// stores own the payment method, forbid collecting card details in-app for
/// digital goods, and would reject frame 39 outright. So the frame's own
/// payment rows stay as the artwork they are — they are what a card list looks
/// like — and the live part of the screen is what the account is actually
/// subscribed to, which is the thing a person opens this screen to find out.
class PaymentMethodScreen extends ConsumerWidget {
  const PaymentMethodScreen({super.key, this.onBack, this.onUpgrade});

  final VoidCallback? onBack;
  final VoidCallback? onUpgrade;

  static final DateFormat _date = DateFormat('d MMMM yyyy');

  static String _store(AppLocalizations l10n) =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? l10n.settingsStoreApple
      : l10n.settingsStoreGoogle;

  static Future<void> _manage(BuildContext context) async {
    final opened = await StoreLinks.open(
      StoreLinks.manageSubscriptions(defaultTargetPlatform),
    );
    if (!opened && context.mounted) {
      showToast(
        context,
        context.l10n.settingsManageToast(_store(context.l10n)),
        tone: ToastTone.error,
      );
    }
  }

  static Future<void> _emailSupport(BuildContext context) async {
    final opened = await StoreLinks.open(
      StoreLinks.supportEmail(subject: 'Carbs AI billing'),
    );
    if (!opened && context.mounted) {
      showToast(context, context.l10n.moreWriteTo(LegalOperator.email));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription =
        ref.watch(subscriptionProvider).value ?? Subscription.free;
    final busy = ref.watch(subscriptionControllerProvider).isLoading;
    final plan = subscription.plan;
    // Cancelling is not something an app is allowed to do — the store owns it.
    // The repository says so by failing, and that message is the instruction.
    final notice = switch (ref
        .read(subscriptionControllerProvider.notifier)
        .errorMessage) {
      final m? => context.content(m),
      null => null,
    };
    final l10n = context.l10n;
    final store = _store(l10n);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: DesignCanvas(
        width: DesignSpread.pageWidth(context),
        background: AppColors.background,
        height: DesignSpread.pageHeight(context),
        children: DesignSpread.page(context, splitAt: 760, [
          PremiumTopBar(title: l10n.settingsSubscription, onBack: onBack),

          Positioned(
            left: 20,
            top: 147,
            width: 388,
            child: SettingsCard(
              children: [
                _Row(
                  label: l10n.settingsPlan,
                  value: plan == null
                      ? l10n.settingsFree
                      : planNameOf(plan, l10n),
                ),
                _Row(
                  label: l10n.settingsStatus,
                  value: switch (subscription.status) {
                    SubscriptionStatus.active => l10n.settingsStatusActive,
                    SubscriptionStatus.cancelled =>
                      subscription.isActive
                          ? l10n.settingsStatusEndsSoon
                          : l10n.settingsStatusCancelled,
                    SubscriptionStatus.expired => l10n.settingsStatusExpired,
                    SubscriptionStatus.none => l10n.settingsStatusNone,
                  },
                ),
                if (subscription.renewsAt != null)
                  _Row(
                    // A cancelled plan is not renewing; it is running out.
                    label: subscription.status == SubscriptionStatus.cancelled
                        ? l10n.settingsAccessUntil
                        : l10n.settingsRenews,
                    value: _date.format(subscription.renewsAt!),
                  ),
                if (plan != null)
                  _Row(
                    label: l10n.settingsPrice,
                    value: '${plan.priceLabel}${planPeriodOf(plan, l10n)}',
                  ),
              ],
            ),
          ),

          Positioned(
            left: 20,
            top: subscription.renewsAt == null ? 300 : 360,
            width: 388,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  subscription.isActive
                      ? l10n.settingsBillingActive(store)
                      : l10n.settingsBillingFree,
                  style: AppTypography.socialLabel(
                    color: AppColors.placeholder,
                  ),
                ),
                const SizedBox(height: 16),
                // A person, not a bot. Billing is where this category's
                // one-star reviews cluster, and "support never replied" is
                // half of them.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _emailSupport(context),
                  child: Text.rich(
                    TextSpan(
                      text: l10n.settingsBillingQuestion,
                      style: AppTypography.socialLabel(
                        color: AppColors.placeholder,
                      ),
                      children: [
                        TextSpan(
                          text: l10n.settingsEmailUs,
                          style: AppTypography.socialLabel(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (notice != null)
            Positioned(
              left: 20,
              top: 760,
              width: 388,
              height: 60,
              child: Text(
                notice,
                style: AppTypography.socialLabel(color: AppColors.placeholder),
                textAlign: TextAlign.center,
              ),
            ),

          Positioned(
            left: 20,
            top: 832,
            width: 388,
            height: 50,
            // The store's own page, because only the store can cancel. This
            // used to be a Cancel button that confirmed, called the
            // repository, and then said the store owns cancelling — a dead
            // end at exactly the moment someone wants out.
            child: subscription.isActive
                ? PrimaryButton(
                    label: subscription.status == SubscriptionStatus.cancelled
                        ? l10n.settingsManageIn(store)
                        : l10n.settingsManageOrCancel,
                    onPressed: () => _manage(context),
                  )
                : PrimaryButton(
                    label: l10n.premiumUpgrade,
                    onPressed: onUpgrade,
                    busy: busy,
                  ),
          ),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 25,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.body()),
          Text(value, style: AppTypography.body(color: AppColors.placeholder)),
        ],
      ),
    );
  }
}
