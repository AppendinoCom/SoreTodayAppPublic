import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/plan/edit/apply_day_edit.dart';
import 'package:soretoday/domain/plan/edit/day_edit.dart';
import 'package:soretoday/domain/plan/edit/edit_reach.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/workout_sheet.dart';

import '../../support/plan_builders.dart';

void main() {
  test('the weeks of each reach', () {
    Set<int> weeks(EditReach reach) =>
        weeksInReach(reach, week: 3, weekCount: 5);
    expect(weeks(EditReach.thisWeek), {3});
    expect(weeks(EditReach.fromThisWeek), {3, 4, 5});
    expect(weeks(EditReach.everyWeek), {1, 2, 3, 4, 5});
  });

  test('only reaches that differ are offered', () {
    expect(reachChoices(week: 1, weekCount: 1), isEmpty);
    expect(reachChoices(week: 1, weekCount: 4), [
      EditReach.thisWeek,
      EditReach.everyWeek,
    ]);
    expect(reachChoices(week: 2, weekCount: 4), EditReach.values);
    expect(reachChoices(week: 4, weekCount: 4), [
      EditReach.thisWeek,
      EditReach.everyWeek,
    ]);
  });

  test('a run in progress leaves the weeks behind it alone by default', () {
    EditReach of(int week, {bool isRunning = true}) =>
        defaultReach(week: week, weekCount: 4, isRunning: isRunning);
    expect(of(1), EditReach.everyWeek);
    expect(of(2), EditReach.fromThisWeek);
    expect(of(4), EditReach.thisWeek);
    expect(of(3, isRunning: false), EditReach.everyWeek);
  });

  group('the log of an exercise that was replaced or removed', () {
    final program = Program(
      id: 'p',
      name: 'P',
      days: [
        Routine(
          id: 'd1',
          name: 'A',
          slots: [planSlot('s1', exercise: 'press')],
        ),
      ],
      weeks: const [ProgramWeek(), ProgramWeek()],
    );
    final workout = Workout(
      id: 'w',
      startedAt: DateTime.utc(2026, 12),
      position: const ProgramPosition(
        programId: 'p',
        cycle: 1,
        weekNumber: 1,
        dayId: 'd1',
      ),
      exercises: [
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 's1',
          sets: [
            LoggedSet(
              type: SetType.working,
              index: 0,
              loggedAt: DateTime.utc(2026, 12),
              weight: 80,
              reps: 8,
            ),
          ],
        ),
      ],
    );

    List<(String, String?, int)> sheets(Program edited) => [
      for (final sheet in buildWorkoutSheets(
        plan: ProgramRun(program: edited, cycle: 1).day(1, 'd1'),
        workout: workout,
      ))
        (
          sheet.exerciseId,
          sheet.slotId,
          sheet.lines.where((line) => line.logged != null).length,
        ),
    ];

    Program save(Routine Function(Routine) edit) => applyDayEdit(
      program: program,
      week: 1,
      dayId: 'd1',
      draft: edit(ProgramRun(program: program, cycle: 1).day(1, 'd1')),
      reach: EditReach.everyWeek,
    ).program;

    test('is still listed in its workout after the exercise is replaced', () {
      final edited = save(
        (day) => updateSlot(day, withExercise(day.slots.single, 'bench')),
      );
      // The plan asks for the bench now, but what a workout has for a slot
      // wins over the plan: the press that was trained stays in its slot.
      expect(sheets(edited), [('press', 's1', 1)]);
    });

    test('is still listed in its workout after the exercise is removed', () {
      final edited = save((day) => removeSlot(day, 's1'));
      expect(sheets(edited), [('press', 's1', 1)]);
    });
  });
}
