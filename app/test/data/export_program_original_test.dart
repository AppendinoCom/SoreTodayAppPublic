import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';

import '../support/test_database.dart';

final _now = DateTime.utc(2026, 12, 5, 9);

ExportService _exportOf(AppDatabase db) => ExportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
  SettingsRepository(db),
  RoutineRepository(db),
  GymRepository(db),
);

const _imported = Program(
  id: 'imported',
  name: 'Imported',
  days: [Routine(id: 'd1', name: 'Day 1')],
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the imported version of an edited program survives a backup', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final programs = ProgramRepository(db);
    await programs.save(_imported);
    await programs.saveEdited(
      const Program(
        id: 'imported',
        name: 'Edited',
        days: [Routine(id: 'd1', name: 'Push')],
      ),
      const [],
    );
    await programs.create(const Program(id: 'own', name: 'Own'));
    final text = encodeBackup(await _exportOf(db).snapshot(at: _now));

    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(text));
    final edited = await ProgramRepository(other).forEditing('imported');
    expect(edited?.program.name, 'Edited');
    expect(edited?.imported?.name, 'Imported');
    expect(edited?.imported?.days.single.name, 'Day 1');
    final own = await ProgramRepository(other).forEditing('own');
    expect(own?.imported, isNull);
    expect(encodeBackup(await _exportOf(other).snapshot(at: _now)), text);
  });
}
