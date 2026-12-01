import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/notifications/device_time_zone.dart';
import '../../../../core/notifications/ramadan.dart';
import '../../../../core/providers/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'settings_widgets.dart';
import '../../../../l10n/l10n.dart';

/// The Ramadan switch, under the meal reminder times — see [RamadanPlace].
///
/// It says which city its times are for, because they come from the phone's
/// time zone and not its location: someone in Lahore on Karachi's clock is a
/// few minutes out, and should be able to see why. Where the zone is not one
/// the table knows, the switch is disabled and says so, rather than timing
/// suhoor for the wrong hemisphere.
class RamadanCard extends ConsumerWidget {
  const RamadanCard({super.key, this.preview, this.zone});

  /// For tests and previews: whether the switch shows as on.
  final bool? preview;

  /// For tests: the time zone to describe, instead of the device's.
  final String? zone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool on = preview ?? ref.watch(ramadanModeProvider);
    final place = RamadanPlace.forZone(zone ?? DeviceTimeZone.name);
    final l10n = context.l10n;

    return SettingsCard(
      gap: 10,
      children: [
        SettingsToggleRow(
          label: l10n.notifRamadan,
          value: on && place != null,
          onChanged: place == null
              ? null
              : (v) => ref.read(ramadanModeProvider.notifier).set(enabled: v),
        ),
        SizedBox(
          width: double.infinity,
          child: Text(
            place == null
                ? l10n.notifRamadanUnavailable
                : on
                ? l10n.notifRamadanOn(place.city)
                : l10n.notifRamadanOff(place.city),
            style: AppTypography.meta(color: AppColors.placeholder),
          ),
        ),
      ],
    );
  }
}
