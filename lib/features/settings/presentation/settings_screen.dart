import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../app/presentation/widgets/bottom_nav.dart';
import 'health_sync_screen.dart' show healthStoreName;
import '../../../l10n/l10n.dart';
import 'widgets/language_sheet.dart';
import 'widgets/settings_widgets.dart';

/// Settings — Figma frames `33_Settings` (2002:981) and `47_Log out`
/// (2002:692).
///
/// Frame 47 is this screen with the log-out confirmation over it. Its
/// underlying list is laid out slightly differently in the file — 43pt row
/// spacing against 33's 55pt, and Legal folded into the same card — which
/// reads as drift between two copies of the same screen rather than intent.
/// This builds frame 33's version and puts the dialog on top; behind a 50%
/// scrim and a 6pt blur the difference is not visible.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({
    super.key,
    this.showLogOutConfirm = false,
    this.onNavSelected,
    this.onOpen,
    this.onLogOut,
  });

  /// Renders the frame-47 state.
  final bool showLogOutConfirm;

  final ValueChanged<AppTab>? onNavSelected;
  final ValueChanged<String>? onOpen;

  /// Called once the user confirms in the dialog.
  final VoidCallback? onLogOut;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// Where the left column of a spread ends: the bottom of the settings card
  /// (seven rows from 261), plus the room the floating tab bar covers.
  static const double _leftEnd = 600 + AppBottomNav.clearance;

  late bool _confirming = widget.showLogOutConfirm;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final l10n = context.l10n;

    // See DesignSpread: the account and its settings on the left, More and
    // Log Out beside them, level with the account card.
    final spread = DesignSpread.wanted(context);
    final glance = <Widget>[
      Positioned(
        left: 20,
        top: 71,
        width: 300,
        height: 36,
        child: Text(
          l10n.settingsTitle,
          style: AppTypography.topBarTitle(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),

      // Account card.
      //
      // A **minimum** height, not the artboard's 94, and that is the
      // fix for a 7px overflow this card has always had. 94 leaves
      // 54pt inside the padding, which is exactly the avatar and
      // almost exactly the two lines of text beside it — 27 + 4 + 22
      // is 53. At the 1.15x text ceiling those lines want 60 and the
      // Row overflowed, silently, on every phone with larger type.
      //
      // Nothing below moves: at 1.0x the avatar is still the tallest
      // child so the card renders at exactly 94, and at 1.15x it
      // grows to about 100 against the 118 the next card leaves.
      // Same remedy as `ReminderTimesCard`'s rows, which carry a
      // minHeight for the same reason.
      Positioned(
        left: 20,
        top: 143,
        width: 388,
        child: Container(
          constraints: const BoxConstraints(minHeight: 94),
          decoration: BoxDecoration(
            color: AppColors.inkMuted,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outline),
          ),
          padding: const EdgeInsets.all(19),
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  profile?.avatar ?? 'assets/images/app/avatar.png',
                  width: 54,
                  height: 54,
                  filterQuality: FilterQuality.high,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      profile?.name ?? '',
                      style: AppTypography.cardHeading(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // One line each. The card is a fixed artboard
                    // height, and a long address wrapped to a
                    // second line and overflowed it by 21px.
                    Text(
                      profile?.email ?? '',
                      style: AppTypography.label(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      Positioned(
        left: 20,
        top: 261,
        width: 388,
        child: SettingsCard(
          children: [
            SettingsRow(
              label: l10n.settingsProfile,
              onTap: () => widget.onOpen?.call('profile'),
            ),
            SettingsRow(
              label: l10n.settingsChangePassword,
              onTap: () => widget.onOpen?.call('password'),
            ),
            SettingsRow(
              label: l10n.settingsNotification,
              onTap: () => widget.onOpen?.call('notifications'),
            ),
            // Named for the platform's own store, because "Health
            // sync" is not a thing anyone is looking for and
            // "Apple Health" is a thing they have an icon for.
            SettingsRow(
              label: healthStoreName,
              onTap: () => widget.onOpen?.call('health'),
            ),
            SettingsRow(
              // The artboard says "Payment Method"; the screen it
              // opens is about the subscription, because the stores
              // own the payment method and the app cannot show it.
              label: l10n.settingsSubscription,
              onTap: () => widget.onOpen?.call('payment'),
            ),
            SettingsRow(
              label: l10n.settingsFavorite,
              onTap: () => widget.onOpen?.call('favorites'),
            ),
          ],
        ),
      ),
    ];
    final rest = <Widget>[
      // 566 and 651 on the artboard, both +55 — one 25pt row plus
      // the card's own 30pt gap — because the card above gained a
      // row the design does not have. The gaps between the three
      // cards (22pt) and the clearance under the last one are
      // unchanged; `responsive_overflow_test` is what proves the
      // bottom card still clears the floating tab bar.
      Positioned(
        left: 20,
        top: 621,
        width: 388,
        child: SettingsCard(
          children: [
            // Not on the artboard. Beside More because it is a preference
            // about the app, and it is named in the current language with
            // each option in its own — see showLanguageSheet.
            SettingsRow(
              label: context.l10n.languageSetting,
              onTap: () => showLanguageSheet(context),
            ),
            SettingsRow(
              label: l10n.settingsMore,
              onTap: () => widget.onOpen?.call('more'),
            ),
          ],
        ),
      ),
      Positioned(
        left: 20,
        // 706 on the artboard, +55 for the Language row above.
        top: 761,
        width: 388,
        child: SettingsCard(
          children: [
            SettingsRow(
              label: l10n.settingsLogOut,
              onTap: () => setState(() => _confirming = true),
            ),
          ],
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
        body: Stack(
          children: [
            DesignCanvas(
              background: AppColors.background,
              width: spread ? DesignSpread.width : DesignCanvas.designWidth,
              height: spread
                  ? DesignSpread.heightFor(
                      leftEnd: _leftEnd,
                      rightFrom: 621,
                      rightTo: 143,
                      height: DesignCanvas.designHeight,
                    )
                  // Log Out now ends at 824, under the tab bar's 806: the
                  // canvas scrolls by the clearance every tab screen owes.
                  : 761 + 63 + AppBottomNav.clearance,
              children: [
                if (spread)
                  ...DesignSpread.children(
                    left: glance,
                    right: rest,
                    rightFrom: 621,
                    rightTo: 143,
                    height: DesignCanvas.designHeight,
                  )
                else ...[
                  ...glance,
                  ...rest,
                ],
                // Over the whole canvas, so its scrim covers both columns.
                if (_confirming)
                  ConfirmDialog(
                    title: l10n.settingsLogOutTitle,
                    body: l10n.settingsLogOutBody,
                    secondaryLabel: l10n.cancel,
                    primaryLabel: l10n.settingsLogOut,
                    onSecondary: () => setState(() => _confirming = false),
                    onPrimary: widget.onLogOut,
                  ),
              ],
            ),
            // Not while the log-out confirmation is up: the bar is drawn over
            // the canvas, so it stayed bright and tappable on top of the
            // dialog's dimmed ground — a way to leave the screen with the
            // question still unanswered.
            if (!_confirming)
              Positioned(
                // Centred on the canvas, not the window: see
                // DesignCanvas.sideInsets.
                left: DesignCanvas.sideInsets(context).left,
                right: DesignCanvas.sideInsets(context).right,
                bottom: 926 - AppBottomNav.top - AppBottomNav.height,
                child: Center(
                  child: AppBottomNav(
                    current: AppTab.settings,
                    onSelect: widget.onNavSelected,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
