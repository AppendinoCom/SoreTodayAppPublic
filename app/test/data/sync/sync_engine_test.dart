import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/sync/sync_api.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/data/workout_session_repository.dart';
import 'package:soretoday/domain/cardio/cardio_entry.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_status.dart';

import '../../support/fake_sync_server.dart';
import '../../support/sync_devices.dart';

final t0 = DateTime.utc(2026, 12, 6, 10);

/// When the rows a test starts from were written.
const base = '2026-12-01T08:00:00.000000Z';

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

  Future<Workout> logWorkout(TestDevice device, {int sets = 2}) async {
    final workouts = WorkoutRepository(device.db);
    final workout = await workouts.start(at: t0, name: 'Push');
    for (var index = 0; index < sets; index++) {
      await workouts.logSet(
        workout.id,
        exerciseId: 'bench',
        set: LoggedSet(
          type: SetType.working,
          index: index,
          loggedAt: t0.add(Duration(minutes: index + 1)),
          weight: 100,
          reps: 5,
        ),
      );
    }
    await device.allChangedAt(base);
    return (await workouts.find(workout.id))!;
  }

  test('two devices end up with the same workout, ids and all', () async {
    final logged = await logWorkout(phone);
    await phone.sync();
    expect(await phone.store.outbox(), isEmpty);

    expect(await tablet.sync(), isTrue);
    final copy = await WorkoutRepository(tablet.db).find(logged.id);
    expect(copy!.exercises.single.sets.map((s) => (s.index, s.weight)), [
      (0, 100.0),
      (1, 100.0),
    ]);

    // An edit on the tablet comes back to the phone.
    await WorkoutRepository(tablet.db).logSet(
      logged.id,
      exerciseId: 'bench',
      set: LoggedSet(
        type: SetType.working,
        index: 1,
        loggedAt: t0,
        weight: 105,
        reps: 5,
        rir: 1,
      ),
    );
    await tablet.sync();
    await phone.sync();
    final back = await WorkoutRepository(phone.db).find(logged.id);
    expect(back!.exercises.single.sets.last.weight, 105);
    expect(back.exercises.single.sets.last.rir, 1);
    expect(back.exercises.single.sets.first.rir, isNull);
    // Nothing the phone took from the server waits to go up again.
    expect(await phone.store.outbox(), isEmpty);
  });

  test(
    'the order the exercises were put in travels with the workout',
    () async {
      final logged = await logWorkout(phone);
      await WorkoutRepository(phone.db)
          .setExerciseOrder(logged.id, ['d1.row', '/bench']);
      await phone.sync();
      await tablet.sync();
      final copy = await WorkoutRepository(tablet.db).find(logged.id);
      expect(copy!.exerciseOrder, ['d1.row', '/bench']);
    },
  );

  test('a run imported from Apple Health syncs like any workout and stays '
      'marked as imported there', () async {
    final run = cardioEntryWorkout(
      CardioEntry(
        modality: CardioModality.outdoorRun,
        start: t0,
        seconds: 31 * 60,
        meters: 5200,
      ),
      id: 'imported-run',
      name: 'Outdoor Run',
      exerciseId: 'run',
      importedFrom: importedFromAppleHealth,
    );
    await WorkoutRepository(phone.db).saveAll([run]);
    await phone.allChangedAt(base);
    await phone.sync();
    await tablet.sync();
    final copy = await WorkoutRepository(tablet.db).find(run.id);
    expect(copy!.importedFrom, importedFromAppleHealth);
    expect(copy.exercises.single.sets.single.meters, 5200);
  });

  test('an exercise completed early stays so on the other device', () async {
    final logged = await logWorkout(phone);
    final at = DateTime.utc(2026, 12, 9, 10, 30);
    await WorkoutSessionRepository(phone.db)
        .setCompletedAt(logged.id, exerciseId: 'bench', completedAt: at);
    await phone.sync();
    await tablet.sync();
    final copy = await WorkoutRepository(tablet.db).find(logged.id);
    expect(copy!.exercises.single.completedAt, at);
  });

  test(
    'unticking every set of a completed exercise clears it there too',
    () async {
      final logged = await logWorkout(phone);
      final at = DateTime.utc(2026, 12, 9, 10, 30);
      final phoneWorkouts = WorkoutRepository(phone.db);
      final session = WorkoutSessionRepository(phone.db);
      // Added sets keep the exercise's row, so the mark itself must travel.
      await session.setExtraSets(
        logged.id,
        exerciseId: 'bench',
        extraSets: {SetType.working: 1},
      );
      await session.setCompletedAt(
        logged.id,
        exerciseId: 'bench',
        completedAt: at,
      );
      await phone.sync();
      await tablet.sync();
      for (final index in [0, 1]) {
        await phoneWorkouts.removeSet(
          logged.id,
          exerciseId: 'bench',
          type: SetType.working,
          index: index,
        );
      }
      await phone.sync();
      await tablet.sync();
      final copy = await WorkoutRepository(tablet.db).find(logged.id);
      final bench = copy!.exercises.single;
      expect(bench.completedAt, isNull);
      expect(bench.sets, isEmpty);
    },
  );

  test('changes made to a day for one workout travel with it', () async {
    final logged = await logWorkout(phone);
    final patches = {
      's.bench': <String, Object?>{'restNote': '2 min', 'note': null},
    };
    await WorkoutRepository(phone.db).setSlotPatches(logged.id, patches);
    await phone.sync();
    await tablet.sync();
    final copy = await WorkoutRepository(tablet.db).find(logged.id);
    expect(copy!.slotPatches, patches);
  });

  test('a conflict goes to the later write on both devices', () async {
    await GymRepository(phone.db).save(const Gym(id: 'g', name: 'Home'));
    await phone.allChangedAt(base);
    await phone.sync();
    await tablet.sync();

    await GymRepository(phone.db).save(const Gym(id: 'g', name: 'Phone'));
    await phone.changedAt('gyms', 'g', '2026-12-06T10:05:00.000000Z');
    await GymRepository(tablet.db).save(const Gym(id: 'g', name: 'Tablet'));
    await tablet.changedAt('gyms', 'g', '2026-12-06T10:09:00.000000Z');

    await phone.sync();
    await tablet.sync(); // later: wins on the server
    await phone.sync();
    expect((await GymRepository(phone.db).all()).single.name, 'Tablet');
    expect((await GymRepository(tablet.db).all()).single.name, 'Tablet');
  });

  test('an older change made offline does not overwrite a newer one '
      'that is waiting here', () async {
    await GymRepository(phone.db).save(const Gym(id: 'g', name: 'Old'));
    await phone.changedAt('gyms', 'g', '2026-12-06T09:00:00.000000Z');
    await phone.sync();
    await tablet.sync();
    await GymRepository(tablet.db).save(const Gym(id: 'g', name: 'Mine'));
    await tablet.changedAt('gyms', 'g', '2026-12-06T11:00:00.000000Z');
    await GymRepository(phone.db).save(const Gym(id: 'g', name: 'Theirs'));
    await phone.changedAt('gyms', 'g', '2026-12-06T10:00:00.000000Z');
    await phone.sync();

    // The tablet pulls the phone's older name, keeps its own, sends it.
    await tablet.sync();
    expect((await GymRepository(tablet.db).all()).single.name, 'Mine');
    expect(server.live(SyncCollection.gyms, 'g')!['name'], 'Mine');
  });

  test('a deleted workout goes from every device; only the workout '
      'deletion goes up', () async {
    final logged = await logWorkout(phone);
    await phone.sync();
    await tablet.sync();

    await WorkoutRepository(phone.db).delete(logged.id);
    server.pushes.clear();
    await phone.sync();
    expect(server.pushes.single.keys, ['workouts']);
    expect(server.live(SyncCollection.workouts, logged.id), isNull);

    await tablet.sync();
    expect(await WorkoutRepository(tablet.db).find(logged.id), isNull);
    final sets = await tablet.db.select(tablet.db.loggedSets).get();
    expect(sets, isEmpty);
    expect(await tablet.store.outbox(), isEmpty);
  });

  test('a workout deleted on one device while sets were logged into it on '
      'another comes back whole', () async {
    final logged = await logWorkout(phone, sets: 1);
    await phone.sync();
    await tablet.sync();

    await WorkoutRepository(tablet.db).logSet(
      logged.id,
      exerciseId: 'bench',
      set: LoggedSet(type: SetType.working, index: 1, loggedAt: t0, reps: 8),
    );
    await tablet.changedAt(
      'logged_sets',
      (await tablet.store.outbox())
          .firstWhere((e) => e.collection == SyncCollection.loggedSets)
          .id,
      '2026-12-06T10:20:00.000000Z',
    );
    await tablet.sync();

    await WorkoutRepository(phone.db).delete(logged.id);
    await phone.changedAt('workouts', logged.id, '2026-12-06T10:10:00.000000Z');
    server.pushes.clear();
    await phone.sync();
    // Refused as `has_newer_child`; the workout comes back with both sets.
    expect(server.live(SyncCollection.workouts, logged.id), isNotNull);

    final back = await WorkoutRepository(phone.db).find(logged.id);
    expect(back!.exercises.single.sets.map((s) => s.index), [0, 1]);
  });

  test('changes made offline wait and go up once the server is back', () async {
    server.offline = true;
    await GymRepository(phone.db).save(const Gym(id: 'g1', name: 'One'));
    await expectLater(
      phone.sync(),
      throwsA(
        isA<SyncFailure>().having(
          (f) => f.problem,
          'problem',
          SyncProblem.offline,
        ),
      ),
    );
    await GymRepository(phone.db).save(const Gym(id: 'g2', name: 'Two'));
    expect(await phone.store.outbox(), hasLength(2));

    server.offline = false;
    await phone.sync();
    expect(await phone.store.outbox(), isEmpty);
    await tablet.sync();
    expect(
      [for (final g in await GymRepository(tablet.db).all()) g.name],
      ['One', 'Two'],
    );
    expect(await phone.account.lastSyncedAt(), DateTime.utc(2030));
  });

  test('a refused token is renewed once and the call made again', () async {
    phone.tokens
      ..token = 'expired'
      ..renewed = 'token-1';
    await GymRepository(phone.db).save(const Gym(id: 'g', name: 'Home'));
    await phone.sync();
    expect(phone.tokens.refreshes, 1);
    expect(server.has(SyncCollection.gyms, 'g'), isTrue);

    phone.tokens
      ..token = 'expired'
      ..renewed = null;
    await expectLater(
      phone.sync(),
      throwsA(
        isA<SyncFailure>().having(
          (f) => f.problem,
          'problem',
          SyncProblem.signedOut,
        ),
      ),
    );
  });

  test('pages that bring a child before its parent lose nothing', () async {
    final logged = await logWorkout(phone, sets: 3);
    await phone.sync();
    // The workout changes last, so it comes after its sets.
    await WorkoutRepository(phone.db).setCompleted(logged.id, t0);
    await phone.sync();

    final slow = TestDevice(server, maxRows: 1);
    await slow.signIn();
    await slow.sync();
    final copy = await WorkoutRepository(slow.db).find(logged.id);
    expect(copy!.exercises.single.sets, hasLength(3));
    expect(copy.completedAt, t0);
    expect(await slow.db.select(slow.db.syncParked).get(), isEmpty);
    await slow.close();
  });

  test('the device keeps its own settings; the lifter’s follow them', () async {
    final settings = SettingsRepository(phone.db);
    await settings.put(AppPrefs.keyThemeMode, 'dark');
    await settings.put(AppPrefs.keyWeightUnit, 'lb');
    await phone.sync();
    expect(server.has(SyncCollection.settings, AppPrefs.keyThemeMode), isFalse);

    await SettingsRepository(tablet.db).put(AppPrefs.keyThemeMode, 'light');
    await tablet.sync();
    expect(await SettingsRepository(tablet.db).all(), {
      AppPrefs.keyThemeMode: 'light',
      AppPrefs.keyWeightUnit: 'lb',
    });
  });

  test('two devices logging the same place keep both sets', () async {
    final logged = await logWorkout(phone, sets: 1);
    await phone.sync();
    await tablet.sync();
    Future<void> logSecond(TestDevice device, int reps, int minute) =>
        WorkoutRepository(device.db).logSet(
          logged.id,
          exerciseId: 'bench',
          set: LoggedSet(
            type: SetType.working,
            index: 1,
            loggedAt: t0.add(Duration(minutes: minute)),
            reps: reps,
          ),
        );
    await logSecond(phone, 6, 10);
    await logSecond(tablet, 7, 12);
    await phone.sync();
    await tablet.sync();
    await phone.sync();

    for (final device in [phone, tablet]) {
      final sets = (await WorkoutRepository(device.db).find(logged.id))!
          .exercises
          .single
          .sets;
      expect(sets.map((s) => (s.index, s.reps)), [(0, 5), (1, 6), (2, 7)]);
    }
  });
}
