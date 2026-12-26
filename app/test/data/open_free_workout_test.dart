import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/routine_providers.dart';
import 'package:soretoday/data/workout_repository.dart';

import '../support/test_database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the workout in progress is read even while a sync renews the data '
      'and nothing watches it', () async {
    final db = testDatabase();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 21, 18)),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
    final started = await WorkoutRepository(db)
        .start(at: DateTime(2026, 12, 21, 17));
    final open = readOpenFreeWorkout(container.read);
    // The first sync after signing in changes the data meanwhile.
    container.read(dataEpochProvider.notifier).bump();
    final found = await open.timeout(
      const Duration(seconds: 2),
      onTimeout: () => throw StateError('the read never ended'),
    );
    expect(found?.id, started.id);
  });
}
