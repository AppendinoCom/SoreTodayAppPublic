import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/data_reset_service.dart';
import 'package:soretoday/data/sync/erasure_store.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/sync/erased_part.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';

import '../../support/fake_sync_server.dart';
import '../../support/sync_devices.dart';

final t0 = DateTime.utc(2026, 12, 6, 10);

/// When the rows a test starts from were written, and when the lifter
/// deleted their history on the web: before anything a test does now.
const base = '2025-12-01T08:00:00.000000Z';
final deletedAt = DateTime.utc(2025, 12, 5);

/// Erasing the history on the server (`docs/SYNC_AND_API.md`, rule 7): the
/// server has nothing to bring a workout back with, so it takes one back
/// only whole.
void main() {
  late FakeSyncServer server;
  late TestDevice phone;
  late TestDevice tablet;

  setUp(() async {
    server = FakeSyncServer(now: () => DateTime.utc(2030));
    phone = TestDevice(server);
    tablet = TestDevice(server);
    await phone.signIn();
    await tablet.signIn();
  });
  tearDown(() async {
    await phone.close();
    await tablet.close();
  });

  LoggedSet bench(int index, {double weight = 100}) => LoggedSet(
    type: SetType.working,
    index: index,
    loggedAt: t0.add(Duration(minutes: index + 1)),
    weight: weight,
    reps: 5,
  );

  /// Two exercises, three sets each, on both devices and the server.
  Future<String> syncedWorkout() async {
    final workouts = WorkoutRepository(phone.db);
    final workout = await workouts.start(at: t0, name: 'Push');
    for (final exercise in ['bench', 'dips']) {
      for (var index = 0; index < 3; index++) {
        await workouts.logSet(
          workout.id,
          exerciseId: exercise,
          set: bench(index),
        );
      }
    }
    await phone.allChangedAt(base);
    await phone.sync();
    await tablet.sync();
    return workout.id;
  }

  void deleteOnTheWeb() {
    final clock = server.now;
    server.now = () => deletedAt;
    server.eraseHistory();
    server.now = clock;
  }

  Future<List<int>?> setCounts(TestDevice device, String id) async => [
    for (final exercise
        in (await WorkoutRepository(device.db).find(id))?.exercises ??
            const <WorkoutExercise>[])
      exercise.sets.length,
  ];

  int rowsOf(SyncCollection collection, Map<String, Object?> push) =>
      (push[collection.wireName] as List? ?? const []).length;

  test('a phone with nothing to add drops the workout', () async {
    final id = await syncedWorkout();
    deleteOnTheWeb();
    await phone.sync();
    expect(await WorkoutRepository(phone.db).find(id), isNull);
    expect(await phone.store.outbox(), isEmpty);
  });

  test('one set changed offline since brings the workout back whole', () async {
    final id = await syncedWorkout();
    deleteOnTheWeb();
    await WorkoutRepository(phone.db)
        .logSet(id, exerciseId: 'bench', set: bench(1, weight: 105));
    await phone.sync();
    expect(await setCounts(phone, id), [3, 3]);
    expect(await phone.store.outbox(), isEmpty);
    // Everything came in one batch, so the server never had less.
    expect(rowsOf(SyncCollection.workouts, server.pushes.last), 1);
    expect(rowsOf(SyncCollection.workoutExercises, server.pushes.last), 2);
    expect(rowsOf(SyncCollection.loggedSets, server.pushes.last), 6);
    // The tablet dropped it meanwhile, or never saw it go: it has it all.
    await tablet.sync();
    expect(await setCounts(tablet, id), [3, 3]);
  });

  test('the phone that brings it back never takes it off the screen', () async {
    final id = await syncedWorkout();
    deleteOnTheWeb();
    await WorkoutRepository(phone.db).setNote(id, 'Push day');
    final seen = <int>[];
    final watching = phone.db
        .select(phone.db.workouts)
        .watch()
        .listen((rows) => seen.add(rows.length));
    addTearDown(watching.cancel);
    await phone.sync();
    await pumpEventQueue();
    expect(seen.toSet(), {1});
  });

  test('so does a note on the workout, without a set changed', () async {
    final id = await syncedWorkout();
    deleteOnTheWeb();
    await tablet.sync();
    expect(await WorkoutRepository(tablet.db).find(id), isNull);
    await WorkoutRepository(phone.db).setNote(id, 'Push day');
    await phone.sync();
    await tablet.sync();
    expect((await WorkoutRepository(tablet.db).find(id))?.note, 'Push day');
    expect(await setCounts(tablet, id), [3, 3]);
  });

  test('a change from before the deletion goes with the workout', () async {
    final id = await syncedWorkout();
    deleteOnTheWeb();
    await WorkoutRepository(phone.db).setNote(id, 'Push day');
    await phone.allChangedAt('2025-12-04T08:00:00.000000Z');
    await phone.sync();
    expect(await WorkoutRepository(phone.db).find(id), isNull);
    expect(server.live(SyncCollection.workouts, id), isNull);
  });

  test('a backup restored after the deletion is all there again', () async {
    final id = await syncedWorkout();
    final backup = (await WorkoutRepository(phone.db).find(id))!;
    deleteOnTheWeb();
    await phone.sync();
    await WorkoutRepository(phone.db).saveAll([backup]);
    await phone.sync();
    await tablet.sync();
    expect(await setCounts(tablet, id), [3, 3]);
    expect(await phone.store.outbox(), isEmpty);
  });

  group('the history deleted on a phone', () {
    test('is erased on the server once the deletions are there', () async {
      await syncedWorkout();
      await DataResetService(phone.db).deleteHistory();
      await phone.sync();
      expect(server.erasures, [
        ['history'],
      ]);
      await phone.sync();
      expect(server.erasures, hasLength(1));
      await tablet.sync();
      expect(await tablet.db.select(tablet.db.workouts).get(), isEmpty);
    });

    test('is asked for again when the server could not yet', () async {
      await syncedWorkout();
      await DataResetService(phone.db).deleteHistory();
      server.erasures = null;
      await phone.sync();
      server.erasures = [];
      await phone.sync();
      expect(server.erasures, [
        ['history'],
      ]);
    });

    test('is never asked of another account', () async {
      await syncedWorkout();
      await DataResetService(phone.db).deleteHistory();
      await phone.account.replaceWith('someone else');
      await phone.sync();
      expect(server.erasures, isEmpty);
      expect(await ErasureStore(phone.db).owed('someone else'), isEmpty);
    });

    test('is nobody’s to erase without an account', () async {
      final alone = TestDevice(server);
      addTearDown(alone.close);
      final erasures = ErasureStore(alone.db);
      await erasures.owe({ErasedPart.wellness});
      expect(await erasures.owed(null), isEmpty);
      await alone.signIn();
      await alone.sync();
      expect(server.erasures, isEmpty);
    });
  });
}
