import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';

import '../support/schema_v34.dart';

/// Schema 37: photos of the lifter's own exercises, on this device only.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('an older database gets the place for exercise photos', () async {
    final db = databaseOfSchema34();
    addTearDown(db.close);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    expect(db.schemaVersion, greaterThanOrEqualTo(37));
    expect(await db.select(db.exercisePhotos).get(), isEmpty);

    await db
        .into(db.exercisePhotos)
        .insert(
          ExercisePhotosCompanion.insert(
            exerciseId: 'own.1',
            fileName: 'a.jpg',
            addedAt: DateTime.utc(2026, 12, 25),
          ),
        );
    // It is no change for the account sync to send.
    expect(await db.select(db.syncOutbox).get(), isEmpty);
  });
}
