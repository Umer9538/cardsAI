// Two screens the l10n overflow sweep does not render — Profile and a search
// with results — at the Pixel 8's size and two others, in every language.
// Both shipped a two-line row with no slack, and Naskh's taller line box put
// each two pixels over on a real Pixel 8 in Urdu and Arabic.
import 'package:carbsai/features/settings/presentation/profile_screen.dart';
import 'package:carbsai/features/scan/presentation/food_search_screen.dart';
import 'package:carbsai/data/local/seed_data.dart';
import 'package:carbsai/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/design_render.dart';

void main() {
  setUpAll(loadDesignFonts);
  for (final lang in ['ur', 'ar', 'en']) {
    for (final size in const [Size(412, 915), Size(428, 926), Size(375, 667)]) {
      testWidgets('$lang $size', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        final scope = await designScopeBuilder();
        for (final screen in [
          const ProfileScreen(),
          FoodSearchScreen(results: SeedData.scannedFoods),
        ]) {
          await tester.pumpWidget(
            scope(
              MaterialApp(
                locale: Locale(lang),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: appLocalizationsDelegates,
                home: screen,
              ),
            ),
          );
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
          final e = tester.takeException();
          expect(e, isNull, reason: '${screen.runtimeType}: $e');
        }
      });
    }
  }
}
