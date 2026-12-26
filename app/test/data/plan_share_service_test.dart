import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/routine_folder_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/plan_share_service.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/domain/export/app_backup.dart';
import 'package:soretoday/domain/export/plan_file.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';

import '../support/plan_builders.dart';
import '../support/test_database.dart';

final _at = DateTime.utc(2026, 12, 5, 9);

Routine _routine(String id, String name, String exercise) => Routine(
  id: id,
  name: name,
  slots: [planSlot('$id.s', exercise: exercise)],
);

void main() {
  late AppDatabase db;
  late ExerciseRepository exercises;
  late RoutineRepository routines;
  late ProgramRepository programs;
  late PlanShareService service;

  setUp(() {
    db = testDatabase();
    exercises = ExerciseRepository(db);
    routines = RoutineRepository(db);
    programs = ProgramRepository(db);
    service = PlanShareService(
      db,
      exercises,
      routines,
      programs,
      RoutineFolderRepository(db),
    );
  });
  tearDown(() => db.close());

  Future<PlanFile> roundTrip(PlanFile plan) async {
    final directory = await Directory.systemTemp.createTemp('plan');
    addTearDown(() => directory.delete(recursive: true));
    final file = await service.writeFile(plan, directory);
    expect(file.path, endsWith(planFileName(plan)));
    return decodePlanFile(await file.readAsString());
  }

  test('shares chosen routines in the lifter\'s order', () async {
    await exercises.saveCustom(
      const Exercise(id: 'mine', name: 'Pull-Apart', isCustom: true),
    );
    await routines.save(_routine('a', 'A', 'mine'), at: _at);
    await routines.save(_routine('b', 'B', 'lib.1'), at: _at);
    await routines.save(_routine('c', 'C', 'lib.1'), at: _at);
    final plan = await roundTrip(
      await service.routinesFile({'c', 'a'}, at: _at),
    );
    expect([for (final r in plan.routines) r.routine.id], ['a', 'c']);
    expect([for (final e in plan.exercises) e.id], ['mine']);
  });

  test('nothing to share is said so', () async {
    expect(
      () => service.routinesFile({'gone'}, at: _at),
      throwsA(isA<NothingToShare>()),
    );
    expect(
      () => service.programFile('gone', at: _at),
      throwsA(isA<NothingToShare>()),
    );
  });

  test(
    'merging adds what is new, updates the same id, leaves the rest',
    () async {
      await routines.save(_routine('a', 'Old A', 'lib.1'), at: _at);
      await routines.save(_routine('keep', 'Keep', 'lib.1'), at: _at);
      await exercises.saveCustom(
        const Exercise(id: 'mine', name: 'My own name', isCustom: true),
      );
      final plan = PlanFile(
        kind: PlanKind.routines,
        exportedAt: _at,
        exercises: const [
          Exercise(id: 'mine', name: 'Their name', isCustom: true),
          Exercise(id: 'theirs', name: 'Sled Push', isCustom: true),
        ],
        routines: [
          _backup(_routine('a', 'New A', 'mine')),
          _backup(_routine('b', 'B', 'theirs')),
        ],
      );
      final later = _at.add(const Duration(hours: 1));
      final result = await service.merge(plan, at: later);
      expect(result.addedRoutines, 1);
      expect(result.updatedRoutines, 1);
      expect(result.addedExercises, 1);

      final stored = await routines.all();
      expect([for (final s in stored) s.routine.name], ['New A', 'Keep', 'B']);
      expect(stored.first.createdAt, _at);
      final all = await exercises.all();
      expect(all['mine']!.name, 'My own name');
      expect(all['theirs']!.isCustom, isTrue);

      final again = await service.merge(plan, at: later);
      expect(again.added, 0);
      expect(again.updated, 2);
      expect(await routines.all(), hasLength(3));
    },
  );

  test('a program round trips and merges without touching its run', () async {
    final program = Program(
      id: 'own.p',
      name: 'Program',
      days: [_routine('d1', 'Day', 'lib.1')],
    );
    await programs.save(program);
    await programs.switchTo('own.p', at: _at);
    final plan = await roundTrip(await service.programFile('own.p', at: _at));
    expect(plan.programs.single.program.toJson(), program.toJson());

    final renamed = PlanFile(
      kind: PlanKind.program,
      exportedAt: _at,
      programs: [
        ProgramBackup(
          program: Program.fromJson({
            ...plan.programs.single.program.toJson(),
            'name': 'Program v2',
          }),
        ),
      ],
    );
    final result = await service.merge(renamed, at: _at);
    expect(result.updatedPrograms, 1);
    final run = (await programs.activeRun())!;
    expect(run.program.name, 'Program v2');
    expect(run.cycle, 1);
  });

  test(
    'a plan with a folder puts it up and files its routines, once',
    () async {
      final plan = decodePlanFile(
        File('../fixtures/plan-files/routines-folder.json').readAsStringSync(),
      );
      final folders = RoutineFolderRepository(db);
      final at = DateTime.utc(2026, 12, 21, 10);
      await service.merge(plan, at: at);
      final again = await service.merge(plan, at: at);
      final shelf = await folders.shelf();
      final folder = plan.routineFolders.single;
      expect(await folders.folders(), [folder]);
      expect(shelf.routinesIn(folder.id), [
        for (final entry in plan.routines) entry.routine.id,
      ]);
      expect(again.added, 0);
      expect(again.updated, plan.routines.length);
    },
  );
}

RoutineBackup _backup(Routine routine) => RoutineBackup(
  routine: routine,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 2),
);
