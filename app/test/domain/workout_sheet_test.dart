import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/plan/slot_summary.dart';
import 'package:soretoday/domain/workout_sheet.dart';

final _press = Slot.fromJson({
  'id': 'd1.press',
  'exercise': 'press',
  'warmups': [
    {'x': 2, 'reps': '8-10'},
  ],
  'sets': [
    {'reps': '6-8', 'rir': 1},
    {'reps': '8-10', 'rir': 0},
  ],
  'extensions': [
    {'type': 'drop', 'weightChange': '-25%'},
  ],
});
final _plan = Routine(
  id: 'd1',
  name: 'Upper',
  slots: [
    _press,
    const Slot(id: 'd1.curl', exerciseId: 'curl'),
  ],
);

LoggedSet _set(SetType type, int index, num weight) => LoggedSet(
  type: type,
  index: index,
  loggedAt: DateTime.utc(2026, 1, 5, 10, index),
  weight: weight,
  reps: 8,
);

Workout _workout(List<WorkoutExercise> exercises) => Workout(
  id: 'w',
  startedAt: DateTime.utc(2026, 1, 5, 10),
  exercises: exercises,
);

void main() {
  test('summarises a slot plan', () {
    final summary = SlotSummary.of(_press);
    expect(summary.warmupCount, 2);
    expect(summary.workingCount, 2);
    expect(summary.repLabels, ['6-8', '8-10']);
    expect((summary.rirMin, summary.rirMax), (0, 1));
    expect(summary.extensions, [SetType.drop]);
  });

  test('lines planned sets up with logged and previous ones', () {
    final sheets = buildWorkoutSheets(
      plan: _plan,
      workout: _workout([
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 'd1.press',
          sets: [_set(SetType.warmup, 1, 30), _set(SetType.working, 0, 60)],
        ),
      ]),
      previous: {
        'press': PreviousPerformance(
          at: DateTime.utc(2026, 1, 1),
          sets: [_set(SetType.working, 0, 55), _set(SetType.working, 1, 50)],
        ),
      },
    );
    expect([for (final sheet in sheets) sheet.exerciseId], ['press', 'curl']);
    final lines = sheets.first.lines;
    expect(
      [for (final line in lines) (line.type, line.index)],
      [
        (SetType.warmup, 0),
        (SetType.warmup, 1),
        (SetType.working, 0),
        (SetType.working, 1),
        (SetType.drop, 0),
      ],
    );
    expect(
      [for (final l in lines) l.logged?.weight],
      [null, 30, 60, null, null],
    );
    expect(
      [for (final l in lines) l.previous?.weight],
      [null, null, 55, 50, null],
    );
    expect(lines[2].planned!.reps!.label, '6-8');
    expect(sheets.last.lines, isEmpty);
  });

  test('keeps sets beyond the plan and exercises outside it', () {
    final sheets = buildWorkoutSheets(
      plan: _plan,
      workout: _workout([
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 'd1.press',
          sets: [_set(SetType.working, 2, 40)],
        ),
        WorkoutExercise(
          exerciseId: 'plank',
          sets: [_set(SetType.working, 0, 0)],
        ),
      ]),
    );
    expect(
      [for (final sheet in sheets) (sheet.exerciseId, sheet.slot?.id)],
      [('press', 'd1.press'), ('curl', 'd1.curl'), ('plank', null)],
    );
    final lines = sheets.first.lines;
    expect(
      [for (final line in lines) (line.type, line.index, line.isExtra)],
      [
        (SetType.warmup, 0, false),
        (SetType.warmup, 1, false),
        (SetType.working, 0, false),
        (SetType.working, 1, false),
        (SetType.working, 2, true),
        (SetType.drop, 0, false),
      ],
    );
    // A set beyond the plan asks for what the last planned one did.
    expect(lines[4].planned!.reps!.label, '8-10');
    expect(lines[4].logged!.weight, 40);
  });

  test('the last exercise logged for a slot takes the slot', () {
    final sheets = buildWorkoutSheets(
      plan: _plan,
      workout: _workout([
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 'd1.press',
          sets: [_set(SetType.working, 0, 60)],
        ),
        const WorkoutExercise(exerciseId: 'dip', slotId: 'd1.press'),
      ]),
    );
    expect(
      [
        for (final sheet in sheets)
          (sheet.exerciseId, sheet.slot?.id, sheet.slotId, sheet.isSwapped),
      ],
      [
        ('dip', 'd1.press', 'd1.press', true),
        // What was done before the swap stays, outside the plan.
        ('press', null, 'd1.press', false),
        ('curl', 'd1.curl', 'd1.curl', false),
      ],
    );
    expect(sheets.first.doneCount, 0);
    expect(sheets[1].lines.single.logged!.weight, 60);
    expect({for (final sheet in sheets) sheet.key}, hasLength(3));
  });

  test('sets the lifter added follow the planned ones of their kind', () {
    final sheets = buildWorkoutSheets(
      plan: _plan,
      workout: _workout([
        const WorkoutExercise(
          exerciseId: 'press',
          slotId: 'd1.press',
          extraSets: {SetType.working: 1, SetType.drop: 2},
        ),
      ]),
    );
    final sheet = sheets.first;
    expect(
      [for (final line in sheet.lines) (line.type, line.index, line.isExtra)],
      [
        (SetType.warmup, 0, false),
        (SetType.warmup, 1, false),
        (SetType.working, 0, false),
        (SetType.working, 1, false),
        (SetType.working, 2, true),
        (SetType.drop, 0, false),
        (SetType.drop, 1, true),
        (SetType.drop, 2, true),
      ],
    );
    expect(sheet.lines.last.planned!.weightChange, '-25%');
    // Warm-ups do not count towards "x/y".
    expect((sheet.doneCount, sheet.totalCount), (0, 6));
  });

  test('an added set stays with its kind when other kinds follow', () {
    final slot = Slot.fromJson({
      'id': 's',
      'exercise': 'fly',
      'sets': [
        {'reps': '10-12'},
      ],
      'extensions': [
        {'type': 'myoRep', 'allowExtraSets': true},
        {'type': 'hold', 'holdSeconds': 30},
      ],
    });
    final sheet = buildWorkoutSheets(
      plan: Routine(id: 'd', name: 'Day', slots: [slot]),
      workout: _workout([
        const WorkoutExercise(
          exerciseId: 'fly',
          slotId: 's',
          extraSets: {SetType.myoRep: 1},
        ),
      ]),
    ).single;
    expect(
      [for (final line in sheet.lines) (line.type, line.index)],
      [
        (SetType.working, 0),
        (SetType.myoRep, 0),
        (SetType.myoRep, 1),
        (SetType.hold, 0),
      ],
    );
  });

  test('an exercise is settled when complete or passed on', () {
    ExerciseSheet press(WorkoutExercise done) =>
        buildWorkoutSheets(plan: _plan, workout: _workout([done])).first;

    final skipped = press(
      const WorkoutExercise(
        exerciseId: 'press',
        slotId: 'd1.press',
        isSkipped: true,
      ),
    );
    expect(
      (skipped.isSkipped, skipped.isComplete, skipped.isSettled),
      (true, false, true),
    );

    final complete = press(
      WorkoutExercise(
        exerciseId: 'press',
        slotId: 'd1.press',
        sets: [
          _set(SetType.working, 0, 60),
          _set(SetType.working, 1, 60),
          _set(SetType.drop, 0, 45),
        ],
      ),
    );
    expect((complete.isComplete, complete.isSettled), (true, true));
    // A slot without sets is never complete on its own.
    final curl = buildWorkoutSheets(plan: _plan, workout: _workout([])).last;
    expect(curl.isComplete, isFalse);
  });

  test('a free workout lists what was trained', () {
    final sheets = buildWorkoutSheets(
      plan: null,
      workout: _workout([
        WorkoutExercise(
          exerciseId: 'curl',
          sets: [_set(SetType.working, 0, 12)],
        ),
      ]),
    );
    expect(sheets.single.lines.single.logged!.weight, 12);
  });
}
