import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/free_workout/free_plan.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/plan/edit/apply_day_edit.dart';
import 'package:soretoday/domain/plan/edit/day_edit.dart';
import 'package:soretoday/domain/plan/edit/edit_reach.dart';
import 'package:soretoday/domain/plan/edit/program_edit.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';

import '../../support/plan_builders.dart';

/// The rule of a routine or a day must survive everything that rebuilds
/// one: edits, copies, weeks, a free workout saved as a routine.
void main() {
  final day = Routine(
    id: 'd1',
    name: 'Legs',
    progression: ProgressionRule.greyskull,
    slots: [planSlot('squat'), planSlot('curl')],
  );
  final program = Program(
    id: 'p',
    name: 'P',
    days: [day],
    weeks: [
      const ProgramWeek(),
      ProgramWeek(
        patches: {
          'squat': {'note': 'Heavy'},
        },
      ),
    ],
  );

  test('a day keeps its rule in every week and through day edits', () {
    expect(
      resolveProgramDay(program, 2, 'd1').progression,
      ProgressionRule.greyskull,
    );
    final edited = moveSlot(renameDay(day, 'Lower'), 0, 1);
    expect(edited.progression, ProgressionRule.greyskull);
  });

  test('a slot\'s own rule survives set edits and week patches', () {
    final slot = planSlot('squat');
    final own = withSets(
      applySlotPatch(slot, {'progression': 'linear'}),
      working: const [],
    );
    expect(own.progression, ProgressionRule.linear);
    expect(addWorkingSet(own).progression, ProgressionRule.linear);
    expect(
      applySlotPatch(own, {'progression': null}).progression,
      isNull,
      reason: 'taking the override away follows the routine again',
    );
  });

  test('the day editor sets the rule of the day for all weeks', () {
    final draft = resolveProgramDay(
      program,
      2,
      'd1',
    ).copyWith(progression: ProgressionRule.doubleProgression);
    final saved = applyDayEdit(
      program: program,
      week: 2,
      dayId: 'd1',
      draft: draft,
      reach: EditReach.thisWeek,
    ).program;

    for (final week in [1, 2]) {
      expect(
        resolveProgramDay(saved, week, 'd1').progression,
        ProgressionRule.doubleProgression,
      );
    }
  });

  test('a copied day keeps the rule', () {
    var ids = 0;
    final copied = duplicateDay(
      program,
      'd1',
      id: 'd2',
      name: 'Legs B',
      newSlotId: () => 'n${ids++}',
    );
    expect(copied.days.last.progression, ProgressionRule.greyskull);
  });

  test('a free workout saved as a routine keeps the rule of its plan', () {
    final workout = Workout(
      id: 'w',
      startedAt: DateTime(2026, 3, 1),
      plan: day,
    );
    final routine = routineOfWorkout(
      workout,
      id: 'r',
      name: 'Legs',
      newSlotId: () => 'x',
    );
    expect(routine.progression, ProgressionRule.greyskull);
  });
}
