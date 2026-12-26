import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/gym_loads.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/progression/next_step.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_of.dart';
import 'package:soretoday/domain/progression/rule_step.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_grid.dart';

import '../../support/shared_sheets.dart';
import '../../support/shared_tips.dart';

ProgressionRule _ruleInForce(Json json) => ruleOf(
  Slot.fromJson({
    'id': 'a',
    'exercise': 'x',
    'progression': ?json['own'],
    'input': ?json['input'],
  }),
  routine: ProgressionRule.fromJson(json['routine']),
);

RuleStep? _nextStep(Json json) {
  final weights = json['weights'] as List<Object?>?;
  return nextRuleStep(
    rule: ProgressionRule.fromJson(json['rule'])!,
    working: [
      for (final reps in json['plan']! as List<Object?>)
        PlannedSet(reps: reps == null ? null : RepTarget.parse(reps as String)),
    ],
    history: sharedHistory(json).of('x'),
    grid: WeightGrid(
      WeightUnit.values.byName(json['unit'] as String? ?? 'kg'),
      steps: weights == null ? null : ListedWeights(weights.cast<num>()),
    ),
  );
}

/// The cases the API reads too
/// (`api/src/testing/rule-steps.shared.test.ts`).
void main() {
  final shared = sharedFixture('rule-steps');

  group('the rule in force', () {
    for (final json in casesOf(shared, 'choices')) {
      test(json['name']! as String, () {
        expect(_ruleInForce(json).jsonName, json['expected']);
      });
    }
  });

  group('the next step', () {
    for (final json in casesOf(shared, 'steps')) {
      test(json['name']! as String, () {
        final step = _nextStep(json);
        expect(step == null ? null : writtenStep(step), json['expected']);
        expect(step?.repsMax, step?.repsMin);
      });
    }
  });
}
