import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/models/models.dart';
import '../../../../core/nutrition/household_measure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/widgets/auth_widgets.dart';

/// Opens the correction sheet for [food] and returns what the user changed.
///
/// Reached from the scan result and from a meal already in the diary — both
/// need the same thing, and a correction that only works before you log is
/// half a feature.
Future<ItemEdit?> showItemEditSheet(BuildContext context, FoodItem food) {
  return showModalBottomSheet<ItemEdit>(
    context: context,
    // Placed inside the safe area, so on the iPhone Duo the sheet keeps
    // clear of the status column itself and its own SafeArea adds no dead
    // 84pt strip down the right of a sheet nowhere near it.
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ItemEditSheet(food: food),
  );
}

/// What the correction sheet hands back.
class ItemEdit {
  const ItemEdit({required this.name, required this.nutrition, this.grams});

  final String name;
  final Nutrition nutrition;
  final double? grams;
}

/// Correct one item: its name, its weight, and every number.
///
/// This exists because of the sharpest finding in the competitor research —
/// **correction friction, not error rate, is what separates a one-star review
/// from a five-star one.** The same inaccuracy earns either, depending only on
/// whether fixing it is fast and free. Users write five-star reviews that name
/// the error ("I like that I can go back and correct or fill in blanks") and
/// one-star reviews that name the lock ("If calories are clearly wrong on a
/// scan you cannot change them").
///
/// So: every field is editable, nothing here is ever paywalled, and it is two
/// taps from the number being wrong to the number being right.
///
/// **Weight drives the macros.** Typing a new gram figure rescales all four
/// numbers from the per-gram baseline, because that is how someone thinks — "it
/// was more like 180 g" is a statement about the portion, not about protein.
/// Typing into a macro field afterwards overrides just that number and stops
/// the rescaling for it, so a manual correction is never silently undone.
class ItemEditSheet extends StatefulWidget {
  const ItemEditSheet({super.key, required this.food});

  final FoodItem food;

  @override
  State<ItemEditSheet> createState() => _ItemEditSheetState();
}

class _ItemEditSheetState extends State<ItemEditSheet> {
  /// The name as the reader saw it — "چکن کڑاہی" over an English
  /// "Chicken karahi". Left as it is, the English goes back, so a food's
  /// database name is only replaced when someone actually types a new one.
  late final String _shownName = ContentText.food(
    widget.food,
    context.languageCode,
  );

  late final TextEditingController _name = TextEditingController(
    text: _shownName,
  );
  late final TextEditingController _grams = TextEditingController(
    text: widget.food.portionGrams == null
        ? ''
        : _trim(widget.food.portionGrams!),
  );
  late final TextEditingController _calories = TextEditingController(
    text: _trim(widget.food.nutrition.calories),
  );
  late final TextEditingController _protein = TextEditingController(
    text: _trim(widget.food.nutrition.protein),
  );
  late final TextEditingController _carbs = TextEditingController(
    text: _trim(widget.food.nutrition.carbs),
  );
  late final TextEditingController _fat = TextEditingController(
    text: _trim(widget.food.nutrition.fat),
  );

  /// The figures the sheet opened with, and the weight they belong to. Grams
  /// rescale from here rather than from the current field values, so nudging
  /// the weight up and back down returns to where it started instead of
  /// compounding — the same reason `adjustPortion` scales from `_asAnalysed`.
  late final Nutrition _baseline = widget.food.nutrition;
  late final String _baselineName = widget.food.name;
  late final double? _baselineGrams = widget.food.portionGrams;

  /// Household measures for this food — rotis, katoris, plates — if any.
  late final List<HouseholdMeasure> _measures = HouseholdMeasure.forFood(
    widget.food.name,
  );

  /// Macro fields the user has typed into. Rescaling leaves these alone.
  final Set<String> _pinned = {};

  @override
  void dispose() {
    for (final c in [_name, _grams, _calories, _protein, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  static String _trim(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(1);

  /// The field's value, or [fallback] when it does not hold a number.
  ///
  /// It used to fall back to **0**, which is the worst possible answer here: a
  /// typo in the Calories field wrote a 0 kcal food into the diary, silently
  /// and permanently, and 0 is indistinguishable from a real zero-calorie
  /// entry. Keeping what was already there means a mistyped correction leaves
  /// the estimate alone instead of destroying it. Digits are the only thing
  /// the field accepts now, so this is the second line of defence rather than
  /// the first.
  static double _read(TextEditingController c, double fallback) {
    final value = double.tryParse(c.text.trim().replaceAll(',', '.'));
    if (value == null || value.isNaN || value < 0) return fallback;
    // No food has a five-figure macro. Beyond this it is a slipped decimal or
    // a held-down key, and it would wreck the day's totals.
    return value > 99999 ? fallback : value;
  }

  void _onGramsChanged(String _) {
    final base = _baselineGrams;
    final next = double.tryParse(_grams.text.trim().replaceAll(',', '.'));
    // Nothing to scale from: an item with no weight simply records one.
    if (base == null || base <= 0 || next == null || next <= 0) return;

    final factor = next / base;
    void apply(String key, TextEditingController c, double baseValue) {
      if (_pinned.contains(key)) return;
      c.text = _trim(baseValue * factor);
    }

    setState(() {
      apply('calories', _calories, _baseline.calories);
      apply('protein', _protein, _baseline.protein);
      apply('carbs', _carbs, _baseline.carbs);
      apply('fat', _fat, _baseline.fat);
    });
  }

  void _save() {
    final grams = double.tryParse(_grams.text.trim().replaceAll(',', '.'));
    Navigator.of(context).pop(
      ItemEdit(
        // Trimmed, and never empty — a blank name reached the diary from the
        // scan result path, which did not guard it the way the meal sheet did.
        name: switch (_name.text.trim()) {
          '' => _baselineName,
          final typed when typed == _shownName => _baselineName,
          final typed => typed,
        },
        grams: grams != null && grams > 0 ? grams : null,
        // Fibre and sugar are carried through untouched: the sheet does not
        // offer them, so it must not silently zero them.
        // The baseline is what the item held before this sheet opened, so an
        // unreadable field leaves that number exactly as it was.
        nutrition: _baseline.copyWith(
          calories: _read(_calories, _baseline.calories),
          protein: _read(_protein, _baseline.protein),
          carbs: _read(_carbs, _baseline.carbs),
          fat: _read(_fat, _baseline.fat),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // The sheet sits above the keyboard rather than behind it. Same lesson as
      // `resizeToAvoidBottomInset` on every other screen with a field.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.inkMuted,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        padding: const EdgeInsets.fromLTRB(19, 12, 19, 24),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.controlMuted,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  context.l10n.editTitle,
                  style: AppTypography.cardHeading(),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.editSubtitle,
                  style: AppTypography.meta(color: AppColors.placeholder),
                ),
                const SizedBox(height: 18),
                SheetField(label: context.l10n.editFood, controller: _name),
                const SizedBox(height: 14),
                SheetField(
                  label: context.l10n.editWeight,
                  controller: _grams,
                  numeric: true,
                  hint: widget.food.portionDescription.isEmpty
                      ? context.l10n.editOptional
                      : ContentText.portion(widget.food, context.languageCode),
                  onChanged: _onGramsChanged,
                ),
                // Rotis, katoris, plates: the units the food is counted in.
                if ((_baselineGrams ?? 0) > 0 && _measures.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in _measures)
                        _MeasureChip(
                          measure: m,
                          selected:
                              double.tryParse(_grams.text.trim()) == m.grams,
                          onTap: () {
                            _grams.text = _trim(m.grams);
                            _onGramsChanged(_grams.text);
                          },
                        ),
                    ],
                  ),
                ],
                if ((_baselineGrams ?? 0) > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.editRescaleNote,
                    style: AppTypography.meta(color: AppColors.textSecondary),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: SheetField(
                        label: context.l10n.editCalories,
                        controller: _calories,
                        numeric: true,
                        onChanged: (_) => _pinned.add('calories'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SheetField(
                        label: context.l10n.editProtein,
                        controller: _protein,
                        numeric: true,
                        onChanged: (_) => _pinned.add('protein'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SheetField(
                        label: context.l10n.editCarbs,
                        controller: _carbs,
                        numeric: true,
                        onChanged: (_) => _pinned.add('carbs'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SheetField(
                        label: context.l10n.editFat,
                        controller: _fat,
                        numeric: true,
                        onChanged: (_) => _pinned.add('fat'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: GhostButton(
                          label: context.l10n.cancel,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: PrimaryButton(
                          label: context.l10n.save,
                          onPressed: _save,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One labelled field in the correction sheet.
class SheetField extends StatelessWidget {
  const SheetField({
    super.key,
    required this.label,
    required this.controller,
    this.numeric = false,
    this.hint,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final bool numeric;
  final String? hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.meta(color: AppColors.placeholder)),
        const SizedBox(height: 6),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outline),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.centerLeft,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: numeric
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            // A macro field that cannot contain a letter never has to be
            // rejected, and never silently becomes zero.
            inputFormatters: numeric
                ? [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    LengthLimitingTextInputFormatter(7),
                  ]
                : [LengthLimitingTextInputFormatter(60)],
            style: AppTypography.body(),
            cursorColor: AppColors.primary,
            decoration: InputDecoration.collapsed(
              hintText: hint ?? '',
              hintStyle: AppTypography.body(color: AppColors.placeholder),
            ),
          ),
        ),
      ],
    );
  }
}

/// An outline counterpart to [PrimaryButton], for the quieter half of a pair.
///
/// Local to this file: it exists for the correction sheet's Cancel and nothing
/// else uses it yet. Promote it to a shared widget the second time it is needed.
class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: AppColors.outline),
        ),
        child: Text(label, style: AppTypography.buttonLabel()),
      ),
    );
  }
}

/// One household measure: "2 roti", with the weight it stands for beneath.
class _MeasureChip extends StatelessWidget {
  const _MeasureChip({
    required this.measure,
    required this.selected,
    required this.onTap,
  });

  final HouseholdMeasure measure;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.editMeasureSemantics(
        ContentText.measure(measure.label, context.languageCode),
        measure.grams.round(),
      ),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : null,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.outline,
            ),
          ),
          child: Text(
            '${ContentText.measure(measure.label, context.languageCode)} · '
            '${context.languageCode == 'en' ? '${measure.grams.round()} g' : NutritionFormat.grams(measure.grams.roundToDouble())}',
            style: AppTypography.meta(
              color: selected ? AppColors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
