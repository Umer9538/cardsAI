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

/// The platform's own name for its health store, which is the only name
/// anybody will recognise.
///
/// "Sync with your health app" means nothing; "Apple Health" is a thing people
/// have an icon for. Computed rather than branched at every use site so the
/// screen, the Settings row and the copy cannot disagree.
String get healthStoreName => Platform.isIOS ? 'Apple Health' : 'Health Connect';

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
    final settled =
        await ref.read(healthSyncProvider).setEnabled(enabled: value);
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
          'Carbsai was not given permission to write to $healthStoreName. '
          'You can change that in the $healthStoreName app.',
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
            label: 'Write to $healthStoreName',
            value: _on,
            onChanged: ready && !_busy ? _toggle : null,
          ),
          _Body(_statusLine(availability)),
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
                ? 'Update Health Connect'
                : 'Get Health Connect',
            onPressed: () =>
                ref.read(healthServiceProvider).promptInstall(),
          ),
        ),
        const SizedBox(height: 20),
      ],

      const _Heading('What gets written'),
      const _Body(
        'Every meal you log, with its calories, carbohydrates, '
        'protein, fat, fibre and sugar. Water, your weight, and any '
        'exercise you log by hand. Nothing else — not your photos, '
        'not your plans, not what you typed into the quiz.',
      ),
      const SizedBox(height: 16),
      _Body(
        'Corrections follow. Fix a portion here and the figure in '
        '$healthStoreName is replaced, not added to. Remove a meal '
        'here and it comes out of $healthStoreName too.',
      ),
      const SizedBox(height: 24),
    ];
    final about = <Widget>[
      _Heading('Seeing it on a watch'),
      _Body(
        'Watches read $healthStoreName rather than Carbsai, so '
        'whatever you wear picks the data up from there: '
        '${Platform.isIOS ? "Apple Watch apps and complications that "
            "read Health" : "Samsung Health, Fitbit, Zepp and the "
            "other Wear OS trackers"}. Carbsai has no watch app of '
        'its own yet.',
      ),
      const SizedBox(height: 24),

      const _Heading('Turning it off'),
      _Body(
        'Nothing new is written. What is already in '
        '$healthStoreName stays there — it is your data, in your '
        'health app, and this app does not get to delete it. Remove '
        'it in $healthStoreName itself, where you can see exactly '
        'what is going.',
      ),
      const SizedBox(height: 16),
      const _Body(
        'Carbsai never reads your health data, and nothing written '
        'here leaves your phone.',
      ),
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
        height: wide ? 760 : 1180,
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

  String _statusLine(HealthAvailability? availability) => switch (availability) {
        null => 'Checking…',
        HealthAvailability.ready => _on
            ? 'Your diary is being copied into $healthStoreName.'
            : 'Off. Your diary stays in Carbsai.',
        HealthAvailability.notInstalled =>
          'Health Connect is not on this phone yet. It is a free Google app, '
              'and it is where Android keeps health data.',
        HealthAvailability.needsUpdate =>
          'Health Connect is out of date on this phone.',
        HealthAvailability.unsupported =>
          'This device has no health store to write to.',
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
  Widget build(BuildContext context) => Text(
        text,
        style: AppTypography.body(color: AppColors.placeholder),
      );
}
