import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_of.dart';

Slot _slot({ProgressionRule? rule, SetInputMode mode = SetInputMode.numeric}) =>
    Slot(id: 's1', exerciseId: 'squat', progression: rule, inputMode: mode);

void main() {
  group('in the documents', () {
    test('an old routine and slot without a rule read as none', () {
      final routine = Routine.fromJson({
        'id': 'r1',
        'name': 'Legs',
        'slots': [
          {'id': 's1', 'exercise': 'squat'},
        ],
      });

      expect(routine.progression, isNull);
      expect(routine.slots.single.progression, isNull);
      expect(ruleOf(routine.slots.single), ProgressionRule.none);
    });

    test('a routine and an overriding slot keep their rules', () {
      final routine = Routine(
        id: 'r1',
        name: 'Legs',
        progression: ProgressionRule.greyskull,
        slots: [_slot(rule: ProgressionRule.none)],
      );
      final json = routine.toJson();

      expect(json['progression'], 'greyskull');
      final read = Routine.fromJson(json);
      expect(read.progression, ProgressionRule.greyskull);
      expect(read.slots.single.progression, ProgressionRule.none);
    });

    test('no rule on a routine is not written; a rule name not known reads as '
        'none', () {
      expect(
        const Routine(
          id: 'r1',
          name: 'Legs',
          progression: ProgressionRule.none,
        ).toJson().containsKey('progression'),
        isFalse,
      );
      expect(ProgressionRule.fromJson('wave'), ProgressionRule.none);
      expect(
        ProgressionRule.fromJson('double'),
        ProgressionRule.doubleProgression,
      );
    });
  });

  group('ruleOf', () {
    test('the slot\'s own rule wins over the routine\'s', () {
      expect(
        ruleOf(
          _slot(rule: ProgressionRule.none),
          routine: ProgressionRule.linear,
        ),
        ProgressionRule.none,
      );
      expect(
        ruleOf(_slot(), routine: ProgressionRule.linear),
        ProgressionRule.linear,
      );
    });

    test('a timed exercise adds time under any rule; text follows none', () {
      expect(
        ruleOf(_slot(mode: SetInputMode.time), routine: ProgressionRule.linear),
        ProgressionRule.time,
      );
      expect(
        ruleOf(_slot(mode: SetInputMode.text), routine: ProgressionRule.linear),
        ProgressionRule.none,
      );
      expect(
        ruleOf(_slot(rule: ProgressionRule.time)),
        ProgressionRule.none,
        reason: 'a weight exercise does not add time',
      );
    });

    test('the choices fit how the exercise is logged', () {
      expect(rulesForMode(SetInputMode.time), [
        ProgressionRule.none,
        ProgressionRule.time,
      ]);
      expect(rulesForMode(SetInputMode.text), [ProgressionRule.none]);
      expect(rulesForMode(SetInputMode.numeric), ProgressionRule.forRoutine);
    });
  });

  test('withRule sets and takes away an exercise\'s own rule', () {
    final own = withRule(_slot(), ProgressionRule.greyskull);
    expect(own.progression, ProgressionRule.greyskull);
    expect(withRule(own, null).progression, isNull);
    expect(
      inheritedRuleOf(own, routine: ProgressionRule.linear),
      ProgressionRule.linear,
    );
  });
}
