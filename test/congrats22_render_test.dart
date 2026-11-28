import 'package:carbsai/features/premium/presentation/plan_detail_screen.dart';
import 'package:carbsai/core/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/design_render.dart';

void main() {
  setUpAll(loadDesignFonts);

  testWidgets('congrats22 matches the design artboard', (tester) async {
    await renderScreen(
      tester,
      // The purchase confirmation now opens over plan detail: Subscribe goes
      // straight to the store's own sheet, with no review step between.
      PlanDetailScreen(
        plan: SubscriptionPlan.catalogue[0],
        showSuccessInitially: true,
      ),
      outputName: 'congrats22_actual.png',
    );
  });
}
