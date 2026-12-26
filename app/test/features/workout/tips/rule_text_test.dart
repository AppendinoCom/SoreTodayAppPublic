import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_step.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/tip.dart';
import 'package:soretoday/features/workout/tips/tip_text.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));

SetTip _tip(
  RuleStep step, {
  double? weight,
  int? repsMin = 8,
  int? repsMax = 8,
  int? seconds,
  bool orMore = false,
}) => SetTip(
  type: SetType.working,
  index: 0,
  reason: TipReason.rule,
  weight: weight ?? step.weight,
  repsMin: repsMin,
  repsMax: repsMax,
  baseWeight: step.baseWeight,
  seconds: seconds,
  orMore: orMore,
  rule: step,
);

RuleStep _step(
  RuleOutcome outcome, {
  ProgressionRule rule = ProgressionRule.linear,
  double? weight = 62.5,
  double? baseWeight = 60,
  int? reached = 8,
  int misses = 0,
  int? missLimit = 3,
  int? seconds,
  int? baseSeconds,
  int? repsMin,
}) => RuleStep(
  rule: rule,
  outcome: outcome,
  weight: weight,
  baseWeight: baseWeight,
  reached: reached,
  misses: misses,
  missLimit: missLimit,
  seconds: seconds,
  baseSeconds: baseSeconds,
  repsMin: repsMin,
  repsMax: repsMin,
);

void main() {
  String reason(AppLocalizations l10n, RuleStep step, [WeightUnit? unit]) =>
      tipReason(l10n, _tip(step), unit: unit ?? WeightUnit.kg);

  test('the step and why', () {
    final up = _step(RuleOutcome.up);
    expect(reason(_en, up), '+2.5 kg: all sets hit 8');

    final doubleUp = _step(
      RuleOutcome.doubleUp,
      rule: ProgressionRule.greyskull,
      weight: 65,
      reached: 12,
    );
    expect(reason(_en, doubleUp), '+5 kg: last set 12 reps');
  });

  test('a step in pounds is counted in pounds', () {
    final up = _step(
      RuleOutcome.up,
      weight: WeightUnit.lb.toKg(140),
      baseWeight: WeightUnit.lb.toKg(135),
      reached: 5,
    );
    expect(reason(_en, up, WeightUnit.lb), '+5 lb: all sets hit 5');
  });

  test('misses and resets', () {
    final hold = _step(RuleOutcome.hold, weight: 60, misses: 1);
    expect(reason(_en, hold), 'missed reps, again (1 of 3)');

    final greyskull = _step(
      RuleOutcome.reset,
      rule: ProgressionRule.greyskull,
      weight: 54,
      misses: 1,
      missLimit: 1,
    );
    expect(reason(_en, greyskull), 'reset −10 %: missed reps');

    final linear = _step(RuleOutcome.reset, weight: 54, misses: 3);
    expect(reason(_en, linear), 'reset −10 %: 3 misses in a row');
  });

  test('climbing a range, reps without a weight, time', () {
    expect(
      reason(_en, _step(RuleOutcome.climb, weight: 60)),
      'same weight, one more rep',
    );
    final reps = _step(RuleOutcome.repsUp, weight: null, baseWeight: null);
    expect(reason(_en, reps), '+1 rep: all sets hit 8');

    final time = _step(
      RuleOutcome.timeUp,
      weight: null,
      baseWeight: null,
      seconds: 35,
      baseSeconds: 30,
    );
    expect(reason(_en, time), '+5 s: held every set');
  });

  test('what a rule tip says to do', () {
    final up = _step(RuleOutcome.up);
    expect(tipTarget(_en, _tip(up), WeightUnit.kg), '62.5 kg × 8');
    expect(
      tipTarget(
        _en,
        _tip(up, repsMin: 5, repsMax: 5, orMore: true),
        WeightUnit.kg,
      ),
      '62.5 kg × 5+',
    );
    final reps = _step(RuleOutcome.repsUp, weight: null, baseWeight: null);
    expect(
      tipTarget(_en, _tip(reps, repsMin: 9, repsMax: 9), WeightUnit.kg),
      '9 reps',
    );
    final time = _step(RuleOutcome.timeUp, weight: null, seconds: 35);
    expect(tipTarget(_en, _tip(time, seconds: 35), WeightUnit.kg), '35 s');
  });
}
