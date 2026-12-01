import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/models/models.dart';
import '../../../core/nutrition/recent_foods.dart';
import '../../../core/providers/providers.dart';
import '../../../core/repositories/repositories.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/l10n.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';
import '../../premium/presentation/widgets/premium_widgets.dart';
import 'scan_controller.dart';
import 'widgets/pinned_cta.dart';

/// Search the food database and build a meal by hand.
///
/// Not in the design. It is the path that always works: no camera, no model, no
/// quota, and it costs nothing — which makes it the right fallback when a photo
/// fails and the honest option once someone has used up their scans.
class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({
    super.key,
    this.onBack,
    this.onDone,
    this.onDescribe,
    this.results,
  });

  final VoidCallback? onBack;

  /// Fired once the picked foods are in the controller.
  final VoidCallback? onDone;

  /// Hands the typed query to the describe-a-meal path.
  ///
  /// The databases behind this screen are USDA FoodData Central and Open Food
  /// Facts, and neither holds most home-cooked South Asian food — a tester
  /// searched "malai botti" and got a full stop. The app can answer that
  /// question: the describe path sends the words to the model and is the one
  /// route that works for any dish. Without this the screen names the gap and
  /// then leaves the person on it.
  final void Function(String query)? onDescribe;

  /// Pins the result list, shadowing whatever a search would return.
  ///
  /// Null means "run the real search". Without this the only state a test can
  /// reach is the empty one, which is how a result row shipped two pixels over
  /// its own box.
  final List<FoodItem>? results;

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  final _query = TextEditingController();
  final _fieldKey = GlobalKey();
  final _picked = <FoodItem>[];

  /// The foods this person already logs, shown until they type.
  ///
  /// Held in state rather than read in `build` so the list does not reshuffle
  /// under a finger when the diary stream ticks mid-tap.
  List<FrequentFood> _recent = const [];

  final _focus = FocusNode();

  Timer? _debounce;
  late List<FoodItem> _results = widget.results ?? const [];
  bool _searching = false;
  String? _error;

  /// Long enough that typing a word does not fire five requests, short enough
  /// that the list does not feel stuck. Open Food Facts rate-limits anonymous
  /// clients, so this is politeness as well as UX.
  static const Duration _debounceFor = Duration(milliseconds: 450);

  @override
  void initState() {
    super.initState();
    // Read once, on open. The screen is short-lived and the diary does not
    // change while it is up.
    _loadRecent();
  }

  /// Reads the diary once, on open. The screen is short-lived and the diary
  /// does not change while it is up.
  Future<void> _loadRecent() async {
    List<FrequentFood> foods;
    try {
      foods = await ref.read(recentFoodsProvider.future);
    } catch (_) {
      // A diary that will not load is the empty case for this screen's
      // purposes. Search still works.
      foods = const [];
    }
    if (!mounted) return;
    setState(() => _recent = foods);

    // The keyboard is raised only when there is nothing to tap. With recents on
    // screen it would cover the very list that makes this screen worth opening;
    // with an empty diary, typing is the only thing to do, so not raising it
    // would cost a tap.
    if (foods.isEmpty) _focus.requestFocus();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() {
        _results = const [];
        _error = null;
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(_debounceFor, () => _search(value));
  }

  Future<void> _search(String value) async {
    try {
      final results = await ref.read(foodDatabaseProvider).search(value.trim());
      if (!mounted || value != _query.text) return;
      setState(() {
        _results = results;
        _error = results.isEmpty
            ? context.l10n.searchNothingFound(value.trim())
            : null;
        _searching = false;
      });
    } on RepositoryException catch (e) {
      if (!mounted) return;
      setState(() {
        _results = const [];
        _error = context.content(e.message);
        _searching = false;
      });
    }
  }

  void _done() {
    if (_picked.isEmpty) return;
    ref.read(scanControllerProvider.notifier).fromSearch(List.of(_picked));
    widget.onDone?.call();
  }

  /// True while the list is showing recents rather than search results.
  bool get _showingRecent => _query.text.trim().length < 2 && _results.isEmpty;

  /// What the list is actually drawing.
  List<FoodItem> get _rows =>
      _showingRecent ? [for (final f in _recent) f.item] : _results;

  double get _listTop => _picked.isEmpty ? 300 : 300 + 44.0;

  /// Row pitch: a 66pt row and a 12pt gap.
  static const double _rowPitch = 78;

  /// Room the content must leave beneath itself.
  ///
  /// "Add to My Diet" is pinned to the *viewport*, so it covers the bottom
  /// `926 - 832` units of every scroll position. Same debt the floating tab bar
  /// charges, and the same 16 on top so the last row clears rather than touches.
  static const double _ctaClearance = PinnedCta.clearance;

  /// Tall enough to hold every result.
  ///
  /// This used to add `(results * 78).clamp(0, 900)`, which stops growing after
  /// eleven rows — so a search that returned thirty put nineteen of them past
  /// the end of the canvas, where no amount of scrolling reaches them. The
  /// list's own geometry is the only thing that can say how tall it is.
  double get _contentHeight {
    if (_rows.isEmpty) return DesignCanvas.designHeight;
    final listBottom = _listTop + _rows.length * _rowPitch - 12;
    // Only owed while the band is actually there.
    final bottom = listBottom + (_picked.isEmpty ? 20 : _ctaClearance);
    return bottom < DesignCanvas.designHeight
        ? DesignCanvas.designHeight
        : bottom;
  }

  /// The two-column artboard's height on a wide window: the search column
  /// or the list, whichever ends lower, with the list starting level with the
  /// search box. Never less than the open Duo shows at once, so a short list
  /// sits at the top rather than floating in the middle.
  double get _wideHeight {
    final shift = _listTop - 147;
    final listEnd = _rows.isEmpty
        ? _listTop + 420
        : _listTop +
              _rows.length * _rowPitch -
              12 +
              (_picked.isEmpty ? 20 : _ctaClearance);
    return math.max(660, listEnd - shift);
  }

  @override
  Widget build(BuildContext context) {
    final wide = DesignSpread.wanted(context);
    final head = <Widget>[
      PremiumTopBar(title: context.l10n.searchTitle, onBack: widget.onBack),

      Positioned(
        left: 20,
        top: 147,
        width: 388,
        height: 50,
        // One identity across the phone, short and wide layouts, so folding
        // the iPhone Duo mid-typing keeps the field, its focus and its keyboard.
        child: KeyedSubtree(
          key: _fieldKey,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.inkMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outline),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _query,
                    focusNode: _focus,
                    style: AppTypography.body(),
                    cursorColor: AppColors.primary,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration.collapsed(
                      hintText: context.l10n.searchHint,
                      hintStyle: AppTypography.body(
                        color: AppColors.placeholder,
                      ),
                    ),
                    onChanged: _onQueryChanged,
                  ),
                ),
                if (_searching)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.placeholder,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),

      Positioned(
        left: 20,
        top: 215,
        width: 388,
        height: 60,
        child: Text(
          _showingRecent && _recent.isNotEmpty
              ? context.l10n.searchRecentCaption
              // Named the wrong database. Search reads the USDA
              // FoodData Central mirror first and only falls through to
              // Open Food Facts when that has nothing — so the line
              // credited the last resort and explained the wrong gaps.
              : context.l10n.searchSourceCaption,
          style: AppTypography.meta(color: AppColors.textSecondary),
        ),
      ),

      if (_picked.isNotEmpty)
        Positioned(
          left: 20,
          top: 292,
          width: 388,
          height: 30,
          child: Text(
            context.l10n.searchAddedSummary(
              _picked.length,
              NutritionFormat.calories(
                Nutrition.sum(_picked.map((f) => f.nutrition)).calories,
              ),
            ),
            style: AppTypography.label(color: AppColors.accentGreen),
          ),
        ),
    ];
    final list = <Widget>[
      if (_error != null && !_showingRecent)
        Positioned(
          left: 20,
          top: _listTop,
          width: 388,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                style: AppTypography.socialLabel(color: AppColors.placeholder),
              ),
              // A search that found nothing is not the end of the
              // road, and saying so is the whole point: these two
              // databases are reference tables of mostly Western and
              // packaged food, and the model handles everything they
              // do not. Offering it here turns the most common dead
              // end in the app into one tap.
              if (widget.onDescribe != null) ...[
                const SizedBox(height: 14),
                Text(
                  context.l10n.searchDescribeNote,
                  style: AppTypography.meta(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                _DescribeInstead(
                  onTap: () => widget.onDescribe!(_query.text.trim()),
                ),
              ],
            ],
          ),
        ),

      // Nothing typed and nothing logged yet — a brand-new account
      // lands here, and it used to be a title, a caption and 700pt of
      // black. These are the foods that actually resolve in the
      // reference tables, so a first tap returns something.
      if (_showingRecent && _recent.isEmpty && !_searching)
        Positioned(
          left: 20,
          top: _listTop,
          width: 388,
          child: _Suggestions(
            onPick: (term) {
              _query.text = term;
              _onQueryChanged(term);
            },
          ),
        ),

      for (final (i, food) in _rows.indexed)
        Positioned(
          left: 20,
          top: _listTop + i * _rowPitch,
          width: 388,
          child: _ResultRow(
            food: food,
            added: _picked.any((f) => f.name == food.name),
            onTap: () => setState(() {
              final existing = _picked.indexWhere((f) => f.name == food.name);
              if (existing >= 0) {
                _picked.removeAt(existing);
              } else {
                _picked.add(food);
              }
            }),
          ),
        ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          DesignCanvas(
            background: AppColors.background,
            width: wide ? DesignSpread.width : DesignCanvas.designWidth,
            height: wide ? _wideHeight : _contentHeight,
            children: wide
                ? DesignSpread.children(
                    left: head,
                    right: list,
                    rightFrom: _listTop,
                    rightTo: 147,
                    height: _contentHeight,
                  )
                : [...head, ...list],
          ),

          // Pinned to the viewport, not to the canvas. On the canvas it sat at
          // a fixed y in a container that grows with the results, so once a
          // search returned more than a screenful the button scrolled up into
          // the middle of the list and drew across the rows.
          //
          // Shown only once something is picked. With the keyboard up the
          // viewport is barely half a screen, and a permanently-disabled
          // 138-unit band across the bottom of it left about one and a half
          // results visible — covering the exact thing the screen is for.
          if (_picked.isNotEmpty)
            PinnedCta(
              rightColumn: wide,
              child: PrimaryButton(
                label: context.l10n.searchAddToDiet(_picked.length),
                onPressed: _done,
              ),
            ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.food, required this.added, this.onTap});

  final FoodItem food;
  final bool added;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          color: AppColors.inkMuted,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: added ? AppColors.accentGreen : AppColors.outline,
          ),
        ),
        // 8, not 10. The two lines are 25 and 19 with a 2pt gap = 46, which
        // is exactly what 66 less 10 top and bottom leaves — no slack at all,
        // so the fraction a font's line box rounds up by put the column two
        // pixels over its own box on a device. Padding is what yields here;
        // 66 is the row pitch the list geometry is built on.
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
        child: Row(
          children: [
            // Shrinks rather than overflows: Naskh's line box is taller than
            // Space Grotesk's, and an Urdu or Arabic name put the two lines
            // two pixels over this row on a Pixel 8.
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: _lines(context, box.maxWidth),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              added ? Icons.check_circle : Icons.add_circle_outline,
              size: 24,
              color: added ? AppColors.accentGreen : AppColors.placeholder,
            ),
          ],
        ),
      ),
    );
  }

  Widget _lines(BuildContext context, double width) => SizedBox(
    // The row's own width, so a long name still ellipsises at the icon.
    width: width,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.foodName(food),
          style: AppTypography.body(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          '${ContentText.portion(food, context.languageCode)} · '
          '${NutritionFormat.calories(food.nutrition.calories)}',
          style: AppTypography.meta(color: AppColors.placeholder),
          maxLines: 1,
        ),
      ],
    ),
  );
}

/// The way out of a search that found nothing.
class _DescribeInstead extends StatelessWidget {
  const _DescribeInstead({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.searchDescribeInsteadSemantics,
      // Declared here, not only on the child: `excludeSemantics` drops the
      // child's own tap action, so without this the control announced itself
      // as a button that a screen reader then could not activate.
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Text(
            context.l10n.searchDescribeInstead,
            style: AppTypography.cardHeading(color: AppColors.white),
          ),
        ),
      ),
    );
  }
}

/// Starter taps for an account with no history.
///
/// Deliberately generic reference foods rather than anything regional: these
/// have to *resolve*, and the tables behind this screen are strongest exactly
/// here. A suggestion that returns "nothing found" would be worse than no
/// suggestion at all.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onPick});

  final void Function(String term) onPick;

  static const List<String> terms = [
    'Chicken breast',
    'Rice',
    'Egg',
    'Milk',
    'Banana',
    'Bread',
    'Yogurt',
    'Potato',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.searchSuggestionsHeading,
          style: AppTypography.cardHeading(),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final term in terms)
              Semantics(
                button: true,
                label: context.l10n.searchTermSemantics(term),
                // Declared here, not only on the child: `excludeSemantics` drops the
                // child's own tap action, so without this the control announced itself
                // as a button that a screen reader then could not activate.
                onTap: () => onPick(term),
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => onPick(term),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inkMuted,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Text(term, style: AppTypography.socialLabel()),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
