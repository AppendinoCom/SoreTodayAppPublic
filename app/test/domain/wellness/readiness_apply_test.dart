import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/readiness_apply.dart';
import 'package:soretoday/domain/wellness/readiness_offer.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import 'readiness_plan_fixtures.dart';

const _warmUp = PlannedSet(type: SetType.warmup);

Slot _lift(String id, int sets, {int? rir}) => Slot(
  id: id,
  exerciseId: id,
  sets: [
    _warmUp,
    for (var i = 0; i < sets; i++) PlannedSet(rir: rir),
  ],
);

const _run = Slot(
  id: 'run',
  exerciseId: 'run',
  inputMode: SetInputMode.distance,
  sets: [PlannedSet(), PlannedSet(), PlannedSet()],
);

Routine get _day => Routine(
  id: 'd',
  name: 'Lower',
  slots: [_lift('squat', 4, rir: 2), _lift('curl', 2, rir: 1), _run],
);

List<num?> _rir(Slot slot) => [
  for (final set in slot.sets)
    if (set.type == SetType.working) set.rir,
];

/// What applying the day's level does to a started workout and what
/// *Undo* puts back (READINESS_PLAN.md §11.3, §11.8, §11.13 slice 3).
void main() {
  group('applying a level', () {
    test('hold: the mark alone, no set changes', () {
      final applied = applyReadiness(
        level: ReadinessEase.hold,
        day: _day,
        free: false,
        band: ReadinessBand.moderate,
        score: 43,
      );
      expect(applied.mark.level, ReadinessEase.hold);
      expect(applied.mark.score, 43);
      expect(applied.mark.removed, isEmpty);
      expect(applied.removals, isEmpty);
      expect(applied.patches, isNull);
      expect(applied.plan, isNull);
    });

    test('lighter on a program day: one set fewer from three, RIR + 1 '
        'as patches, and the mark records both', () {
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: _day,
        free: false,
        score: 33,
      );
      expect(applied.removals.keys, ['squat']);
      expect(applied.removals['squat']!.removed, [3]);
      expect(applied.mark.removed, {
        'squat': [3],
      });
      expect(applied.mark.patched, ['squat', 'curl']);
      expect(applied.patches!.keys, containsAll(['squat', 'curl']));
      expect(applied.plan, isNull);
    });

    test('lighter on a free workout: RIR + 1 in the plan it carries', () {
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: _day,
        free: true,
      );
      expect(applied.patches, isNull);
      final plan = applied.plan!;
      expect(_rir(plan.slots[0]), [3, 3, 3, 3]);
      expect(_rir(plan.slots[1]), [2, 2]);
      expect(applied.mark.removed, {
        'squat': [3],
      });
    });

    test('cardio sets are never cut, and plain ones without a time stay', () {
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: _day,
        free: true,
      );
      expect(applied.removals.containsKey('run'), isFalse);
      expect(identical(applied.plan!.slots[2], _run), isTrue);
      expect(applied.mark.patched, isNot(contains('run')));
    });

    test('a day without RIR targets: no patches, no plan', () {
      final day = Routine(id: 'd', name: 'D', slots: [_lift('press', 3)]);
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: day,
        free: false,
      );
      expect(applied.patches, isNull);
      expect(applied.mark.patched, isEmpty);
      expect(applied.mark.removed, {
        'press': [2],
      });
    });

    test('hasLift: a cardio-only day has none', () {
      expect(hasLift(_day), isTrue);
      expect(
        hasLift(const Routine(id: 'c', name: 'C', slots: [_run])),
        isFalse,
      );
    });
  });

  group('Undo after the start', () {
    test('a program day: the patches go back to what the lifter had', () {
      final lifter = {
        'curl': <String, Object?>{'note': 'slow'},
      };
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: _day,
        free: false,
        patches: lifter,
      );
      final undone = undoneRir(
        mark: applied.mark,
        day: _day,
        free: false,
        patches: applied.patches!,
      );
      expect(undone.patches, {
        'curl': {'note': 'slow'},
      });
    });

    test('a free workout: the plan gets its RIR back', () {
      final applied = applyReadiness(
        level: ReadinessEase.lighter,
        day: _day,
        free: true,
      );
      final undone = undoneRir(
        mark: applied.mark,
        day: applied.plan!,
        free: true,
      );
      expect(_rir(undone.plan!.slots[0]), [2, 2, 2, 2]);
      expect(_rir(undone.plan!.slots[1]), [1, 1]);
    });

    test('nothing patched: nothing to put back', () {
      const mark = WorkoutReadiness(level: ReadinessEase.hold);
      final undone = undoneRir(mark: mark, day: _day, free: false);
      expect(undone.patches, isNull);
      expect(undone.plan, isNull);
    });

    test('removed sets: ours come back, the lifter\'s stay', () {
      expect(removedWith([1], [3]), [1, 3]);
      expect(removedWith([3], [3]), [3]);
      expect(removedAfterUndo([1, 3], [3]), [1]);
      expect(removedAfterUndo([3], [3]), isEmpty);
      expect(
        withWorkingRemoved({
          SetType.working: [3],
        }, const []),
        isEmpty,
      );
    });
  });

  group('applying on its own', () {
    const auto = ReadinessPlanSettings(adjusts: true, applyOnItsOwn: true);
    const asks = ReadinessPlanSettings(adjusts: true);
    final low = fromWatch(hrvMs: 30, bpm: 70, sleep: 30);
    final hold = fromWatch(hrvMs: 44, bpm: 58, sleep: 50);

    ReadinessChoice? choice(
      Readiness? readiness, {
      ReadinessPlanSettings settings = auto,
      bool lifting = true,
      bool cardio = false,
      ReadinessBand? yesterday,
    }) => choiceOnItsOwn(
      readiness: readiness,
      yesterday: yesterday,
      settings: settings,
      lifting: lifting,
      cardio: cardio,
    );

    test('full confidence and On its own: Low goes lighter', () {
      expect(low.band, ReadinessBand.low);
      expect(choice(low), ReadinessChoice.lighter);
    });

    test('the hold zone keeps the weights', () {
      expect(inHoldZone(hold), isTrue);
      expect(choice(hold), ReadinessChoice.hold);
    });

    test('Low two days running goes lighter, never Rest today', () {
      expect(
        choice(low, yesterday: ReadinessBand.low),
        ReadinessChoice.lighter,
      );
    });

    test('nothing when the day asks, from the check-in alone, '
        'or without a lift', () {
      expect(choice(low, settings: asks), isNull);
      expect(choice(lowDay), isNull);
      expect(choice(low, lifting: false), isNull);
      expect(choice(null), isNull);
      expect(choice(fromWatch(sleep: 90)), isNull);
    });

    test('a cardio-only workout: Low makes it easier under the same '
        'conditions; the hold zone has nothing to hold', () {
      expect(
        choice(low, lifting: false, cardio: true),
        ReadinessChoice.lighter,
      );
      expect(choice(hold, lifting: false, cardio: true), isNull);
      expect(choice(low, lifting: false, cardio: true, settings: asks), isNull);
      expect(choice(lowDay, lifting: false, cardio: true), isNull);
    });
  });
}
