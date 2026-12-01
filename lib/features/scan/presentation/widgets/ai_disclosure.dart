import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../data/local/json_store.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/widgets/auth_widgets.dart';

/// Told once, before the first thing that sends food data off the device.
///
/// Google Play's User Data policy requires prominent, in-app disclosure of a
/// sensitive transfer *before* it happens — a privacy policy two menus deep
/// does not satisfy it, and this app's most significant data flow is a
/// photograph of someone's meal going to a third party. Apple asks the same
/// question in review.
///
/// Returns true when the person agreed. Shown once per device; a refusal is
/// not recorded, so the next attempt asks again rather than silently blocking
/// the feature.
Future<bool> confirmAiDisclosure(BuildContext context, WidgetRef ref) async {
  final store = ref.read(jsonStoreProvider);
  if (store.flag(StoreKeys.aiDisclosureSeen)) return true;

  final agreed = await showModalBottomSheet<bool>(
    context: context,
    // Placed inside the safe area, so on the iPhone Duo the sheet keeps
    // clear of the status column itself and its own SafeArea adds no dead
    // 84pt strip down the right of a sheet nowhere near it.
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _Sheet(),
  );

  if (agreed != true) return false;
  await store.setFlag(StoreKeys.aiDisclosureSeen, value: true);
  return true;
}

class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        decoration: BoxDecoration(
          color: AppColors.inkMuted,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.scanDisclosureTitle,
              style: AppTypography.sectionTitle(),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.scanDisclosureBody,
              style: AppTypography.body(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.scanDisclosurePrivacy,
              style: AppTypography.body(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: PrimaryButton(
                label: context.l10n.scanDisclosureAgree,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Semantics(
                button: true,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(false),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      context.l10n.scanDisclosureNotNow,
                      style: AppTypography.socialLabel(
                        color: AppColors.placeholder,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
