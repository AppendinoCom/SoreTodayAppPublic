import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plates/plates_calculator.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

Slot _slot({
  List<PlannedSet>? sets,
  String? restNote,
  SetInputMode inputMode = SetInputMode.numeric,
}) => Slot(
  id: 'd1.squat',
  exerciseId: 'squat',
  sets:
      sets ??
      [
        warm(),
        work('8-10'),
        work('8-10'),
        PlannedSet(
          type: SetType.drop,
          weightChange: '-25%',
          reps: RepTarget.parse('to failure'),
        ),
      ],
  restNote: restNote,
  inputMode: inputMode,
);

void main() {
  final history = lastTime([(100, 10), (100, 9)]);

  group('suggestSlot', () {
    test('gives one tip per planned set, in plan order', () {
      final slot = _slot();
      final tips = suggestSlot(
        slot: slot,
        prefs: const AppPrefs(),
        now: now,
        history: history,
      );

      expect(tips.sets, hasLength(slot.sets.length));
      expect(
        [for (final tip in tips.sets) '${tip!.type.name} ${tip.index}'],
        ['warmup 0', 'working 0', 'working 1', 'drop 0'],
      );
      expect(
        [for (final tip in tips.sets) tip!.reason],
        [
          TipReason.warmup,
          TipReason.historyIncrease,
          TipReason.aimHigher,
          TipReason.derived,
        ],
      );
      expect([for (final tip in tips.sets) tip!.weight], [60, 102.5, 100, 75]);
      expect(tips.deloadRir, isNull);
      expect(tips.breakDays, isNull);
    });

    test('finds a tip by set type and index', () {
      final tips = suggestSlot(
        slot: _slot(),
        prefs: const AppPrefs(),
        now: now,
        history: history,
      );

      expect(tips.of(SetType.working, 1)!.weight, 100);
      expect(tips.of(SetType.drop, 0)!.weight, 75);
      expect(tips.of(SetType.working, 2), isNull);
      expect(tips.of(SetType.hold, 0), isNull);
    });

    test('gives nothing when tips are switched off', () {
      final tips = suggestSlot(
        slot: _slot(),
        prefs: const AppPrefs(showProgressTips: false),
        now: now,
        history: history,
      );

      expect(tips.sets, isEmpty);
      expect(tips.of(SetType.working, 0), isNull);
    });

    test('gives nothing for a slot logged as text or as time', () {
      for (final mode in [SetInputMode.text, SetInputMode.time]) {
        final tips = suggestSlot(
          slot: _slot(inputMode: mode),
          prefs: const AppPrefs(),
          now: now,
          history: history,
        );

        expect(tips.sets, isEmpty, reason: mode.name);
      }
    });

    test('follows the lifter\'s unit', () {
      const unit = WeightUnit.lb;
      final tips = suggestSlot(
        slot: _slot(sets: [work('8-10')]),
        prefs: const AppPrefs(weightUnit: unit),
        now: now,
        history: lastTime([(unit.toKg(225), 10)]),
      );

      expect(unit.fromKg(tips.sets.single!.weight!), 230);
    });

    test('with a bar, rounds to what the lifter\'s plates load on it', () {
      const prefs = AppPrefs(plates: PlatesConfig(plates: [20, 10, 5]));
      final tips = suggestSlot(
        slot: _slot(sets: [warm(), work('8-10')]),
        prefs: prefs,
        now: now,
        history: lastTime([(60, 9)]),
        bar: BarKind.barbell,
      );

      // 60 % of 60 kg is 36: the bar with 2 x 10 kg is 40. A lighter
      // warm-up would be the bar alone.
      expect(tips.of(SetType.warmup, 0)!.weight, 40);
      expect(tips.of(SetType.working, 0)!.weight, 60);
    });

    test('a warm-up never goes under the empty bar', () {
      final tips = suggestSlot(
        slot: _slot(sets: [warm(), work('8-10')]),
        prefs: const AppPrefs(),
        now: now,
        history: lastTime([(30, 9)]),
        bar: BarKind.barbell,
      );

      expect(tips.of(SetType.warmup, 0)!.weight, 20);
    });

    test('passes on today\'s sets, the break and the kind of lift', () {
      final tips = suggestSlot(
        slot: _slot(sets: [work('8-10'), work('8-10')], restNote: '2-3 min'),
        prefs: const AppPrefs(),
        now: now,
        history: history,
        logged: [logged(0, 100, 6)],
        lastTrainedAt: now.subtract(const Duration(days: 15)),
      );

      expect(tips.breakDays, 15);
      expect(tips.isCompound, isTrue);
      expect(tips.of(SetType.working, 0)!.reason, TipReason.afterBreak);
      // Two reps short on a compound lift: two steps down.
      expect(tips.of(SetType.working, 1)!.reason, TipReason.sessionDecrease);
      expect(tips.of(SetType.working, 1)!.weight, 95);
    });

    test('an empty slot has no tips', () {
      final tips = suggestSlot(
        slot: _slot(sets: []),
        prefs: const AppPrefs(),
        now: now,
      );

      expect(tips.sets, isEmpty);
    });
  });

  group('isCompoundSlot', () {
    bool compound(String? restNote, {int? restSeconds}) => isCompoundSlot(
      _slot(
        sets: [
          warm(),
          PlannedSet(restSeconds: restSeconds),
        ],
        restNote: restNote,
      ),
    );

    test('a rest of two minutes or more is a compound lift', () {
      expect(compound('2-3 min'), isTrue);
      expect(compound('3-5 min'), isTrue);
      expect(compound('3 min'), isTrue);
      expect(compound('1-2 min'), isFalse);
      expect(compound('1-3 min'), isFalse);
    });

    test('half a minute is not five (the old app read "0.5-1 min" as a '
        'compound lift)', () {
      expect(compound('0.5-1 min'), isFalse);
    });

    test('a rest worded in seconds is read in seconds', () {
      expect(compound('90 sec'), isFalse);
      expect(compound('120 s'), isTrue);
      expect(compound('180 seconds'), isTrue);
    });

    test('without a readable rest text the first working set decides', () {
      expect(compound(null, restSeconds: 180), isTrue);
      expect(compound('N/A', restSeconds: 120), isTrue);
      expect(compound(null, restSeconds: 90), isFalse);
      expect(compound(null), isFalse);
    });
  });
}
