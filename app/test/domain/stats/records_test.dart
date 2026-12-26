import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/domain/stats/one_rep_max.dart';
import 'package:soretoday/domain/stats/progress_points.dart';
import 'package:soretoday/domain/stats/records.dart';
import 'package:soretoday/domain/stats/training_sets.dart';

import '../../support/workout_builders.dart';

void main() {
  group('estimateOneRepMax', () {
    test('follows Epley', () {
      expect(estimateOneRepMax(100, 10), closeTo(133.33, 0.01));
      expect(estimateOneRepMax(60, 5), 70);
    });

    test('one rep is the weight itself', () {
      expect(estimateOneRepMax(142.5, 1), 142.5);
    });

    test('gives nothing without a weight, reps or past 12 reps', () {
      expect(estimateOneRepMax(60, 12), closeTo(84, 0.01));
      expect(estimateOneRepMax(60, 13), isNull);
      expect(estimateOneRepMax(null, 8), isNull);
      expect(estimateOneRepMax(80, null), isNull);
      expect(estimateOneRepMax(0, 8), isNull);
      expect(estimateOneRepMax(80, 0), isNull);
      expect(estimateOneRepMax(20, 30), isNull);
      expect(estimateOneRepMax(-20, 8), isNull);
    });

    test('past 12 reps where the caller allows more', () {
      expect(estimateOneRepMax(60, 15, maxReps: 20), 90);
      expect(estimateOneRepMax(60, 21, maxReps: 20), isNull);
    });
  });

  group('workout totals', () {
    test('count work sets and their volume, not warm-ups', () {
      final workout = workoutOn(DateTime(2026, 3, 2), {
        'press': [
          loggedSet(40, 10, type: SetType.warmup),
          loggedSet(80, 8),
          loggedSet(80, 7),
          loggedSet(60, 12, type: SetType.drop),
        ],
        'band': [loggedSet(null, 15, weightText: 'red')],
      }, lasted: const Duration(minutes: 55));
      final totals = WorkoutTotals.of(workout);
      expect(totals.sets, 4);
      expect(totals.volume, 80 * 8 + 80 * 7 + 60 * 12);
      expect(totals.exercises, 2);
      expect(totals.duration, const Duration(minutes: 55));
    });

    test('an unfinished workout lasts until its last set', () {
      final workout = workoutOn(DateTime(2026, 3, 2), {
        'press': [loggedSet(80, 8), loggedSet(80, 8)],
      });
      expect(workoutDuration(workout), const Duration(minutes: 10));
    });

    test('a span of days is no duration', () {
      final workout = workoutOn(DateTime(2026, 3, 2), {
        'press': [loggedSet(80, 8)],
      }, lasted: const Duration(days: 3));
      expect(workoutDuration(workout), isNull);
    });
  });

  group('records', () {
    final workouts = [
      workoutOn(DateTime(2026, 1, 5), {
        'press': [loggedSet(80, 8), loggedSet(80, 6)],
        'curl': [loggedSet(12, 12)],
      }),
      workoutOn(DateTime(2026, 1, 12), {
        'press': [loggedSet(85, 5), loggedSet(70, 12)],
      }),
      workoutOn(DateTime(2026, 1, 19), {
        'press': [loggedSet(82.5, 8), loggedSet(80, 8), loggedSet(80, 8)],
      }),
    ];
    final sessions = sessionsOf('press', workouts.reversed);

    test('sessions come oldest first with their top set', () {
      expect(sessions.map((s) => s.workoutId), [
        'w-2026-01-05',
        'w-2026-01-12',
        'w-2026-01-19',
      ]);
      expect(sessions[1].topSet!.weight, 85);
      expect(sessions[1].mostReps, 12);
      expect(sessions[0].volume, 80 * 8 + 80 * 6);
    });

    test('keep the best of each kind and where it was set', () {
      final records = recordsOf(sessions);
      expect(records.weight!.value, 85);
      expect(records.weight!.workoutId, 'w-2026-01-12');
      expect(records.oneRepMax!.value, closeTo(82.5 * (1 + 8 / 30), 0.001));
      expect(records.oneRepMax!.workoutId, 'w-2026-01-19');
      expect((records.reps!.value, records.reps!.weight), (12, 70));
      expect(records.volume!.value, 82.5 * 8 + 80 * 8 + 80 * 8);
    });

    test('an equal value does not take a record over', () {
      final records = recordsOf([
        ...sessions,
        ...sessionsOf('press', [
          workoutOn(DateTime(2026, 1, 26), {
            'press': [loggedSet(85, 5)],
          }),
        ]),
      ]);
      expect(records.weight!.workoutId, 'w-2026-01-12');
    });

    test('a workout is credited with the records it broke', () {
      final byWorkout = recordsByWorkout(workouts);
      // The first session has nothing to beat.
      expect(byWorkout.containsKey('w-2026-01-05'), isFalse);
      expect(byWorkout['w-2026-01-12']!['press'], {
        RecordKind.weight,
        RecordKind.reps,
        RecordKind.volume,
      });
      expect(byWorkout['w-2026-01-19']!['press'], {
        RecordKind.oneRepMax,
        RecordKind.volume,
      });
    });

    test('an exercise without weights only has a reps record', () {
      final records = recordsOf(
        sessionsOf('band', [
          workoutOn(DateTime(2026, 2, 1), {
            'band': [loggedSet(null, 15, weightText: 'red')],
          }),
        ]),
      );
      expect(records.weight, isNull);
      expect(records.oneRepMax, isNull);
      expect(records.volume, isNull);
      expect(records.reps!.value, 15);
    });

    test('progress points follow the sessions', () {
      expect(topSetPoints(sessions).map((p) => p.value), [80, 85, 82.5]);
      expect(oneRepMaxPoints(sessions), hasLength(3));
      expect(volumePoints(sessions).first.value, 1120);
    });

    test('lastTrained knows the latest workout of every exercise', () {
      final last = lastTrained(workouts);
      expect(last['press'], DateTime(2026, 1, 19, 12));
      expect(last['curl'], DateTime(2026, 1, 5, 12));
    });
  });
}
