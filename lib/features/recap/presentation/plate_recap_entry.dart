import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/recap/plate_recap.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/l10n.dart';

/// The month's name in the reader's language. English keeps
/// [PlateRecap.monthName] exactly; Urdu and Arabic take intl's own names, and
/// fall back to English if the locale's date symbols are not loaded.
String recapMonthName(BuildContext context, DateTime month) {
  final locale = Localizations.maybeLocaleOf(context);
  if (locale == null || locale.languageCode == 'en') {
    return PlateRecap.monthName(month);
  }
  try {
    return DateFormat.MMMM(locale.languageCode).format(month);
  } catch (_) {
    return PlateRecap.monthName(month);
  }
}

/// The way into Plate Recap from Analysis: a card in the screen's own style,
/// the last thing under the month's figures.
class PlateRecapEntry extends StatelessWidget {
  const PlateRecapEntry({super.key, this.onTap});

  final VoidCallback? onTap;

  /// Booked room in the Analysis scroll. The card sizes to its text; this
  /// only reserves space, with slack for the 1.15x text ceiling.
  static const double height = 104;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final month = recapMonthName(context, DateTime.now());
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: l10n.recapEntrySemantics(month),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.inkMuted,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outline),
          ),
          padding: const EdgeInsets.fromLTRB(19, 16, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.recapTitle, style: AppTypography.cardHeading()),
                    const SizedBox(height: 4),
                    Text(
                      l10n.recapEntryBody(month),
                      style: AppTypography.meta(color: AppColors.placeholder),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.placeholder),
            ],
          ),
        ),
      ),
    );
  }
}
