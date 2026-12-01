import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/notifications/notification_voice.dart';
import '../../../../core/notifications/notification_language.dart';
import '../../../../core/models/models.dart';
import '../../../../core/providers/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'settings_widgets.dart';
import '../../../../l10n/l10n.dart';

/// Which voice the notifications speak in — Gentle, Deadpan or Minimal.
///
/// The chosen one shows a sample line underneath, because a voice is a thing
/// you hear before you live with it, and a label alone does not say whether
/// "Deadpan" is funny or rude. Changing it rewrites every planned reminder;
/// see [NotificationVoiceController].
class VoiceCard extends ConsumerWidget {
  const VoiceCard({super.key, this.preview});

  /// For tests and previews: the voice to show as chosen.
  final NotificationVoice? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final NotificationVoice chosen =
        preview ?? ref.watch(notificationVoiceProvider);

    return SettingsCard(
      gap: 14,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            context.l10n.notifVoiceTitle,
            style: AppTypography.body(),
          ),
        ),
        for (final voice in NotificationVoice.values)
          _VoiceRow(
            voice: voice,
            selected: voice == chosen,
            onTap: () =>
                ref.read(notificationVoiceProvider.notifier).set(voice),
          ),
        SizedBox(
          width: double.infinity,
          child: Text(
            '“${NotificationText.meal(MealSlot.lunch, chosen, DateTime(2026), NotificationLanguage.parse(context.languageCode))}”',
            style: AppTypography.meta(color: AppColors.placeholder),
          ),
        ),
      ],
    );
  }
}

class _VoiceRow extends StatelessWidget {
  const _VoiceRow({
    required this.voice,
    required this.selected,
    required this.onTap,
  });

  final NotificationVoice voice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // [NotificationVoice] carries its English label in core; translated here.
    final (label, description) = switch (voice) {
      NotificationVoice.gentle => (
        l10n.notifVoiceGentle,
        l10n.notifVoiceGentleBody,
      ),
      NotificationVoice.deadpan => (
        l10n.notifVoiceDeadpan,
        l10n.notifVoiceDeadpanBody,
      ),
      NotificationVoice.minimal => (
        l10n.notifVoiceMinimal,
        l10n.notifVoiceMinimalBody,
      ),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: '$label. $description',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          // A comfortable tap target, and room for both lines at the 1.15x
          // text ceiling.
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: AppTypography.body()),
                    Text(
                      description,
                      style: AppTypography.meta(color: AppColors.placeholder),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.outline,
                    width: 2,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
