import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/l10n.dart';

/// Picks the app's language: the phone's, English, اردو or العربية.
///
/// Each language is named in itself, so someone who cannot read the current
/// one can still find their own.
Future<void> showLanguageSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (_) => const _LanguageSheet(),
);

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final chosen = ref.watch(appLanguageProvider);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.inkMuted,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      padding: const EdgeInsets.fromLTRB(19, 18, 19, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.languageSetting, style: AppTypography.cardHeading()),
          const SizedBox(height: 12),
          for (final language in AppLanguage.values)
            Semantics(
              button: true,
              selected: language == chosen,
              child: InkWell(
                onTap: () {
                  ref.read(appLanguageProvider.notifier).set(language);
                  Navigator.of(context).pop();
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          language.label(l10n),
                          style: AppTypography.body(),
                        ),
                      ),
                      if (language == chosen)
                        const Icon(Icons.check, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            l10n.languageNote,
            style: AppTypography.meta(color: AppColors.placeholder),
          ),
        ],
      ),
    );
  }
}
