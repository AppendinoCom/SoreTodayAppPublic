import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/day_estimate.dart';
import 'package:soretoday/domain/plan/set_runs.dart';

const _warmup = PlannedSet(
  type: SetType.warmup,
  reps: RepTarget.range(8, 10),
  restSeconds: 15,
);
const _heavy = PlannedSet(
  reps: RepTarget.range(6, 8),
  rir: 1,
  restSeconds: 180,
);
const _toFailure = PlannedSet(
  reps: RepTarget.range(6, 8),
  rir: 0,
  restSeconds: 180,
);
const _drop = PlannedSet(type: SetType.drop, weightChange: '-25%');

const _squat = Slot(
  id: 'd1.squat',
  exerciseId: 'squat',
  sets: [_warmup, _warmup, _heavy, _heavy, _toFailure, _drop, _drop],
);

void main() {
  group('estimateDayMinutes', () {
    test('a rest day takes no time', () {
      expect(estimateDayMinutes(const Routine(id: 'd', name: 'Rest')), 0);
    });

    test('adds up sets, rests and setup, rounded to five minutes', () {
      // Setup 60 + warm-ups 2 × (30 + 15) + working 3 × (45 + 180)
      // + drops 2 × (30 + 10) = 905 s, a quarter of an hour.
      const day = Routine(id: 'd', name: 'Legs', slots: [_squat]);
      expect(estimateDayMinutes(day), 15);
    });

    test('uses usual rests where the plan gives none', () {
      // Setup 60 + 4 × (45 + 120) = 720 s.
      const day = Routine(
        id: 'd',
        name: 'Arms',
        slots: [
          Slot(
            id: 'd.curl',
            exerciseId: 'curl',
            sets: [PlannedSet(), PlannedSet(), PlannedSet(), PlannedSet()],
          ),
        ],
      );
      expect(estimateDayMinutes(day), 10);
    });

    test('a hold lasts as long as it says', () {
      const hold = Slot(
        id: 'd.hang',
        exerciseId: 'hang',
        sets: [PlannedSet(type: SetType.hold, holdSeconds: 540)],
      );
      expect(
        estimateDayMinutes(const Routine(id: 'd', name: 'D', slots: [hold])),
        10,
      );
    });

    test('never promises less than five minutes', () {
      const day = Routine(
        id: 'd',
        name: 'Quick',
        slots: [
          Slot(
            id: 'd.plank',
            exerciseId: 'plank',
            sets: [PlannedSet(restSeconds: 0)],
          ),
        ],
      );
      expect(estimateDayMinutes(day), 5);
    });
  });

  test('work sets are everything but warm-ups', () {
    expect(
      countWorkSets(const Routine(id: 'd', name: 'Legs', slots: [_squat])),
      5,
    );
  });

  group('SlotPlan', () {
    test('folds identical neighbours and keeps the kinds apart', () {
      final plan = SlotPlan.of(_squat);
      expect([for (final run in plan.warmups) run.count], [2]);
      expect(
        [for (final run in plan.working) (run.count, run.set.rir)],
        [(2, 1), (1, 0)],
      );
      expect(
        [for (final run in plan.extensions) (run.count, run.set.type)],
        [(2, SetType.drop)],
      );
    });

    test('equal sets apart from each other stay apart', () {
      final runs = groupSetRuns(const [_heavy, _toFailure, _heavy]);
      expect([for (final run in runs) run.count], [1, 1, 1]);
    });
  });
}
