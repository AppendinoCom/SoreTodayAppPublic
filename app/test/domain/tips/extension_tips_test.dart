import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/tips/extension_tips.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

PlannedSet _drop([String? change = '-25%', String reps = 'to failure']) =>
    PlannedSet(
      type: SetType.drop,
      weightChange: change,
      reps: RepTarget.parse(reps),
    );

void main() {
  group('drop sets', () {
    test('take the planned share off the set before: two drops of -25 % '
        'are 75 % and 56 % (the old app ignored the plan and used 75 and '
        '50 %)', () {
      final tips = tipsFor(
        [work('8-10'), _drop(), _drop()],
        today: [logged(0, 100, 9)],
      );
      final first = tips.of(SetType.drop, 0)!;
      final second = tips.of(SetType.drop, 1)!;

      expect(first.reason, TipReason.derived);
      expect(first.weight, 75);
      expect(first.factor, 0.75);
      expect(first.baseWeight, 100);
      expect(first.change, -25);
      // 56.25 kg, rounded to the step.
      expect(second.weight, 57.5);
      expect(second.factor, 0.5625);
    });

    test('-50 % halves the weight', () {
      final tips = tipsFor(
        [work('8-10'), _drop('-50%', '10-12')],
        today: [logged(0, 80, 9)],
      );
      final tip = tips.of(SetType.drop, 0)!;

      expect(tip.weight, 40);
      expect((tip.repsMin, tip.repsMax), (10, 12));
    });

    test('follow the last working set', () {
      final tips = tipsFor(
        [work('8-10'), work('8-10'), _drop()],
        today: [logged(0, 100, 9), logged(1, 90, 8)],
      );

      expect(tips.of(SetType.drop, 0)!.weight, 67.5);
    });

    test('before the working set is logged they follow its tip', () {
      final tips = tipsFor([
        work('8-10'),
        _drop(),
      ], history: lastTime([(100, 10)]));

      // The working set is suggested at 102.5 kg.
      expect(tips.of(SetType.drop, 0)!.weight, 77.5);
      expect(tips.of(SetType.drop, 0)!.baseWeight, 102.5);
    });

    test('nothing to follow, no tip', () {
      final tips = tipsFor([work('8-10'), _drop()]);

      expect(tips.sets, [null, null]);
    });

    test('a drop logged at another weight is what the next drop starts '
        'from', () {
      final tips = tipsFor(
        [work('8-10'), _drop(), _drop()],
        today: [
          logged(0, 100, 9),
          logged(0, 70, 8, type: SetType.drop),
        ],
      );

      expect(tips.of(SetType.drop, 1)!.weight, 52.5);
    });

    test('without a planned change each drop takes off a quarter of the '
        'working weight', () {
      final tips = tipsFor(
        [work('8-10'), _drop(null), _drop(null)],
        today: [logged(0, 100, 9)],
      );

      expect(tips.of(SetType.drop, 0)!.weight, 75);
      expect(tips.of(SetType.drop, 1)!.weight, 50);
    });

    test('go to failure unless the plan says otherwise', () {
      final tips = tipsFor(
        [
          work('8-10'),
          _drop(),
          const PlannedSet(type: SetType.drop, weightChange: '-25%', rir: 1),
        ],
        today: [logged(0, 100, 9)],
      );

      expect(tips.of(SetType.drop, 0)!.rir, 0);
      expect(tips.of(SetType.drop, 0)!.repsMin, isNull);
      expect(tips.of(SetType.drop, 1)!.rir, 1);
    });
  });

  group('other set extensions', () {
    test('partials, holds and myo-reps keep the working weight', () {
      final tips = tipsFor(
        [
          work('8-10'),
          const PlannedSet(type: SetType.partial, rom: 'partial-stretched'),
          const PlannedSet(type: SetType.hold, holdSeconds: 30),
          const PlannedSet(type: SetType.myoRep, allowExtraSets: true),
          const PlannedSet(type: SetType.extension),
        ],
        today: [logged(0, 60, 9)],
      );

      for (final type in [
        SetType.partial,
        SetType.hold,
        SetType.myoRep,
        SetType.extension,
      ]) {
        expect(tips.of(type, 0)!.weight, 60, reason: type.name);
        expect(tips.of(type, 0)!.factor, 1);
      }
    });

    test('are numbered within their own kind', () {
      final tips = tipsFor(
        [
          work('8-10'),
          _drop(),
          const PlannedSet(type: SetType.partial),
          _drop(),
        ],
        today: [logged(0, 100, 9)],
      );

      // The working set itself has no history, so no tip.
      expect(
        [
          for (final tip in tips.sets)
            tip == null ? 'none' : '${tip.type.name} ${tip.index}',
        ],
        ['none', 'drop 0', 'partial 0', 'drop 1'],
      );
      // The partials stay at the first drop's 75 kg; the second drop
      // takes a quarter off that.
      expect(tips.sets[2]!.weight, 75);
      expect(tips.sets[3]!.weight, 57.5);
    });

    test('a slot without working sets has nothing to derive from', () {
      final tips = tipsFor([_drop()], today: [logged(0, 100, 9)]);

      expect(tips.sets, [null]);
    });
  });

  group('applyWeightChange', () {
    test('a share', () {
      expect(applyWeightChange('-25%', 100), 75);
      expect(applyWeightChange('-12.5 %', 80), 70);
      expect(applyWeightChange('+10%', 50), closeTo(55, 1e-9));
      expect(applyWeightChange('-12,5%', 80), 70);
    });

    test('an amount in kilograms or pounds', () {
      expect(applyWeightChange('-5kg', 100), 95);
      expect(applyWeightChange('-5', 100), 95);
      expect(applyWeightChange('+2.5 kg', 100), 102.5);
      expect(applyWeightChange('-10lb', 100), closeTo(95.464, 0.001));
      expect(applyWeightChange('-10 lbs', 100), closeTo(95.464, 0.001));
    });

    test('anything else is not a change', () {
      expect(applyWeightChange('lighter', 100), isNull);
      expect(applyWeightChange('25', 100), isNull);
      expect(applyWeightChange('', 100), isNull);
    });

    test('a change the tips cannot read falls back to the default drop', () {
      final tips = tipsFor(
        [work('8-10'), _drop('lighter')],
        today: [logged(0, 100, 9)],
      );

      expect(tips.of(SetType.drop, 0)!.weight, 75);
    });
  });
}
