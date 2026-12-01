import 'package:flutter/material.dart';

import '../../../core/design/app_toast.dart';
import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/links/store_links.dart';
import '../../../core/theme/app_colors.dart';
import '../../premium/presentation/widgets/premium_widgets.dart';
import 'legal_content.dart';
import 'widgets/settings_widgets.dart';
import '../../../l10n/l10n.dart';

/// More — Figma frames `42_More` (2002:827) and `46_Delete Account`
/// (2002:738). Frame 46 is this screen with the delete confirmation over it.
class MoreScreen extends StatefulWidget {
  const MoreScreen({
    super.key,
    this.showDeleteConfirm = false,
    this.onBack,
    this.onOpen,
    this.onDelete,
  });

  final bool showDeleteConfirm;
  final VoidCallback? onBack;
  final ValueChanged<String>? onOpen;
  final VoidCallback? onDelete;

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  late bool _confirming = widget.showDeleteConfirm;

  Future<void> _emailSupport() async {
    final opened = await StoreLinks.open(StoreLinks.supportEmail());
    if (!opened && mounted) {
      showToast(context, context.l10n.moreWriteTo(LegalOperator.email));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DesignCanvas(
        width: DesignSpread.pageWidth(context),
        background: AppColors.background,
        height: DesignSpread.pageHeight(context),
        children: DesignSpread.page(context, splitAt: 397, [
          PremiumTopBar(title: l10n.settingsMore, onBack: widget.onBack),
          Positioned(
            left: 20,
            top: 147,
            width: 388,
            child: SettingsCard(
              children: [
                SettingsRow(
                  label: l10n.moreTerms,
                  onTap: () => widget.onOpen?.call('terms'),
                ),
                SettingsRow(
                  label: l10n.morePrivacy,
                  onTap: () => widget.onOpen?.call('privacy'),
                ),
                SettingsRow(
                  label: l10n.moreHelp,
                  onTap: () => widget.onOpen?.call('help'),
                ),
                // A person to write to, one tap from anywhere in Settings.
                // "Support never replied" and "only an AI bot" are a steady
                // share of this category's one-star reviews.
                SettingsRow(label: l10n.moreEmailSupport, onTap: _emailSupport),
              ],
            ),
          ),
          Positioned(
            left: 20,
            // 342 on the artboard; one more row above it (25 + a 30 gap).
            top: 397,
            width: 388,
            child: SettingsCard(
              children: [
                SettingsRow(
                  label: l10n.moreDeleteAccount,
                  onTap: () => setState(() => _confirming = true),
                ),
              ],
            ),
          ),
          if (_confirming)
            ConfirmDialog(
              title: l10n.moreDeleteTitle,
              body: l10n.moreDeleteBody,
              secondaryLabel: l10n.cancel,
              primaryLabel: l10n.moreDelete,
              onSecondary: () => setState(() => _confirming = false),
              onPrimary: widget.onDelete,
            ),
        ]),
      ),
    );
  }
}
