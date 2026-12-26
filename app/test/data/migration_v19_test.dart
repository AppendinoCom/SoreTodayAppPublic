import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/routine_folder_repository.dart';
import 'package:soretoday/data/routine_repository.dart';

import '../support/schema_v13.dart';
import '../support/schema_v18.dart';

/// Schema 19: routine folders (synced) and the folder a routine is in.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  Future<List<String>> outbox(AppDatabase db, String collection) async => [
    for (final row
        in await db
            .customSelect(
              'SELECT row_id FROM sync_outbox WHERE collection = ?',
              variables: [Variable(collection)],
            )
            .get())
      row.read<String>('row_id'),
  ];

  test(
    'a device on 18 keeps its routines, unfiled, and gains folders',
    () async {
      final db = databaseOfSchema18(
        rows: [
          'INSERT INTO routines (id, name, document, sort_order, created_at, '
              "updated_at) VALUES ('r', 'Upper', '{\"id\":\"r\",\"name\":"
              "\"Upper\",\"slots\":[]}', 0, '2026-12-01T09:00:00.000Z', "
              "'2026-12-01T09:00:00.000Z')",
          'DELETE FROM sync_outbox',
        ],
      );
      addTearDown(db.close);
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), db.schemaVersion);
      final stored = (await RoutineRepository(db).all()).single;
      expect(stored.routine.name, 'Upper');
      expect(stored.folderId, isNull);
      // Upgrading sends nothing by itself.
      expect(await outbox(db, 'routines'), isEmpty);

      final folders = RoutineFolderRepository(db);
      await folders.create('f', 'Push', at: DateTime.utc(2026, 12, 8));
      await folders.save((await folders.shelf()).moveToFolder('r', 'f'));
      expect(await outbox(db, 'routine_folders'), ['f']);
      expect(await outbox(db, 'routines'), ['r']);
    },
  );

  test(
    'a device on 13 comes up through 9 and 19 without a second column',
    () async {
      final db = databaseOfSchema13();
      addTearDown(db.close);
      final folders = RoutineFolderRepository(db);
      await folders.create('f', 'Push', at: DateTime.utc(2026, 12, 8));
      expect((await folders.folders()).single.name, 'Push');
    },
  );
}
