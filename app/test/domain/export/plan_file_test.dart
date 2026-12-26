import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/app_backup.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/export/plan_file.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';

import '../../support/plan_builders.dart';

final _at = DateTime.utc(2026, 12, 5, 9);

const _catalogue = {
  'lib.0025': Exercise(
    id: 'lib.0025',
    name: 'Barbell Bench Press',
    source: ExerciseSource.library,
  ),
  'mine': Exercise(
    id: 'mine',
    name: 'Band Pull-Apart',
    isCustom: true,
    substitutionIds: ['sub'],
  ),
  'sub': Exercise(id: 'sub', name: 'Face Pull', isCustom: true),
  'p.squat': Exercise(id: 'p.squat', name: 'Squat'),
  'p.swap': Exercise(id: 'p.swap', name: 'Hack Squat'),
  'unused': Exercise(id: 'unused', name: 'Unused', isCustom: true),
};

RoutineBackup _routine(String id, List<String> exercises) => RoutineBackup(
  routine: Routine(
    id: id,
    name: 'Push $id',
    slots: [
      for (final (index, exercise) in exercises.indexed)
        planSlot('$id.$index', exercise: exercise),
    ],
  ),
  createdAt: DateTime.utc(2026, 11, 1),
  updatedAt: DateTime.utc(2026, 11, 2),
);

void main() {
  test('routines round trip with the exercises they use, library aside', () {
    final plan = routinesPlan(
      [
        _routine('r1', ['lib.0025', 'mine']),
      ],
      _catalogue,
      at: _at,
    );
    expect(plan.name, 'Push r1');
    expect([for (final e in plan.exercises) e.id], ['mine', 'sub']);
    final back = decodePlanFile(encodePlanFile(plan));
    expect(back.kind, PlanKind.routines);
    expect(back.exportedAt, _at);
    expect(
      back.routines.single.routine.toJson(),
      plan.routines.single.routine.toJson(),
    );
    expect(back.routines.single.createdAt, DateTime.utc(2026, 11, 1));
    expect(
      [for (final e in back.exercises) e.name],
      ['Band Pull-Apart', 'Face Pull'],
    );
    expect(back.programs, isEmpty);
  });

  test('several routines have no single name', () {
    final plan = routinesPlan(
      [
        _routine('a', ['mine']),
        _routine('b', ['lib.0025']),
      ],
      _catalogue,
      at: _at,
    );
    expect(plan.name, isNull);
    expect(planFileName(plan), 'plan-routines-2026-12-05.json');
  });

  test('a program round trips with the exercises its weeks swap in', () {
    final program = Program(
      id: 'own.p',
      name: 'Légs & Co',
      days: [
        Routine(
          id: 'd1',
          name: 'Day 1',
          slots: [planSlot('s', exercise: 'p.squat')],
        ),
      ],
      weeks: const [
        ProgramWeek(
          patches: {
            's': {'exercise': 'p.swap'},
          },
        ),
      ],
    );
    final plan = programPlan(program, _catalogue, at: _at);
    expect([for (final e in plan.exercises) e.id], ['p.squat', 'p.swap']);
    expect(planFileName(plan), 'plan-legs-co-2026-12-05.json');
    final back = decodePlanFile(encodePlanFile(plan));
    expect(back.kind, PlanKind.program);
    expect(back.programs.single.program.toJson(), program.toJson());
    expect(back.programs.single.run, isNull);
  });

  test('the file carries no workouts, notes, run or library exercises', () {
    final text = encodePlanFile(
      programPlan(
        Program(
          id: 'p',
          name: 'P',
          days: [
            Routine(
              id: 'd',
              name: 'D',
              slots: [planSlot('s', exercise: 'lib.0025')],
            ),
          ],
        ),
        _catalogue,
        at: _at,
      ),
    );
    for (final word in [
      'workouts',
      'notes',
      '"run"',
      'changes',
      'lib.0025"',
      'settings',
    ]) {
      if (word == 'lib.0025"') {
        expect(text, isNot(contains('"id": "lib.0025"')));
      } else {
        expect(text, isNot(contains(word)));
      }
    }
    expect(text, contains('"format": "soretoday.plan"'));
    expect(text, contains('"kind": "program"'));
    expect(text, contains('"version": 1'));
  });

  test('problems the lifter can act on', () {
    Matcher problem(PlanProblem problem) => throwsA(
      isA<PlanFormatException>().having((e) => e.problem, 'problem', problem),
    );
    expect(() => decodePlanFile('not json'), problem(PlanProblem.notAPlan));
    expect(() => decodePlanFile('{"a":1}'), problem(PlanProblem.notAPlan));
    expect(
      () => decodePlanFile(encodeBackup(AppBackup(exportedAt: _at))),
      problem(PlanProblem.isBackup),
    );
    expect(
      () => decodePlanFile('{"format":"soretoday.plan","version":2}'),
      problem(PlanProblem.newerVersion),
    );
    expect(
      () => decodePlanFile(
        '{"format":"soretoday.plan","version":1,"kind":"week",'
        '"exportedAt":"2026-12-05T09:00:00Z"}',
      ),
      problem(PlanProblem.damaged),
    );
    expect(
      () => decodePlanFile(
        '{"format":"soretoday.plan","version":1,"kind":"routines",'
        '"exportedAt":"2026-12-05T09:00:00Z","routines":[{"routine":1}]}',
      ),
      problem(PlanProblem.damaged),
    );
  });
}
