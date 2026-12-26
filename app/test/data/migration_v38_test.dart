import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/exercise_repository.dart';

import '../support/schema_v34.dart';

String _exercise(String id, String name) =>
    'INSERT INTO exercises (id, name, primary_muscles, secondary_muscles, '
    'equipment, substitution_ids) '
    "VALUES ('$id', '$name', '[]', '[]', '[]', '[]')";

/// Schema 38: an exercise made during a workout is the lifter's own.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('exercises made in a workout become the lifter\'s own', () async {
    final db = databaseOfSchema34(
      rows: [
        _exercise('custom-1', 'Ring dip'),
        _exercise('press', 'Bench press'),
        // The account knows both.
        'DELETE FROM sync_outbox',
      ],
    );
    addTearDown(db.close);

    final exercises = await ExerciseRepository(db).all();
    expect(exercises['custom-1']!.canEdit, isTrue);
    expect(exercises['press']!.isCustom, isFalse);
    // Only the one that changed is sent.
    final logged = await db.select(db.syncOutbox).get();
    expect([for (final row in logged) row.rowId], ['custom-1']);
  });
}
