import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/design_canvas.dart';
import '../../../core/design/design_spread.dart';
import '../../../core/models/models.dart';
import '../../../core/nutrition/target_calculator.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/l10n.dart';
import 'quiz_answers.dart';
import 'widgets/quiz_build_step.dart';
import 'widgets/quiz_controls.dart';

/// The steps, in order. `goalWeight` is skipped when maintaining.
enum _Step {
  motivation,
  gender,
  age,
  height,
  weight,
  activity,
  goal,
  goalWeight,
  diet,
  meals,
  obstacle,
  reminders,
  building,
  plan,
}

/// Personalisation quiz — **not in the Figma file**.
///
/// The design has three marketing onboarding pages and no quiz, but the app
/// cannot do its central job without one: every profile was getting
/// [UserProfile.defaultTargets], so a 22-year-old athlete and a sedentary
/// 55-year-old saw the same 2000 kcal ring on Home.
///
/// Built entirely from what the design does define — the onboarding artboard's
/// canvas, palette, type ramp, `blob.png` and the round CTA — so it reads as
/// the next stretch of onboarding rather than something bolted on.
///
/// ---------------------------------------------------------------------------
/// Why this many questions
/// ---------------------------------------------------------------------------
/// Five of them feed the arithmetic. The rest are context, and each one changes
/// something the person actually sees: the plan Home features, the tip the plan
/// screen closes with, whether meal reminders are on. A quiz question whose
/// answer goes nowhere is drop-off bought for nothing, so there are none of
/// those here.
///
/// Every step is skippable. Skipping leaves [UserProfile.defaultTargets], which
/// is what the app showed before this screen existed.
class OnboardingQuizScreen extends ConsumerStatefulWidget {
  const OnboardingQuizScreen({super.key, this.onFinished});

  /// Called once the answers are saved, or the quiz is skipped.
  final VoidCallback? onFinished;

  @override
  ConsumerState<OnboardingQuizScreen> createState() =>
      _OnboardingQuizScreenState();
}

class _OnboardingQuizScreenState extends ConsumerState<OnboardingQuizScreen> {
  QuizAnswers _answers = const QuizAnswers();
  int _index = 0;
  bool _saving = false;

  /// Which way the step transition slides, so going back reads as going back.
  bool _forward = true;

  List<_Step> get _steps => [
    _Step.motivation,
    _Step.gender,
    _Step.age,
    _Step.height,
    _Step.weight,
    _Step.activity,
    _Step.goal,
    // Maintaining has no goal weight to ask about, so the step disappears
    // rather than showing a slider with nothing to set.
    // Nor under 18, where the target is maintenance whatever the goal
    // (TargetCalculator.isMinor) and a goal weight would be a number the
    // app has said it will not aim at.
    if (_answers.goal != null &&
        _answers.goal != WeightGoal.maintain &&
        !_minor)
      _Step.goalWeight,
    _Step.diet,
    _Step.meals,
    _Step.obstacle,
    _Step.reminders,
    _Step.building,
    _Step.plan,
  ];

  _Step get _step => _steps[_index.clamp(0, _steps.length - 1)];

  bool get _minor => _answers.age < TargetCalculator.adultAge;

  /// One colour per question, cycled, so moving through the quiz is visibly
  /// moving rather than the same screen with new words.
  Color get _accent => QuizPalette.accentFor(_index);

  UserProfile get _draft =>
      _answers.applyTo(ref.read(profileProvider).value ?? _blankProfile);

  static final _blankProfile = UserProfile(id: 'draft', name: '', email: '');

  bool get _canAdvance => switch (_step) {
    _Step.motivation => _answers.motivation != null,
    _Step.gender => _answers.gender != null,
    _Step.activity => _answers.activity != null,
    _Step.goal => _answers.goal != null,
    _Step.diet => _answers.dietPreference != null,
    _Step.obstacle => _answers.obstacle != null,
    _ => true,
  };

  void _set(QuizAnswers next) => setState(() => _answers = next);

  void _advance() {
    if (_step == _Step.plan) {
      _finish();
      return;
    }
    setState(() {
      _forward = true;
      _index = (_index + 1).clamp(0, _steps.length - 1);
    });
  }

  void _back() {
    if (_index == 0) return;
    setState(() {
      _forward = false;
      _index -= 1;
    });
  }

  /// Saves the answers, the targets computed from them, and the one preference
  /// the quiz collects on another screen's behalf.
  ///
  /// A failure must not strand someone on the quiz, so this falls through to
  /// [onFinished] either way.
  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(profileRepositoryProvider).save(_draft);

      // Through the coordinator, not straight at the preference.
      //
      // Writing the flag directly is what it used to do, and it left Settings
      // showing "Meal Reminders: on" while Android had never been asked for
      // POST_NOTIFICATIONS — so every reminder was dropped by the OS and the
      // switch said otherwise. Verified on a device: granted=false, toggle on.
      //
      // Asking here is also the right moment. The person has just answered
      // "yes, remind me", which is exactly the context Android's own guidance
      // says a permission prompt should arrive in — and a refusal now leaves
      // the switch off rather than lying about it.
      await ref
          .read(mealRemindersProvider)
          .setEnabled(enabled: _answers.wantsReminders);
    } catch (error) {
      debugPrint('could not save quiz answers: $error');
    }
    if (mounted) widget.onFinished?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isPlan = _step == _Step.plan;
    final isBuilding = _step == _Step.building;
    final estimating = _answers.canEstimate && !isPlan && !isBuilding;

    // A window wider than tall — the open iPhone Duo. The phone stacks the
    // question over its answers with Continue at y=796, which on a display
    // about 660 tall was a scroll below the cards. Here the question, the
    // running estimate and Continue take the left column and the answers the
    // right, under a progress bar across both.
    final wide = DesignSpread.wanted(context);
    const answersLeft = DesignSpread.column + 20;

    // A short window — the folded iPhone Duo, an iPhone SE — shows about 760
    // of the 926 artboard, and Continue at 796 was below the fold. The header
    // moves up into room the phone spends on air, the answers keep the 368
    // six cards need at their 54pt floor, and Continue sits under them.
    final short = DesignSpread.short(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: QuizPalette.ground,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: QuizPalette.ground,
        body: DesignCanvas(
          background: QuizPalette.ground,
          width: wide ? DesignSpread.width : DesignCanvas.designWidth,
          height: wide ? _wideHeight : DesignCanvas.designHeight,
          children: [
            Positioned(
              left: 20,
              top: wide ? 40 : (short ? 40 : 71),
              width: wide ? DesignSpread.width - 40 : 388,
              height: 16,
              child: QuizProgress(
                fraction: (_index + 1) / _steps.length,
                accent: _accent,
              ),
            ),
            if (_index > 0 && !isBuilding)
              Positioned(
                left: 20,
                top: wide ? 65 : (short ? 60 : 96),
                child: QuizTextButton(label: context.l10n.back, onTap: _back),
              ),
            if (!isPlan && !isBuilding)
              Positioned(
                right: 20,
                top: wide ? 65 : (short ? 60 : 96),
                child: QuizTextButton(
                  label: context.l10n.skip,
                  onTap: widget.onFinished,
                ),
              ),
            // The question moves with its answers rather than snapping while
            // the cards slide, which made the two read as separate screens.
            Positioned(
              left: 20,
              top: wide ? 150 : (short ? 88 : 148),
              width: 388,
              height: 84,
              child: QuizFade(
                step: _step,
                child: Text(
                  _title(context.l10n),
                  style: AppTypography.authTitle(color: QuizPalette.ink),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Positioned(
              left: 20,
              top: wide ? 240 : (short ? 172 : 238),
              width: 388,
              height: 50,
              child: QuizFade(
                step: _step,
                child: Text(
                  _subtitle(context.l10n),
                  style: AppTypography.body(color: AppColors.inkMuted),
                  textAlign: TextAlign.center,
                  // The box is two lines tall, inside a hard-clipped Stack, so
                  // without this a longer string is cut off mid-word and simply
                  // loses its ending.
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            // The running estimate. It moves while you answer, so the plan
            // assembles out of your own answers rather than arriving at the end
            // as an assertion.
            if (estimating)
              Positioned(
                left: 0,
                right: wide ? DesignSpread.column : 0,
                top: wide ? 330 : (short ? 224 : 296),
                child: Center(
                  child: QuizLiveTarget(calories: _draft.targets.calories),
                ),
              ),
            Positioned(
              left: wide ? answersLeft : 20,
              top: wide
                  ? 110
                  : short
                  ? (estimating ? 272 : 228)
                  : (estimating ? 348 : 312),
              width: 388,
              height: wide
                  ? _wideHeight - 140
                  : short
                  ? 644 - (estimating ? 272 : 228)
                  : (estimating ? 374 : 410),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => SlideTransition(
                  position: Tween(
                    begin: Offset(_forward ? 0.12 : -0.12, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: KeyedSubtree(key: ValueKey(_step), child: _body()),
              ),
            ),
            // The app's own CTA rather than the onboarding artboard's round
            // button on its white blob. That pairing belongs to the marketing
            // pages; here it sat on a dark ground looking like a sticker, and
            // this is the same button the auth screens end on.
            if (!isBuilding)
              Positioned(
                left: 20,
                top: wide ? _wideHeight - 100 : (short ? 652 : 796),
                width: 388,
                height: 58,
                child: StickerButton(
                  label: isPlan
                      ? context.l10n.quizLetsGo
                      : context.l10n.continueLabel,
                  accent: _accent,
                  busy: _saving,
                  onPressed: _canAdvance && !_saving ? _advance : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The open iPhone Duo shows about 660 artboard units at once.
  static const double _wideHeight = 660;

  String _title(AppLocalizations l) => switch (_step) {
    _Step.motivation => l.quizTitleMotivation,
    _Step.gender => l.quizTitleGender,
    _Step.age => l.quizTitleAge,
    _Step.height => l.quizTitleHeight,
    _Step.weight => l.quizTitleWeight,
    _Step.activity => l.quizTitleActivity,
    _Step.goal => l.quizTitleGoal,
    _Step.goalWeight => l.quizTitleGoalWeight,
    _Step.diet => l.quizTitleDiet,
    _Step.meals => l.quizTitleMeals,
    _Step.obstacle => l.quizTitleObstacle,
    _Step.reminders => l.quizTitleReminders,
    _Step.building => l.quizTitleBuilding,
    _Step.plan => l.quizTitlePlan,
  };

  String _subtitle(AppLocalizations l) => switch (_step) {
    _Step.motivation => l.quizSubtitleMotivation,
    _Step.gender => l.quizSubtitleGender,
    _Step.age => l.quizSubtitleAge,
    _Step.height => l.quizSubtitleHeight,
    _Step.weight => l.quizSubtitleWeight,
    _Step.activity => l.quizSubtitleActivity,
    _Step.goal => _minor ? l.quizSubtitleGoalMinor : l.quizSubtitleGoal,
    _Step.goalWeight => l.quizSubtitleGoalWeight,
    _Step.diet => l.quizSubtitleDiet,
    _Step.meals => l.quizSubtitleMeals,
    _Step.obstacle => l.quizSubtitleObstacle,
    _Step.reminders => l.quizSubtitleReminders,
    _Step.building => l.quizSubtitleBuilding,
    _Step.plan => l.quizSubtitlePlan,
  };

  /// Flipping units mid-quiz is deliberate: the height and weight steps are
  /// exactly where someone realises the app is asking in the wrong unit, and
  /// making them hunt for a setting at that moment is how you lose them.
  void _toggleUnits() => ref.read(unitSystemProvider.notifier).toggle();

  Widget _body() {
    final units = ref.watch(unitSystemProvider);
    final l = context.l10n;
    return switch (_step) {
      _Step.motivation => QuizOptions<Motivation>(
        accent: _accent,
        value: _answers.motivation,
        options: [
          for (final m in Motivation.values)
            (m, _motivationLabel(l, m), _motivationDetail(l, m)),
        ],
        onChanged: (v) => _set(_answers.copyWith(motivation: v)),
      ),
      _Step.gender => QuizOptions<Gender>(
        accent: _accent,
        value: _answers.gender,
        options: [
          (Gender.female, l.quizGenderFemale, null),
          (Gender.male, l.quizGenderMale, null),
          (Gender.unspecified, l.quizGenderUnspecified, l.quizGenderAverage),
        ],
        onChanged: (v) => _set(_answers.copyWith(gender: v)),
      ),
      _Step.age => QuizNumberSlider(
        accent: _accent,
        value: _answers.age.toDouble(),
        min: 13,
        max: 90,
        divisions: 77,
        unit: l.quizUnitYears,
        format: (v) => v.round().toString(),
        onChanged: (v) => _set(_answers.copyWith(age: v.round())),
      ),
      // The slider stays metric on both sides — its range, its divisions and
      // the value it hands back. Only the caption changes, so nothing
      // downstream has to know which units were on screen.
      _Step.height => QuizNumberSlider(
        accent: _accent,
        value: _answers.heightCm,
        min: 120,
        max: 220,
        divisions: 100,
        unit: units.heightUnit,
        format: units.formatHeight,
        onChanged: (v) => _set(_answers.copyWith(heightCm: v)),
        onToggleUnits: _toggleUnits,
        unitsLabel: units.isMetric
            ? l.quizUnitsToImperial
            : l.quizUnitsToMetric,
      ),
      _Step.weight => QuizNumberSlider(
        accent: _accent,
        value: _answers.weightKg,
        min: 35,
        max: 200,
        divisions: 330,
        unit: units.weightUnit,
        format: units.formatWeight,
        onChanged: (v) => _set(_answers.copyWith(weightKg: v)),
        onToggleUnits: _toggleUnits,
        unitsLabel: units.isMetric
            ? l.quizUnitsToImperial
            : l.quizUnitsToMetric,
      ),
      _Step.activity => QuizOptions<ActivityLevel>(
        accent: _accent,
        value: _answers.activity,
        options: [
          for (final level in ActivityLevel.values)
            (level, _activityLabel(l, level), _activityDetail(l, level)),
        ],
        onChanged: (v) => _set(_answers.copyWith(activity: v)),
      ),
      _Step.goal => QuizOptions<WeightGoal>(
        accent: _accent,
        value: _answers.goal,
        options: [
          (WeightGoal.lose, l.quizGoalLose, null),
          (WeightGoal.maintain, l.quizGoalMaintain, null),
          (WeightGoal.gain, l.quizGoalGain, null),
        ],
        onChanged: (v) => _set(
          _answers.copyWith(
            goal: v,
            goalWeightKg:
                _answers.goalWeightKg ??
                (v == WeightGoal.lose
                    ? _answers.weightKg - 5
                    : _answers.weightKg + 5),
          ),
        ),
      ),
      _Step.goalWeight => _GoalWeight(
        accent: _accent,
        answers: _answers,
        onWeight: (v) => _set(_answers.copyWith(goalWeightKg: v)),
        onRate: (v) => _set(_answers.copyWith(weeklyRateKg: v)),
      ),
      _Step.diet => QuizOptions<DietPreference>(
        accent: _accent,
        value: _answers.dietPreference,
        options: [
          for (final d in DietPreference.values) (d, _dietLabel(l, d), null),
        ],
        onChanged: (v) => _set(_answers.copyWith(dietPreference: v)),
      ),
      _Step.meals => QuizNumberSlider(
        accent: _accent,
        value: _answers.mealsPerDay.toDouble(),
        min: 2,
        max: 6,
        divisions: 4,
        unit: l.quizUnitPerDay,
        format: (v) => v.round().toString(),
        onChanged: (v) => _set(_answers.copyWith(mealsPerDay: v.round())),
      ),
      _Step.obstacle => QuizOptions<Obstacle>(
        accent: _accent,
        value: _answers.obstacle,
        options: [
          for (final o in Obstacle.values) (o, _obstacleLabel(l, o), null),
        ],
        onChanged: (v) => _set(_answers.copyWith(obstacle: v)),
      ),
      _Step.reminders => QuizOptions<bool>(
        accent: _accent,
        value: _answers.wantsReminders,
        options: [
          (true, l.quizRemindYes, l.quizRemindYesDetail),
          (false, l.quizRemindNo, l.quizRemindNoDetail),
        ],
        onChanged: (v) => _set(_answers.copyWith(wantsReminders: v)),
      ),
      _Step.building => _Building(
        accent: _accent,
        profile: _draft,
        onDone: _advance,
      ),
      _Step.plan => _Plan(profile: _draft, answers: _answers, accent: _accent),
    };
  }
}

// ---------------------------------------------------------------------------
// Option labels
// ---------------------------------------------------------------------------
// The enums carry English labels for code that has no BuildContext; the quiz
// shows them in the reader's language. Exhaustive switches, so a new value is
// a compile error here rather than an English word in an Urdu quiz.

String _motivationLabel(AppLocalizations l, Motivation m) => switch (m) {
  Motivation.lose => l.quizMotivationLose,
  Motivation.muscle => l.quizMotivationMuscle,
  Motivation.healthier => l.quizMotivationHealthier,
  Motivation.understand => l.quizMotivationUnderstand,
};

String _motivationDetail(AppLocalizations l, Motivation m) => switch (m) {
  Motivation.lose => l.quizMotivationLoseDetail,
  Motivation.muscle => l.quizMotivationMuscleDetail,
  Motivation.healthier => l.quizMotivationHealthierDetail,
  Motivation.understand => l.quizMotivationUnderstandDetail,
};

String _activityLabel(AppLocalizations l, ActivityLevel a) => switch (a) {
  ActivityLevel.sedentary => l.quizActivitySedentary,
  ActivityLevel.light => l.quizActivityLight,
  ActivityLevel.moderate => l.quizActivityModerate,
  ActivityLevel.very => l.quizActivityVery,
  ActivityLevel.athlete => l.quizActivityAthlete,
};

String _activityDetail(AppLocalizations l, ActivityLevel a) => switch (a) {
  ActivityLevel.sedentary => l.quizActivitySedentaryDetail,
  ActivityLevel.light => l.quizActivityLightDetail,
  ActivityLevel.moderate => l.quizActivityModerateDetail,
  ActivityLevel.very => l.quizActivityVeryDetail,
  ActivityLevel.athlete => l.quizActivityAthleteDetail,
};

String _dietLabel(AppLocalizations l, DietPreference d) => switch (d) {
  DietPreference.anything => l.quizDietAnything,
  DietPreference.vegetarian => l.quizDietVegetarian,
  DietPreference.vegan => l.quizDietVegan,
  DietPreference.keto => l.quizDietKeto,
  DietPreference.lowCarb => l.quizDietLowCarb,
  DietPreference.mediterranean => l.quizDietMediterranean,
};

String _obstacleLabel(AppLocalizations l, Obstacle o) => switch (o) {
  Obstacle.snacking => l.quizObstacleSnacking,
  Obstacle.portions => l.quizObstaclePortions,
  Obstacle.eatingOut => l.quizObstacleEatingOut,
  Obstacle.consistency => l.quizObstacleConsistency,
};

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------

/// Goal weight, plus how fast to get there.
class _GoalWeight extends StatelessWidget {
  const _GoalWeight({
    required this.accent,
    required this.answers,
    required this.onWeight,
    required this.onRate,
  });

  final Color accent;
  final QuizAnswers answers;
  final ValueChanged<double> onWeight;
  final ValueChanged<double> onRate;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rate = answers.weeklyRateKg;

    // The floor moves with height rather than being a constant, because a
    // healthy weight does. This slider used to start at 35 kg for everyone.
    final floor = TargetCalculator.healthyGoalFloorKg(answers.heightCm);
    final value = math.max(floor, answers.goalWeightKg ?? answers.weightKg);

    return Column(
      children: [
        QuizNumberSlider(
          accent: accent,
          value: math.min(value, 200),
          min: floor,
          max: 200,
          divisions: ((200 - floor) * 2).round(),
          unit: l.quizUnitGoalKg,
          format: (v) => v.toStringAsFixed(1),
          onChanged: onWeight,
        ),
        const SizedBox(height: 8),
        // Say the floor out loud. A slider that silently refuses to go lower
        // reads as broken; one that explains itself reads as looking after you.
        Text(
          l.quizGoalFloor(floor.toStringAsFixed(0)),
          style: AppTypography.meta(color: AppColors.inkMuted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            // 0.25 to 0.75 kg a week. Nothing faster is offered: the deficit
            // cap would quietly override it, and a control that does not do
            // what it says is worse than one that is not there.
            for (final option in const [0.25, 0.5, 0.75]) ...[
              Expanded(
                child: _RateChip(
                  accent: accent,
                  label: '${option.toStringAsFixed(2)} kg',
                  detail: option == 0.5 ? l.quizRecommended : l.quizPerWeek,
                  selected: (rate - option).abs() < 0.01,
                  onTap: () => onRate(option),
                ),
              ),
              if (option != 0.75) const SizedBox(width: 12),
            ],
          ],
        ),
      ],
    );
  }
}

class _RateChip extends StatelessWidget {
  const _RateChip({
    required this.accent,
    required this.label,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final Color accent;
  final String label;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 64,
      decoration: BoxDecoration(
        color: selected ? accent : QuizPalette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: selected ? accent : QuizPalette.ink),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: AppTypography.socialLabel(color: QuizPalette.ink),
              ),
              Text(
                detail,
                style: AppTypography.divider(
                  color: selected
                      ? const Color(0xCCFFFFFF)
                      : AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The beat between the last answer and the plan.
///
/// A spinner says "waiting". This says "working", because it shows the working:
/// each stage resolves to the number it actually produced — resting burn, then
/// the same figure scaled by movement, then the target after the goal is
/// applied, then the split. Those are the four steps [TargetCalculator]
/// performs, in order, with its real intermediate values.
///
/// It is still theatre — all four are arithmetic and take no time at all — but
/// theatre that is true. A number that appears instantly reads as a lookup; one
/// you watch being derived reads as a plan.
///
/// The ring and the rows live in [QuizBuildStep] so the plan builder's quiz
/// can show its own working the same way; this only decides what the lines
/// say.
class _Building extends StatelessWidget {
  const _Building({
    required this.accent,
    required this.profile,
    required this.onDone,
  });

  final Color accent;
  final UserProfile profile;
  final VoidCallback onDone;

  /// The real intermediate values, in the order they are computed.
  List<(String, String)> _stages(AppLocalizations l) {
    final p = profile;
    if (!p.canPersonaliseTargets) {
      return [
        (l.quizStageReading, ''),
        (l.quizStageBurn, ''),
        (l.quizStageTarget, ''),
        (l.quizStageMacros, ''),
      ];
    }
    final t = p.targets;
    return [
      (
        l.quizStageAtRest,
        '${TargetCalculator.basalRate(weightKg: p.weightKg!, heightCm: p.heightCm!, age: p.age!, gender: p.gender).round()} ${NutritionFormat.kcalUnit}',
      ),
      (
        l.quizStageWithMovement,
        '${TargetCalculator.maintenance(p).round()} ${NutritionFormat.kcalUnit}',
      ),
      (
        l.quizStageDailyTarget,
        '${t.calories.round()} ${NutritionFormat.kcalUnit}',
      ),
      (
        l.quizStageMacroSplit,
        '${t.protein.round()} · ${t.carbs.round()} · '
            '${NutritionFormat.grams(t.fat.roundToDouble())}',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => QuizBuildStep(
    accent: accent,
    stages: _stages(context.l10n),
    onDone: onDone,
  );
}

/// The payoff: the number the whole quiz was for.
class _Plan extends StatelessWidget {
  const _Plan({
    required this.profile,
    required this.answers,
    required this.accent,
  });

  final UserProfile profile;
  final QuizAnswers answers;
  final Color accent;

  /// The tip is chosen by the obstacle they named, and every one of them points
  /// at something the app can actually do.
  String _tip(AppLocalizations l) => switch (answers.obstacle) {
    Obstacle.snacking => l.quizTipSnacking,
    Obstacle.portions => l.quizTipPortions,
    Obstacle.eatingOut => l.quizTipEatingOut,
    Obstacle.consistency => l.quizTipConsistency,
    null => l.quizTipDefault,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final targets = profile.targets;
    final goalDate = TargetCalculator.goalDate(profile);

    return Column(
      children: [
        // The mascot turns up for the payoff and nowhere else, which is the
        // only way a mascot stays likeable.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Sparkle(size: 16),
            const SizedBox(width: 8),
            Image.asset(
              'assets/images/brand/mascot.png',
              width: 76,
              height: 76,
              filterQuality: FilterQuality.high,
            ),
            const SizedBox(width: 8),
            const Sparkle(size: 22),
          ],
        ),
        const SizedBox(height: 4),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: targets.calories),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => Text(
            NutritionFormat.calories(value),
            style: AppTypography.authTitle(
              color: QuizPalette.ink,
            ).copyWith(fontSize: 46),
          ),
        ),
        Text(
          l.quizCaloriesADay,
          style: AppTypography.body(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 16),
        // The same three colours the macro cards on Home use, so the plan and
        // the screen it hands over to are visibly the same numbers.
        Row(
          children: [
            _Macro(
              label: l.quizMacroProtein,
              grams: targets.protein,
              colour: AppColors.accentGreen,
            ),
            _Macro(
              label: l.quizMacroCarbs,
              grams: targets.carbs,
              colour: AppColors.planYellow,
            ),
            _Macro(
              label: l.quizMacroFat,
              grams: targets.fat,
              colour: AppColors.accentOrange,
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (goalDate != null)
          Text(
            l.quizOnTrack(
              profile.goalWeightKg!.toStringAsFixed(0),
              DateFormat('d MMMM y').format(goalDate),
            ),
            style: AppTypography.socialLabel(color: AppColors.inkMuted),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: QuizPalette.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: QuizPalette.ink),
          ),
          child: Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, size: 18, color: accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _tip(l),
                  style: AppTypography.socialLabel(color: QuizPalette.ink),
                  maxLines: 3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l.quizDisclaimer,
          style: AppTypography.divider(color: AppColors.inkMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro({
    required this.label,
    required this.grams,
    required this.colour,
  });

  final String label;
  final double grams;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            NutritionFormat.grams(grams),
            style: AppTypography.cardTitle(color: colour),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.socialLabel(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
