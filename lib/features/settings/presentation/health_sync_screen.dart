import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_toast.dart';
import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/health/health_service.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';
import '../../premium/presentation/widgets/premium_widgets.dart';
import 'widgets/settings_widgets.dart';
import '../../../l10n/l10n.dart';

/// The platform's own name for its health store, which is the only name
/// anybody will recognise.
///
/// "Sync with your health app" means nothing; "Apple Health" is a thing people
/// have an icon for. Computed rather than branched at every use site so the
/// screen, the Settings row and the copy cannot disagree.
String get healthStoreName =>
    Platform.isIOS ? 'Apple Health' : 'Health Connect';

/// Apple Health / Health Connect — a screen the Figma file does not have.
///
/// Built from the same card, row and button components as the rest of
/// Settings, so it reads as part of the app rather than bolted on. It is a
/// screen and not a row on the Settings list because three things have to be
/// said and none of them fits beside a switch: what leaves the app, what
/// happens on a phone with no Health Connect installed, and what turning it
/// off does and does not undo.
class HealthSyncScreen extends ConsumerStatefulWidget {
  const HealthSyncScreen({super.key, this.onBack, this.preview});

  final VoidCallback? onBack;

  /// Pins the availability, so a render test can reach the states a device
  /// decides. Null means ask the platform — the convention every screen here
  /// follows for state a test cannot otherwise produce.
  final HealthAvailability? preview;

  @override
  ConsumerState<HealthSyncScreen> createState() => _HealthSyncScreenState();
}

class _HealthSyncScreenState extends ConsumerState<HealthSyncScreen> {
  HealthAvailability? _availability;
  late bool _on = ref.read(healthSyncProvider).isEnabled;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _availability = widget.preview;
    if (widget.preview == null) _load();
  }

  Future<void> _load() async {
    final availability = await ref.read(healthSyncProvider).availability();
    if (!mounted) return;
    setState(() {
      _availability = availability;
      _on = ref.read(healthSyncProvider).isEnabled;
    });
  }

  Future<void> _toggle(bool value) async {
    if (_busy) return;
    setState(() => _busy = true);
    // The backfill runs inside this call on the way on, so the switch stays
    // busy until there is actually something in the health app to look at.
    final settled = await ref
        .read(healthSyncProvider)
        .setEnabled(enabled: value);
    if (!mounted) return;
    setState(() {
      _on = settled;
      _busy = false;
    });

    if (value && !settled) {
      ScaffoldMessenger.of(context).showSnackBar(
        appToast(
          // Deliberately not "permission denied". On iOS the sheet cannot be
          // shown twice, so the only useful thing to say is where the switch
          // now lives.
          context.l10n.healthPermissionDenied(healthStoreName),
          tone: ToastTone.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final availability = _availability;
    final ready = availability == HealthAvailability.ready;

    final wide = DesignSpread.wanted(context);
    final l10n = context.l10n;
    Widget column(List<Widget> children) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
    final control = <Widget>[
      SettingsCard(
        gap: 16,
        children: [
          SettingsToggleRow(
            label: l10n.healthWriteTo(healthStoreName),
            value: _on,
            onChanged: ready && !_busy ? _toggle : null,
          ),
          _Body(_statusLine(availability, l10n)),
        ],
      ),
      const SizedBox(height: 20),

      // Only on an Android phone that has no Health Connect to write
      // to. Saying "not available" and stopping there is what makes
      // people think the app is broken on their phone.
      if (availability == HealthAvailability.notInstalled ||
          availability == HealthAvailability.needsUpdate) ...[
        SizedBox(
          height: 52,
          child: PrimaryButton(
            label: availability == HealthAvailability.needsUpdate
                ? l10n.healthUpdateConnect
                : l10n.healthGetConnect,
            onPressed: () => ref.read(healthServiceProvider).promptInstall(),
          ),
        ),
        const SizedBox(height: 20),
      ],

      _Heading(l10n.healthWhatHeading),
      _Body(l10n.healthWhatBody),
      const SizedBox(height: 16),
      _Body(l10n.healthCorrections(healthStoreName)),
      const SizedBox(height: 24),
    ];
    final about = <Widget>[
      // The one thing this app reads, behind its own switch and its own
      // permission sheet.
      if (ready) ...[const _GlucoseCard(), const SizedBox(height: 24)],
      _Heading(l10n.healthWatchHeading),
      _Body(
        l10n.healthWatchBody(
          healthStoreName,
          Platform.isIOS
              ? l10n.healthWatchAppsIos
              : l10n.healthWatchAppsAndroid,
        ),
      ),
      const SizedBox(height: 24),

      _Heading(l10n.healthOffHeading),
      _Body(l10n.healthOffBody(healthStoreName)),
      const SizedBox(height: 16),
      _Body(l10n.healthReadsNothing),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: DesignCanvas(
        background: AppColors.background,
        width: wide ? DesignSpread.width : DesignCanvas.designWidth,
        // Generous: the body copy is the point of this screen and a short
        // canvas clips the last paragraph, which is the one about what turning
        // it off does not undo. On a window wider than tall — the open iPhone
        // Duo — the switch and what it writes take the left column and the
        // watch and turning it off the right, so it is one screen, not a
        // scroll.
        height: wide ? 900 : 1440,
        children: [
          PremiumTopBar(title: healthStoreName, onBack: widget.onBack),
          if (wide) ...[
            Positioned(left: 20, top: 147, width: 388, child: column(control)),
            Positioned(
              left: DesignSpread.column + 20,
              top: 147,
              width: 388,
              child: column(about),
            ),
          ] else
            Positioned(
              left: 20,
              top: 147,
              width: 388,
              child: column([...control, ...about]),
            ),
        ],
      ),
    );
  }

  String _statusLine(HealthAvailability? availability, AppLocalizations l10n) =>
      switch (availability) {
        null => l10n.healthChecking,
        HealthAvailability.ready =>
          _on ? l10n.healthStatusOn(healthStoreName) : l10n.healthStatusOff,
        HealthAvailability.notInstalled => l10n.healthNotInstalled,
        HealthAvailability.needsUpdate => l10n.healthNeedsUpdate,
        HealthAvailability.unsupported => l10n.healthUnsupported,
      };
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: AppTypography.cardHeading()),
  );
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTypography.body(color: AppColors.placeholder));
}

/// "Glucose after meals": reads blood glucose from the health store, so a
/// meal's sheet can show the readings before it and at their highest after.
///
/// For people with a CGM or a meter that writes to Health. Numbers only —
/// the app does not judge them, set ranges, or mention insulin — and they
/// are read when a meal is opened, never uploaded or stored.
class _GlucoseCard extends ConsumerStatefulWidget {
  const _GlucoseCard();

  @override
  ConsumerState<_GlucoseCard> createState() => _GlucoseCardState();
}

class _GlucoseCardState extends ConsumerState<_GlucoseCard> {
  bool _busy = false;

  Future<void> _toggle(bool value) async {
    setState(() => _busy = true);
    final settled = await ref
        .read(glucoseReadingProvider.notifier)
        .set(enabled: value);
    if (!mounted) return;
    setState(() => _busy = false);
    if (value && !settled) {
      ScaffoldMessenger.of(context).showSnackBar(
        appToast(
          context.l10n.healthGlucoseDenied(healthStoreName),
          tone: ToastTone.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      gap: 16,
      children: [
        SettingsToggleRow(
          label: context.l10n.healthGlucoseToggle,
          value: ref.watch(glucoseReadingProvider),
          onChanged: _busy ? null : _toggle,
        ),
        _Body(context.l10n.healthGlucoseBody(healthStoreName)),
      ],
    );
  }
}
