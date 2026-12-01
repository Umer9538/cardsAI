import 'package:carbsai/core/design/design_canvas.dart';
import 'package:carbsai/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';
import 'support/screens.dart';

/// Every screen in Urdu and in Arabic, right to left, set in Noto Naskh, at
/// the 1.15x text ceiling — the same sweep `responsive_overflow_test` runs in
/// English. Naskh sits taller than Space Grotesk and the translations are
/// rarely the English length, and every box on the artboard is a fixed
/// height: an overflow here is a clipped or striped string on a real phone.
void main() {
  setUpAll(loadDesignFonts);

  for (final locale in const [Locale('ur'), Locale('ar')]) {
    testWidgets('no overflow in ${locale.languageCode} at the text ceiling', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(428, 926);
      tester.platformDispatcher.textScaleFactorTestValue =
          DesignCanvas.maxTextScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final scope = await designScopeBuilder();
      final failures = <String>[];
      for (final (name, screen) in appScreens()) {
        await tester.pumpWidget(
          scope(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              home: screen,
            ),
          ),
        );
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        if (name == 'login') {
          // The sweep is only worth something if it renders the translation.
          expect(
            find.textContaining(RegExp(r'[\u0600-\u06FF]')),
            findsWidgets,
            reason: 'login rendered no ${locale.languageCode} text',
          );
        }
        final error = tester.takeException();
        if (error != null) {
          failures.add('$name: ${error.toString().split('\n').first}');
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }
}
