import 'package:flutter/material.dart';

import '../../../core/recap/plate_recap.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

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
    final month = PlateRecap.monthName(DateTime.now());
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: 'Plate Recap. Your $month, on a plate.',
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
                    Text('Plate Recap', style: AppTypography.cardHeading()),
                    const SizedBox(height: 4),
                    Text(
                      'Your $month, on a plate — one card to share.',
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
