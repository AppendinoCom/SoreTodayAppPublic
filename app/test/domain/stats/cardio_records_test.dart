import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/domain/stats/progress_points.dart';
import 'package:soretoday/domain/stats/records.dart';

import '../../support/workout_builders.dart';

void main() {
  final workouts = [
    workoutOn(DateTime(2026, 3, 2), {
      'run': [cardioSet(1500, 5000)],
    }),
    workoutOn(DateTime(2026, 3, 5), {
      'run': [cardioSet(1440, 5000), cardioSet(600, 2000)],
    }),
    workoutOn(DateTime(2026, 3, 9), {
      'run': [cardioSet(3300, 10000)],
    }),
  ];
  final sessions = sessionsOf('run', workouts);

  test('a run keeps its longest distance, longest time and best pace', () {
    final records = recordsOf(sessions, byDistance: true);
    expect(records.distance!.value, 10000);
    expect(records.duration!.value, 3300);
    // 1440 s over 5 km is 288 s a kilometre; the 10 km went slower.
    expect(records.pace!.value, 288);
    expect(records.pace!.workoutId, 'w-2026-03-05');
    expect((records.pace!.seconds, records.pace!.meters), (1440, 5000));
    expect(records.weight, isNull);
    expect(records.volume, isNull);
  });

  test('a slower pace breaks no record, a faster one does', () {
    final byWorkout = recordsByWorkout(workouts, distanceIds: {'run'});
    expect(byWorkout['w-2026-03-05']!['run'], {RecordKind.pace});
    expect(byWorkout['w-2026-03-09']!['run'], {
      RecordKind.distance,
      RecordKind.duration,
    });
  });

  test('a time alone is a record only on an exercise logged by distance', () {
    final bike = sessionsOf('bike', [
      workoutOn(DateTime(2026, 3, 2), {
        'bike': [cardioSet(900, null)],
      }),
    ]);
    expect(recordsOf(bike).isEmpty, isTrue);
    final records = recordsOf(bike, byDistance: true);
    expect(records.duration!.value, 900);
    expect(records.pace, isNull);
  });

  test('a strength exercise has no cardio records', () {
    final press = sessionsOf('press', [
      workoutOn(DateTime(2026, 3, 2), {
        'press': [loggedSet(80, 8)],
      }),
    ]);
    final records = recordsOf(press);
    expect(
      (records.distance, records.duration, records.pace),
      (null, null, null),
    );
  });

  test('charts take distance, time and pace per session', () {
    expect(distancePoints(sessions).map((p) => p.value), [5000, 7000, 10000]);
    expect(durationPoints(sessions).map((p) => p.value), [1500, 2040, 3300]);
    expect(pacePoints(sessions, DistanceUnit.km).map((p) => p.value), [
      300,
      288,
      330,
    ]);
  });
}
