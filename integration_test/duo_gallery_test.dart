import 'package:carbsai/core/app_config.dart';
import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/providers/providers.dart';
import 'package:carbsai/core/theme/app_colors.dart';
import 'package:carbsai/data/local/json_store.dart';
import 'package:carbsai/data/local/seed_data.dart';
import 'package:carbsai/main.dart';
import 'package:carbsai/features/app/presentation/widgets/activity_sheet.dart';
import 'package:carbsai/features/app/presentation/widgets/meal_sheet.dart';
import 'package:carbsai/features/app/presentation/widgets/weight_card.dart';
import 'package:carbsai/features/diets/presentation/diet_detail_screen.dart';
import 'package:carbsai/features/favorites/presentation/favorites_screen.dart';
import 'package:carbsai/features/scan/presentation/describe_meal_screen.dart';
import 'package:carbsai/features/scan/presentation/food_search_screen.dart';
import 'package:carbsai/features/scan/presentation/scan_result_screen.dart';
import 'package:carbsai/features/scan/presentation/widgets/ai_disclosure.dart';
import 'package:carbsai/features/scan/presentation/widgets/barcode_entry_sheet.dart';
import 'package:carbsai/features/scan/presentation/widgets/item_edit_sheet.dart';
import 'package:carbsai/features/settings/presentation/change_password_screen.dart';
import 'package:carbsai/features/settings/presentation/legal_content.dart';
import 'package:carbsai/features/settings/presentation/legal_page_screen.dart';
import 'package:carbsai/features/settings/presentation/more_screen.dart';
import 'package:carbsai/features/settings/presentation/notification_settings_screen.dart';
import 'package:carbsai/features/settings/presentation/payment_method_screen.dart';
import 'package:carbsai/features/settings/presentation/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/screens.dart';
import 'package:carbsai/l10n/l10n.dart';

/// Every screen, sheet and dialog in the app, shown one at a time on whichever
/// iPhone Duo display is active, photographed, and checked.
///
///     flutter test integration_test/duo_gallery_test.dart \
///       -d <duo-simulator-udid> --dart-define=BACKEND=local
///
/// The walk only reaches the screens on the way from onboarding to the tabs.
/// This shows the rest — the scan flow, premium, profile, the legal pages and
/// every bottom sheet — because a reviewer opens all of them, on whichever
/// display the device happens to be in.
///
/// Two checks run on each, and both are logged rather than fatal so one screen
/// cannot hide the next:
///  * any layout exception — an overflow is a striped bar on a real device;
///  * any text or control reaching into the Duo's status-bar column, the 84pt
///    the system reserves down the right edge on both displays.
final List<String> _issues = [];

Future<void> _settle(WidgetTester tester, [int frames = 25]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

/// Opens a sheet or dialog over a plain screen once the first frame is up.
class _Opens extends ConsumerStatefulWidget {
  const _Opens(this.open);
  final Future<void> Function(BuildContext context, WidgetRef ref) open;

  @override
  ConsumerState<_Opens> createState() => _OpensState();
}

class _OpensState extends ConsumerState<_Opens> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.open(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(backgroundColor: AppColors.background);
}

const _locale = String.fromEnvironment('LOCALE');

void _checkStatusColumn(WidgetTester tester, String name) {
  final view = tester.view;
  final ratio = view.devicePixelRatio;
  final size = view.physicalSize / ratio;
  final right = view.padding.right / ratio;
  if (right <= 0) return;
  final edge = size.width - right;

  bool interactive(Widget w) =>
      w is InkWell ||
      w is GestureDetector ||
      w is ButtonStyleButton ||
      w is IconButton ||
      w is EditableText;

  final seen = <String>{};
  for (final element
      in find
          .byWidgetPredicate((w) => w is RichText || interactive(w))
          .evaluate()) {
    final object = element.renderObject;
    if (object is! RenderBox || !object.attached || !object.hasSize) continue;
    if (object.size.isEmpty) continue;
    final a = object.localToGlobal(Offset.zero);
    final b = object.localToGlobal(object.size.bottomRight(Offset.zero));
    final rect = Rect.fromPoints(a, b);
    // Only what is actually on the glass: below the fold is a scroll away and
    // is checked when it is scrolled to, which a reviewer would do.
    if (rect.bottom <= 0 || rect.top >= size.height) continue;
    if (rect.right > edge + 1 && rect.left < size.width) {
      final widget = element.widget;
      final label = widget is RichText
          ? widget.text.toPlainText().replaceAll('\n', ' ')
          : widget.runtimeType.toString();
      if (seen.add(label)) {
        _issues.add(
          '$name: "$label" reaches ${rect.right.toStringAsFixed(0)} '
          'into the status column at ${edge.toStringAsFixed(0)}',
        );
      }
    }
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every screen, sheet and dialog on this Duo display', (
    tester,
  ) async {
    final store = await JsonStore.open();
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    debugPrint('>>> DISPLAY ${size.width.toInt()}x${size.height.toInt()}');

    final food = SeedData.scannedFoods.first;
    final meal = SeedData.diary(DateTime.now()).first;

    final entries = <(String, Widget)>[
      ...appScreens(),
      // Never in any sweep before this.
      ('profile', const ProfileScreen()),
      ('change password', const ChangePasswordScreen()),
      ('change password done', const ChangePasswordScreen(showSuccess: true)),
      ('more', const MoreScreen()),
      ('more delete confirm', const MoreScreen(showDeleteConfirm: true)),
      ('notification settings', const NotificationSettingsScreen()),
      ('payment method', const PaymentMethodScreen()),
      ('favorites', const FavoritesScreen()),
      ('describe meal', const DescribeMealScreen()),
      ('food search', const FoodSearchScreen()),
      ('food search results', FoodSearchScreen(results: SeedData.scannedFoods)),
      ('diet detail', DietDetailScreen(plan: SeedData.dietPlans.first)),
      (
        'scan result filled',
        ScanResultScreen(
          result: ScanResult(
            id: 'preview',
            capturedAt: DateTime(2026, 8, 27, 13),
            items: SeedData.scannedFoods,
            photoPath: 'assets/images/app/scan_food.webp',
            confidence: FoodConfidence.medium,
          ),
        ),
      ),
      (
        'privacy policy',
        const LegalPageScreen(title: 'Privacy Policy', blocks: privacyPolicy),
      ),
      // Sheets and the one dialog every scan passes through.
      ('sheet item edit', _Opens((c, r) => showItemEditSheet(c, food))),
      ('sheet barcode entry', _Opens((c, r) => showBarcodeEntrySheet(c))),
      ('sheet activity', _Opens((c, r) => showActivitySheet(c))),
      ('sheet meal', _Opens((c, r) => showMealSheet(c, r, meal))),
      ('sheet weight', _Opens((c, r) => showWeightSheet(c, r))),
      ('dialog ai disclosure', _Opens((c, r) => confirmAiDisclosure(c, r))),
    ];

    // `--dart-define=ONLY=scanning,scan result` shows just those, for
    // checking one screen at a time without sitting through all fifty.
    const only = String.fromEnvironment('ONLY');
    final wanted = only.isEmpty
        ? null
        : only.split(',').map((n) => n.trim()).toSet();

    var shown = 0;
    for (final (name, screen) in entries) {
      if (wanted != null && !wanted.contains(name)) continue;
      shown++;
      await tester.pumpWidget(
        ProviderScope(
          // A fresh tree per entry, so a sheet left open by the previous one
          // cannot be photographed over the next.
          key: UniqueKey(),
          overrides: [
            jsonStoreProvider.overrideWithValue(store),
            backendProvider.overrideWithValue(AppBackend.local),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            // The app's own default, so what is photographed is what ships.
            builder: appSystemBars,
            // `--dart-define=LOCALE=ur` (or ar) photographs a translation.
            locale: _locale.isEmpty ? null : Locale(_locale),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: screen,
          ),
        ),
      );
      await _settle(tester);
      final error = tester.takeException();
      if (error != null) {
        _issues.add('$name: ${error.toString().split('\n').first}');
      }
      _checkStatusColumn(tester, name);
      debugPrint('>>> SCREEN ${name.replaceAll(' ', '-')}');
      await _settle(tester, 45); // held still for the camera
    }

    for (final issue in _issues) {
      debugPrint('>>> ISSUE $issue');
    }
    debugPrint(
      '>>> GALLERY DONE, $shown shown, '
      '${_issues.length} issues',
    );
  });
}
