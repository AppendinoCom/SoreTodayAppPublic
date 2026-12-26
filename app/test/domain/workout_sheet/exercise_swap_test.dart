import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/exercise_swap.dart';

final _at = DateTime.utc(2026, 12, 25, 9);

const _slot = Slot(
  id: 's',
  exerciseId: 'machine',
  sets: [
    PlannedSet(type: SetType.warmup),
    PlannedSet(type: SetType.working),
    PlannedSet(type: SetType.working),
    PlannedSet(type: SetType.working),
  ],
);

/// Bench press as a program plans it.
final _press = Slot(
  id: 's',
  exerciseId: 'press',
  techniqueId: 'drop',
  sets: [
    const PlannedSet(type: SetType.warmup, restSeconds: 30),
    PlannedSet(reps: RepTarget.parse('6-8'), rir: 1, restSeconds: 150),
    PlannedSet(reps: RepTarget.parse('8-10'), rir: 0, restSeconds: 120),
    const PlannedSet(type: SetType.drop, weightChange: '-25%'),
  ],
);

Exercise _own([SetInputMode? measured]) =>
    Exercise(id: 'own.1', name: 'Mine', isCustom: true, inputMode: measured);

LoggedSet _set(int index, [SetType type = SetType.working]) =>
    LoggedSet(type: type, index: index, loggedAt: _at, weight: 40, reps: 10);

Workout _workout(List<WorkoutExercise> exercises) =>
    Workout(id: 'w', startedAt: _at, exercises: exercises);

WorkoutExercise _row(
  String id,
  List<LoggedSet> sets, {
  Map<SetType, List<int>> removed = const {},
  String slotId = 's',
}) => WorkoutExercise(
  exerciseId: id,
  slotId: slotId,
  sets: sets,
  removedSets: removed,
);

final _asDb = applySlotPatch(_slot, swapExercisePatch('db'));

Map<SetType, List<int>> _doneBefore(
  List<WorkoutExercise> exercises,
  Slot from,
  Slot to,
) => setsDoneBeforeSwap(_workout(exercises), from: from, to: to);

void main() {
  test('sets done before a swap are not laid out again', () {
    final machine = _row('machine', [_set(0, SetType.warmup), _set(0)]);
    final done = _doneBefore([machine], _slot, _asDb);
    expect(done, {
      SetType.warmup: [0],
      SetType.working: [0],
    });

    final sheets = buildWorkoutSheets(
      plan: const Routine(id: 'd', name: 'Day', slots: [_slot]),
      workout: _workout([machine, _row('db', const [], removed: done)]),
    );
    expect(sheets.first.exerciseId, 'db');
    expect(
      [for (final line in sheets.first.lines) (line.type, line.index)],
      [(SetType.working, 1), (SetType.working, 2)],
    );
    // What was done before stays, as an exercise of its own.
    expect(sheets.last.exerciseId, 'machine');
    expect(sheets.last.doneCount, 1);
  });

  test('sets are counted as the new exercise is measured', () {
    final press = _row('press', [_set(0)]);
    final timed = applySlotPatch(_press, {
      ...swapExercisePatch('own.1'),
      ...measurePatch(_press, _own(SetInputMode.time)),
    });
    expect(_doneBefore([press], _press, timed), {
      SetType.working: [0],
    });
    // The drop set does not come along: nothing would be left to do.
    final all = _row('press', [_set(0), _set(1)]);
    expect(_doneBefore([all], _press, timed), isEmpty);
    final cardio = applySlotPatch(_press, {
      ...swapExercisePatch('own.1'),
      ...measurePatch(_press, _own(SetInputMode.distance)),
    });
    expect(_doneBefore([press], _press, cardio), isEmpty);
  });

  group('the measure of the lifter\'s own exercise', () {
    test('leaves a slot that is logged that way alone', () {
      expect(measurePatch(_press, _own()), isEmpty);
      final byColour = applySlotPatch(_press, const {'input': 'choice'});
      expect(measurePatch(byColour, _own(SetInputMode.text)), isEmpty);
    });

    test('is not guessed for any other exercise', () {
      const plank = Exercise(
        id: 'plank',
        name: 'Plank',
        source: ExerciseSource.library,
        inputMode: SetInputMode.time,
      );
      expect(measurePatch(_press, plank), isEmpty);
      expect(measurePatch(_press, null), isEmpty);
    });

    test('by time keeps the number of sets and their rests only', () {
      final slot = applySlotPatch(
        _press,
        measurePatch(_press, _own(SetInputMode.time)),
      );
      expect(slot.inputMode, SetInputMode.time);
      expect(
        [for (final set in slot.sets) (set.type, set.restSeconds, set.reps)],
        [
          (SetType.warmup, 30, null),
          (SetType.working, 150, null),
          (SetType.working, 120, null),
        ],
      );
      expect(slot.techniqueId, isNull);
    });

    test('by words keeps the targets: repetitions still count', () {
      final patch = measurePatch(_press, _own(SetInputMode.text));
      expect(patch, {'input': 'text'});
    });

    test('in place of a cardio session starts with plain sets', () {
      const run = Slot(
        id: 's',
        exerciseId: 'run',
        inputMode: SetInputMode.distance,
        sets: [PlannedSet(seconds: 1800)],
      );
      final slot = applySlotPatch(run, measurePatch(run, _own()));
      expect(slot.inputMode, SetInputMode.numeric);
      expect(slot.sets, hasLength(3));
      expect(slot.sets.every((set) => set.seconds == null), isTrue);
    });
  });

  group('today\'s own changes to a slot after a swap', () {
    test('keep what is not about the exercise that goes', () {
      const today = {'restNote': '90 s'};
      expect(changesAfterSwap(today, planned: _press, exercise: null), today);
      expect(changesAfterSwap(null, planned: _press, exercise: null), isEmpty);
    });

    test('lose a measure with its sets, and take the next one\'s', () {
      final timed = changesAfterSwap(
        const {'restNote': '90 s'},
        planned: _press,
        exercise: _own(SetInputMode.time),
      );
      expect(timed['input'], 'time');
      expect(changesAfterSwap(timed, planned: _press, exercise: null), {
        'restNote': '90 s',
      });
      // From one timed exercise to another it stays timed.
      expect(
        changesAfterSwap(
          timed,
          planned: _press,
          exercise: _own(SetInputMode.time),
        ),
        timed,
      );
    });
  });
}
