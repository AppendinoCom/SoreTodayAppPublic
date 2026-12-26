import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/sync/sync_store.dart';
import 'package:soretoday/domain/model/exercise.dart';

import '../../support/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  // An upsert's conflict clause overrides the trigger's own: a row logged
  // before must not make the second write of it fail.
  test('a row written twice by an upsert is logged once', () async {
    const squat = Exercise(id: 'x', name: 'Squat');
    final exercises = ExerciseRepository(db);
    await exercises.restoreAll([squat]);
    await exercises.restoreAll([const Exercise(id: 'x', name: 'Back squat')]);

    final outbox = await SyncStore(db).outbox();
    expect(outbox.where((entry) => entry.id == 'x'), hasLength(1));
  });
}
