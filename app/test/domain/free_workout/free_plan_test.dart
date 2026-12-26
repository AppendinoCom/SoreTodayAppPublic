import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/free_workout/free_plan.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet/effort.dart';

final _at = DateTime.utc(2026, 12, 5, 9);

LoggedSet _logged(int index, {SetType type = SetType.working}) =>
    LoggedSet(type: type, index: index, loggedAt: _at, weight: 50, reps: 8);

PreviousPerformance _lastTime(int working, {int warmups = 0}) =>
    PreviousPerformance(
      at: _at,
      sets: [
        for (var i = 0; i < warmups; i++) _logged(i, type: SetType.warmup),
        for (var i = 0; i < working; i++) _logged(i),
      ],
    );

const _plan = Routine(
  id: 'w',
  name: 'Upper',
  slots: [
    Slot(
      id: 's1',
      exerciseId: 'press',
      sets: [
        PlannedSet(type: SetType.warmup),
        PlannedSet(),
        PlannedSet(),
        PlannedSet(type: SetType.drop),
      ],
    ),
    Slot(id: 's2', exerciseId: 'row', sets: [PlannedSet()]),
  ],
);

Map<SetType, int> _counts(Routine plan, String slotId) {
  final counts = <SetType, int>{};
  for (final set in plan.slots.firstWhere((s) => s.id == slotId).sets) {
    counts.update(set.type, (n) => n + 1, ifAbsent: () => 1);
  }
  return counts;
}

void main() {
  test('a free workout without a plan trains by an empty one', () {
    final empty = Workout(id: 'w1', startedAt: _at, name: 'Evening');
    expect(freePlanOf(empty).slots, isEmpty);
    expect(freePlanOf(empty).name, 'Evening');
    expect(freePlanOf(Workout(id: 'w2', startedAt: _at, plan: _plan)), _plan);
  });

  test('an added exercise starts with the sets done last time', () {
    expect(addedSetCount(null), 3);
    expect(addedSetCount(_lastTime(0, warmups: 2)), 3);
    expect(addedSetCount(_lastTime(4, warmups: 1)), 4);
    expect(addedSetCount(_lastTime(12)), 8);
  });

  test('an added exercise asks for no effort and no reps', () {
    final slot = addedSlot(id: 's', exerciseId: 'curl', previous: _lastTime(2));
    expect(slot.sets, hasLength(2));
    for (final set in slot.sets) {
      expect(set.type, SetType.working);
      expect(set.rir, isNull);
      expect(set.reps, isNull);
    }
    expect(tracksRir(slot.sets), isFalse);
  });

  test('a set is added to its own kind', () {
    final working = withAddedSet(_plan, 's1', SetType.working);
    expect(_counts(working, 's1'), {
      SetType.warmup: 1,
      SetType.working: 3,
      SetType.drop: 1,
    });
    // Warm-ups stay first, extensions last.
    expect(
      [for (final set in working.slots.first.sets) set.type],
      [
        SetType.warmup,
        SetType.working,
        SetType.working,
        SetType.working,
        SetType.drop,
      ],
    );
    expect(_counts(withAddedSet(_plan, 's1', SetType.warmup), 's1'), {
      SetType.warmup: 2,
      SetType.working: 2,
      SetType.drop: 1,
    });
    expect(_counts(withAddedSet(_plan, 's1', SetType.drop), 's1'), {
      SetType.warmup: 1,
      SetType.working: 2,
      SetType.drop: 2,
    });
    expect(withAddedSet(_plan, 'nope', SetType.working), _plan);
  });

  test('the last set of a kind is taken away', () {
    expect(_counts(withoutLastSet(_plan, 's1', SetType.working), 's1'), {
      SetType.warmup: 1,
      SetType.working: 1,
      SetType.drop: 1,
    });
    expect(_counts(withoutLastSet(_plan, 's1', SetType.warmup), 's1'), {
      SetType.working: 2,
      SetType.drop: 1,
    });
    expect(_counts(withoutLastSet(_plan, 's1', SetType.drop), 's1'), {
      SetType.warmup: 1,
      SetType.working: 2,
    });
    // There is no hold to take away.
    expect(withoutLastSet(_plan, 's1', SetType.hold), _plan);
    // The other slot is left alone.
    expect(
      withoutLastSet(_plan, 's1', SetType.working).slots.last,
      _plan.slots.last,
    );
  });

  group('the routine a workout amounts to', () {
    var next = 0;
    String newId() => 'new-${++next}';
    setUp(() => next = 0);

    test('keeps the plan and the exercise really done in a slot', () {
      final workout = Workout(
        id: 'w',
        startedAt: _at,
        plan: _plan,
        exercises: [
          WorkoutExercise(
            exerciseId: 'press',
            slotId: 's1',
            sets: [_logged(0)],
          ),
          // Swapped in during the workout.
          WorkoutExercise(exerciseId: 'dip', slotId: 's1', sets: [_logged(0)]),
        ],
      );
      final routine = routineOfWorkout(
        workout,
        id: 'r',
        name: ' Push day ',
        newSlotId: newId,
      );

      expect(routine.id, 'r');
      expect(routine.name, 'Push day');
      expect(
        [for (final slot in routine.slots) slot.exerciseId],
        ['dip', 'row'],
      );
      expect(routine.slots.first.id, 's1');
      expect(routine.slots.first.sets, hasLength(4));
    });

    test('takes in what was trained outside the plan', () {
      final workout = Workout(
        id: 'w',
        startedAt: _at,
        exercises: [
          WorkoutExercise(
            exerciseId: 'curl',
            sets: [
              _logged(0, type: SetType.warmup),
              _logged(0),
              _logged(1),
            ],
          ),
          // Added and never trained: not part of what was done.
          const WorkoutExercise(exerciseId: 'plank'),
        ],
      );
      final routine = routineOfWorkout(
        workout,
        id: 'r',
        name: 'Arms',
        newSlotId: newId,
      );

      expect(routine.slots.single.id, 'new-1');
      expect(routine.slots.single.exerciseId, 'curl');
      expect(
        [for (final set in routine.slots.single.sets) set.type],
        [SetType.warmup, SetType.working, SetType.working],
      );
      expect(tracksRir(routine.slots.single.sets), isFalse);
    });
  });

  test('two routines differ by exercises, their order and set counts', () {
    expect(hasOtherShape(_plan, _plan), isFalse);
    expect(
      hasOtherShape(_plan, withAddedSet(_plan, 's2', SetType.working)),
      isTrue,
    );
    expect(
      hasOtherShape(
        _plan,
        Routine(id: 'w', name: 'Upper', slots: _plan.slots.reversed.toList()),
      ),
      isTrue,
    );
    expect(
      hasOtherShape(
        _plan,
        Routine(id: 'w', name: 'Upper', slots: [_plan.slots.first]),
      ),
      isTrue,
    );
    // Another name or another rep target is still the same shape.
    final renamed = Routine(
      id: 'x',
      name: 'Other',
      slots: [
        _plan.slots.first,
        const Slot(
          id: 's9',
          exerciseId: 'row',
          sets: [PlannedSet(restSeconds: 90)],
        ),
      ],
    );
    expect(hasOtherShape(_plan, renamed), isFalse);
  });
}
