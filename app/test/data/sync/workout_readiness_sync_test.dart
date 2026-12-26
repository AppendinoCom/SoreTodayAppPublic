import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../../support/fake_sync_server.dart';
import '../../support/sync_devices.dart';

final _t0 = DateTime.utc(2026, 12, 15, 10);

// Made-up values only.
const _mark = WorkoutReadiness(
  level: ReadinessEase.lighter,
  band: ReadinessBand.low,
  score: 28,
  removed: {
    'd1.press': [3],
  },
  patched: ['d1.press'],
);

/// The workout's Readiness mark travels with the workout
/// (docs/wellness/READINESS_PLAN.md §11.8).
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

  test('a marked workout reaches the other device with its mark', () async {
    final workouts = WorkoutRepository(phone.db);
    final workout = await workouts.start(at: _t0, name: 'Push');
    await workouts.setReadiness(workout.id, _mark);
    await phone.sync();
    await tablet.sync();
    final copy = await WorkoutRepository(tablet.db).find(workout.id);
    expect(copy!.readiness!.toJson(), _mark.toJson());
  });

  test('the cardio it made easier travels, so Undo works on the other '
      'device (slice 4)', () async {
    const eased = WorkoutReadiness(
      level: ReadinessEase.lighter,
      cardio: {
        'run': {
          'warmups': [
            {
              'type': 'warmup',
              'seconds': 480,
              'cardio': {'kind': 'warmup', 'effort': 3},
            },
          ],
          'sets': [
            {
              'seconds': 1680,
              'cardio': {'kind': 'work', 'effort': 7},
            },
          ],
          'extensions': null,
        },
      },
    );
    final workouts = WorkoutRepository(phone.db);
    final workout = await workouts.start(at: _t0, name: 'Tempo run');
    await workouts.setReadiness(workout.id, eased);
    await phone.sync();
    await tablet.sync();
    final copy = await WorkoutRepository(tablet.db).find(workout.id);
    expect(copy!.readiness!.toJson(), eased.toJson());
    expect(easedCardioOnly(copy.readiness!), isTrue);
    final backup = Workout.fromJson(copy.toJson());
    expect(backup.readiness!.cardio, eased.cardio);
  });

  test('taking the mark off travels too', () async {
    final workouts = WorkoutRepository(phone.db);
    final workout = await workouts.start(at: _t0, name: 'Push');
    await workouts.setReadiness(workout.id, _mark);
    await phone.sync();
    await tablet.sync();
    await workouts.setReadiness(workout.id, null);
    await phone.sync();
    await tablet.sync();
    expect(
      (await WorkoutRepository(tablet.db).find(workout.id))!.readiness,
      isNull,
    );
  });

  test('an ordinary workout has none, on both devices', () async {
    final workout = await WorkoutRepository(phone.db).start(at: _t0);
    await phone.sync();
    await tablet.sync();
    expect(
      (await WorkoutRepository(tablet.db).find(workout.id))!.readiness,
      isNull,
    );
  });

  group('the backup', () {
    test('keeps the mark of a workout', () {
      final workout = Workout(id: 'w', startedAt: _t0, readiness: _mark);
      final json = workout.toJson();
      expect(json['readiness'], _mark.toJson());
      expect(Workout.fromJson(json).readiness!.toJson(), _mark.toJson());
    });

    test('reads a workout of before as an ordinary one', () {
      final json = Workout(id: 'w', startedAt: _t0).toJson();
      expect(json.containsKey('readiness'), isFalse);
      expect(Workout.fromJson(json).readiness, isNull);
    });

    test('reads a mark it cannot understand as none', () {
      expect(WorkoutReadiness.fromJson({'level': 'heavier'}), isNull);
      expect(WorkoutReadiness.fromJson({'level': 'none'}), isNull);
      expect(WorkoutReadiness.fromJson('lighter'), isNull);
    });
  });
}
