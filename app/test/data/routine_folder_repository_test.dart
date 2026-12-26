import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_folder_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/routine_folders/routine_shelf.dart';

import '../support/test_database.dart';

final _at = DateTime.utc(2026, 12, 8, 9);

ExportService _exportOf(AppDatabase db) => ExportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
  SettingsRepository(db),
  RoutineRepository(db),
  GymRepository(db),
);

void main() {
  late AppDatabase db;
  late RoutineRepository routines;
  late RoutineFolderRepository folders;

  setUp(() async {
    db = testDatabase();
    routines = RoutineRepository(db);
    folders = RoutineFolderRepository(db);
    for (final id in ['a', 'b', 'c']) {
      await routines.save(
        Routine(id: id, name: id.toUpperCase()),
        at: _at,
      );
    }
  });
  tearDown(() => db.close());

  Future<List<String>> outbox(String collection) async => [
    for (final row
        in await db
            .customSelect(
              'SELECT row_id FROM sync_outbox WHERE collection = ?',
              variables: [Variable(collection)],
            )
            .get())
      row.read<String>('row_id'),
  ];

  test('folders keep their order and file routines', () async {
    await folders.create('f1', 'Push', at: _at);
    await folders.create('f2', 'Pull', at: _at);
    await folders.save((await folders.shelf()).moveToFolder('b', 'f2'));
    final shelf = await folders.shelf();
    expect([for (final f in shelf.folders) f.name], ['Push', 'Pull']);
    expect(shelf.routinesIn('f2'), ['b']);
    expect(shelf.routinesIn(null), ['a', 'c']);
    expect(
      (await routines.all()).firstWhere((r) => r.routine.id == 'b').folderId,
      'f2',
    );
  });

  test('renaming changes the name only', () async {
    await folders.create('f1', 'Push', at: _at);
    await folders.rename('f1', 'Push days', at: _at);
    expect((await folders.folders()).single.name, 'Push days');
  });

  test('deleting a folder keeps its routines, unfiled', () async {
    await folders.create('f1', 'Push', at: _at);
    await folders.save((await folders.shelf()).moveToFolder('a', 'f1'));
    await folders.delete('f1');
    final shelf = await folders.shelf();
    expect(shelf.folders, isEmpty);
    expect(shelf.routinesIn(null), unorderedEquals(['a', 'b', 'c']));
    expect(await routines.find('a'), isNotNull);
  });

  test('a save writes only the rows that change, and they are sent', () async {
    await folders.create('f1', 'Push', at: _at);
    await folders.save((await folders.shelf()).moveToFolder('c', 'f1'));
    await db.customStatement('DELETE FROM sync_outbox');
    await folders.save(await folders.shelf());
    expect(await outbox('routines'), isEmpty);
    await folders.save((await folders.shelf()).moveToFolder('c', null));
    expect(await outbox('routines'), contains('c'));
    expect(await outbox('routine_folders'), isEmpty);
  });

  test('a new folder is sent like any synced row', () async {
    await folders.create('f1', 'Push', at: _at);
    expect(await outbox('routine_folders'), ['f1']);
  });

  test('folders and filing go through a backup and back', () async {
    await folders.create('f1', 'Push', at: _at);
    await folders.create('f2', 'Pull', at: _at);
    await folders.save((await folders.shelf()).moveToFolder('a', 'f2'));
    final text = encodeBackup(await _exportOf(db).snapshot(at: _at));

    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(text));
    final shelf = await RoutineFolderRepository(other).shelf();
    expect(shelf.folders, const [
      RoutineFolder(id: 'f1', name: 'Push'),
      RoutineFolder(id: 'f2', name: 'Pull'),
    ]);
    expect(shelf.routinesIn('f2'), ['a']);
    expect(shelf.routinesIn(null), ['b', 'c']);
  });

  test('a backup from before folders restores without any', () {
    final backup = decodeBackup(
      '{"format":"soretoday.backup","version":1,'
      '"exportedAt":"2026-12-01T00:00:00Z"}',
    );
    expect(backup.routineFolders, isEmpty);
  });
}
