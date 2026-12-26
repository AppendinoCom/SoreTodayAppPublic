import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';

import '../../support/fake_sync_server.dart';
import '../../support/sync_devices.dart';

final t0 = DateTime.utc(2026, 12, 6, 10);

/// A lifter whose coach manages the plan: the server refuses plan changes
/// with `managed_read_only` and its own row (docs/adr/0001-coaching-links.md).
void main() {
  late FakeSyncServer server;
  late TestDevice phone;

  setUp(() async {
    server = FakeSyncServer(now: () => DateTime.utc(2030));
    phone = TestDevice(server);
    await phone.signIn();
  });
  tearDown(() => phone.close());

  test(
    'a changed routine comes back as the coach left it, and says so',
    () async {
      final routines = RoutineRepository(phone.db);
      await routines.save(
        const Routine(id: 'r1', name: 'Upper A'),
        at: t0,
      );
      await phone.sync();
      server.managed = {
        SyncCollection.programs,
        SyncCollection.routineFolders,
        SyncCollection.routines,
        SyncCollection.plannedSessions,
      };

      await routines.save(
        const Routine(id: 'r1', name: 'My own Upper'),
        at: t0.add(const Duration(hours: 1)),
      );
      final run = await phone.engine.run();

      expect(run.revertedByCoach, 1);
      expect(run.changed, isTrue);
      expect((await routines.find('r1'))!.name, 'Upper A');
      expect(server.live(SyncCollection.routines, 'r1')!['name'], 'Upper A');
      expect((await phone.engine.run()).revertedByCoach, 0);
    },
  );

  test('a new routine goes, while a workout still goes up', () async {
    server.managed = {SyncCollection.routines};
    await RoutineRepository(phone.db).save(
      const Routine(id: 'mine', name: 'Arms'),
      at: t0,
    );
    final workout = await WorkoutRepository(phone.db)
        .start(at: t0, name: 'Push');

    final run = await phone.engine.run();

    expect(run.revertedByCoach, 1);
    expect(await RoutineRepository(phone.db).find('mine'), isNull);
    expect(server.has(SyncCollection.workouts, workout.id), isTrue);
  });
}
