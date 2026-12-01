import 'dart:io';

import 'package:carbsai/core/models/models.dart';
import 'package:carbsai/core/nutrition/plan_purpose.dart';
import 'package:carbsai/core/nutrition/target_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

UserProfile profileOf({required int age, WeightGoal goal = WeightGoal.lose}) {
  final now = DateTime.now();
  return UserProfile(
    id: 'u1',
    name: 'Test',
    email: 't@example.com',
    dateOfBirth: DateTime(now.year - age, 1, 1),
    gender: Gender.female,
    heightCm: 165,
    weightKg: 70,
    activityLevel: ActivityLevel.moderate,
    goal: goal,
    weeklyRateKg: 0.5,
    goalWeightKg: 60,
  );
}

/// Under 18, the app counts food and does not set a weight-loss number.
void main() {
  test('a 16-year-old asking to lose weight gets maintenance', () {
    final teen = profileOf(age: 16);
    final asMaintain = profileOf(age: 16, goal: WeightGoal.maintain);
    expect(TargetCalculator.isMinor(teen), isTrue);
    expect(
      TargetCalculator.forProfile(teen).calories,
      TargetCalculator.forProfile(asMaintain).calories,
    );
  });

  test('so does gaining — no surplus either', () {
    expect(
      TargetCalculator.forProfile(
        profileOf(age: 15, goal: WeightGoal.gain),
      ).calories,
      TargetCalculator.forProfile(
        profileOf(age: 15, goal: WeightGoal.maintain),
      ).calories,
    );
  });

  test('an 18-year-old is an adult and gets the deficit they asked for', () {
    final adult = profileOf(age: 18);
    expect(TargetCalculator.isMinor(adult), isFalse);
    expect(
      TargetCalculator.forProfile(adult).calories,
      lessThan(
        TargetCalculator.forProfile(
          profileOf(age: 18, goal: WeightGoal.maintain),
        ).calories,
      ),
    );
  });

  test('no goal date for a minor', () {
    expect(TargetCalculator.goalDate(profileOf(age: 16)), isNull);
    expect(TargetCalculator.goalDate(profileOf(age: 30)), isNotNull);
  });

  test('the plan does not claim weight loss for a minor', () {
    expect(PlanPurpose.of(profileOf(age: 16)), PlanPurpose.maintenance);
    expect(PlanPurpose.of(profileOf(age: 30)), PlanPurpose.loss);
  });

  test('the Worker uses the same age and the same rule', () {
    final planner = File('workers/src/planner.ts').readAsStringSync();
    expect(
      planner,
      contains('export const ADULT_AGE = ${TargetCalculator.adultAge};'),
    );
    expect(planner, contains('isMinor(age) ? "maintain" : goal'));
    expect(planner, contains('minor ? "maintain" : member(GOALS'));
  });
}
