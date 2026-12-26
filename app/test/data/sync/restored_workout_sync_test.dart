import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../../support/fake_sync_server.dart';
import '../../support/sync_devices.dart';

final t0 = DateTime.utc(2026, 12, 6, 10);

/// When the rows a test starts from were written: before anything it does.
const base = '2025-12-01T08:00:00.000000Z';

/// A backup taken back in writes a workout's exercises and sets under new
/// ids. The server brings a deleted workout back with everything it had, so
/// without care the lifter would have each exercise twice.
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

  LoggedSet setAt(int index) => LoggedSet(
    type: SetType.working,
    index: index,
    loggedAt: t0.add(Duration(minutes: index + 1)),
    weight: 100,
    reps: 5,
  );

  /// Two exercises, three sets each, on both devices and the server, and
  /// the workout as a backup made now holds it.
  Future<Workout> backedUp() async {
    final workouts = WorkoutRepository(phone.db);
    final workout = await workouts.start(at: t0, name: 'Push');
    for (final exercise in ['bench', 'dips']) {
      for (var index = 0; index < 3; index++) {
        await workouts.logSet(
          workout.id,
          exerciseId: exercise,
          set: setAt(index),
        );
      }
    }
    await phone.allChangedAt(base);
    await phone.sync();
    await tablet.sync();
    return (await workouts.find(workout.id))!;
  }

  Future<List<(String, int)>> exercisesOf(TestDevice device, String id) async =>
      [
        for (final exercise
            in (await WorkoutRepository(device.db).find(id))?.exercises ??
                const <WorkoutExercise>[])
          (exercise.exerciseId, exercise.sets.length),
      ];

  Future<void> everywhereOnce(String id) async {
    await phone.sync();
    await tablet.sync();
    // What the server sent back to the phone comes with its next sync.
    await phone.sync();
    const once = [('bench', 3), ('dips', 3)];
    expect(await exercisesOf(phone, id), once, reason: 'the phone');
    expect(await exercisesOf(tablet, id), once, reason: 'the other device');
    // What the web shows, and what a new phone gets.
    final fresh = TestDevice(server);
    addTearDown(fresh.close);
    await fresh.signIn();
    await fresh.sync();
    expect(await exercisesOf(fresh, id), once, reason: 'a new device');
    expect(await phone.store.outbox(), isEmpty);
  }

  test('a deleted workout restored from a backup has each exercise '
      'once', () async {
    final workout = await backedUp();
    await WorkoutRepository(phone.db).delete(workout.id);
    await phone.sync();
    await tablet.sync();
    expect(await exercisesOf(tablet, workout.id), isEmpty);
    await WorkoutRepository(phone.db).saveAll([workout]);
    await everywhereOnce(workout.id);
  });

  test('so has one restored before the deletion went up', () async {
    final workout = await backedUp();
    await WorkoutRepository(phone.db).delete(workout.id);
    await WorkoutRepository(phone.db).saveAll([workout]);
    await everywhereOnce(workout.id);
  });

  test('so has one that was not deleted at all', () async {
    final workout = await backedUp();
    await WorkoutRepository(phone.db).saveAll([workout]);
    await everywhereOnce(workout.id);
  });

  test('so has one restored on a new phone before it signs in', () async {
    final workout = await backedUp();
    final other = TestDevice(server);
    addTearDown(other.close);
    await WorkoutRepository(other.db).saveAll([workout]);
    await other.signIn();
    await other.sync();
    await everywhereOnce(workout.id);
    await other.sync();
    expect(await exercisesOf(other, workout.id), [('bench', 3), ('dips', 3)]);
  });

  test('what another device logged into it meanwhile stays', () async {
    final workout = await backedUp();
    await WorkoutRepository(tablet.db)
        .logSet(workout.id, exerciseId: 'rows', set: setAt(9));
    await tablet.sync();
    await WorkoutRepository(phone.db).saveAll([workout]);
    await phone.sync();
    await tablet.sync();
    const all = [('bench', 3), ('dips', 3), ('rows', 1)];
    expect(await exercisesOf(phone, workout.id), unorderedEquals(all));
    expect(await exercisesOf(tablet, workout.id), unorderedEquals(all));
  });

  test('a note alone does not say the workout is whole', () async {
    final workout = await backedUp();
    await WorkoutRepository(phone.db).setNote(workout.id, 'Push day');
    expect(await phone.store.wholeWorkouts(), isEmpty);
    await WorkoutRepository(phone.db).saveAll([workout]);
    expect((await phone.store.wholeWorkouts()).map((key) => key.id), [
      workout.id,
    ]);
  });

  test('so has one deleted on another device', () async {
    final workout = await backedUp();
    await WorkoutRepository(tablet.db).delete(workout.id);
    await tablet.sync();
    await phone.sync();
    expect(await exercisesOf(phone, workout.id), isEmpty);
    await WorkoutRepository(phone.db).saveAll([workout]);
    await everywhereOnce(workout.id);
  });
}
