import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/tips/tip_history.dart';

import 'tips_support.dart';

Workout _workout(String id, int daysAgo, List<WorkoutExercise> exercises) =>
    Workout(
      id: id,
      startedAt: now.subtract(Duration(days: daysAgo, hours: 1)),
      exercises: exercises,
    );

void main() {
  group('best earlier set', () {
    test('is the heaviest one', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [logged(0, 50, 10, daysAgo: 9)]),
          session(6, [logged(0, 55, 8, daysAgo: 6)]),
          session(3, [logged(0, 52.5, 12, daysAgo: 3)]),
        ],
      );

      expect(history.best(SetType.working, 0)!.weight, 55);
    });

    test('at the same weight is the one with more reps', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [logged(0, 50, 10, daysAgo: 9)]),
          session(3, [logged(0, 50, 8, daysAgo: 3)]),
        ],
      );

      expect(history.best(SetType.working, 0)!.reps, 10);
    });

    test('at the same weight and reps is the most recent', () {
      final recent = logged(0, 50, 10, daysAgo: 3);
      final history = ExerciseHistory(
        sessions: [
          session(3, [recent]),
          session(9, [logged(0, 50, 10, daysAgo: 9)]),
        ],
      );

      expect(history.best(SetType.working, 0), same(recent));
    });

    test('is looked up by set type and index', () {
      final history = ExerciseHistory(
        sessions: [
          session(3, [
            logged(0, 20, 8, type: SetType.warmup, daysAgo: 3),
            logged(0, 50, 10, daysAgo: 3),
            logged(1, 47.5, 9, daysAgo: 3),
            logged(0, 35, 12, type: SetType.drop, daysAgo: 3),
          ]),
        ],
      );

      expect(history.best(SetType.working, 1)!.weight, 47.5);
      expect(history.best(SetType.warmup, 0)!.weight, 20);
      expect(history.best(SetType.drop, 0)!.weight, 35);
      expect(history.best(SetType.working, 2), isNull);
    });

    test('ignores deload sets (RIR 3 or more)', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [logged(0, 50, 10, rir: 1, daysAgo: 9)]),
          session(3, [logged(0, 60, 10, rir: 3, daysAgo: 3)]),
        ],
      );

      expect(history.best(SetType.working, 0)!.weight, 50);
    });

    test('ignores sets without a weight, such as skipped ones imported '
        'as -1', () {
      final history = ExerciseHistory(
        sessions: [
          session(3, [logged(0, -1, -1, daysAgo: 3)]),
          session(6, [logged(0, null, 12, daysAgo: 6)]),
          session(9, [logged(0, 0, 12, daysAgo: 9)]),
        ],
      );

      expect(history.best(SetType.working, 0), isNull);
    });

    test('nothing known gives nothing', () {
      expect(const ExerciseHistory().best(SetType.working, 0), isNull);
    });
  });

  group('progress reference', () {
    final sessions = [
      session(20, [logged(0, 80, 8, daysAgo: 20)]),
      session(10, [logged(0, 60, 8, daysAgo: 10)]),
      session(3, [logged(0, 62.5, 8, daysAgo: 3)]),
    ];

    test('history before the reset does not count', () {
      final history = ExerciseHistory(
        sessions: sessions,
        resetAt: now.subtract(const Duration(days: 10)),
      );

      expect(history.best(SetType.working, 0)!.weight, 62.5);
      expect(history.counted, hasLength(2));
    });

    test('the session the reference was taken on counts, though it was '
        'logged before the reset', () {
      final history = ExerciseHistory(
        sessions: sessions.sublist(0, 2),
        resetAt: now.subtract(const Duration(days: 10)),
      );

      expect(history.best(SetType.working, 0)!.weight, 60);
    });

    test('a reset before all history changes nothing', () {
      final history = ExerciseHistory(
        sessions: sessions,
        resetAt: now.subtract(const Duration(days: 40)),
      );

      expect(history.best(SetType.working, 0)!.weight, 80);
    });

    test('the latest set also respects the reference', () {
      final history = ExerciseHistory(
        sessions: sessions.sublist(0, 1),
        resetAt: now.subtract(const Duration(days: 30)),
      );

      expect(history.latest(SetType.working, 0)!.weight, 80);
      expect(history.latest(SetType.working, 1), isNull);
    });
  });

  group('latest earlier set', () {
    test('is the most recent, deload sets included', () {
      final history = ExerciseHistory(
        sessions: [
          session(9, [logged(0, 50, 10, daysAgo: 9)]),
          session(3, [logged(0, 40, 10, rir: 4, daysAgo: 3)]),
        ],
      );

      expect(history.latest(SetType.working, 0)!.weight, 40);
    });

    test('a set edited later counts by its edit', () {
      final edited = logged(
        0,
        45,
        10,
        daysAgo: 9,
        modifiedAt: now.subtract(const Duration(days: 1)),
      );
      final history = ExerciseHistory(
        sessions: [
          session(9, [edited]),
          session(3, [logged(0, 40, 10, daysAgo: 3)]),
        ],
      );

      expect(history.latest(SetType.working, 0), same(edited));
      expect(history.lastTrainedAt, edited.modifiedAt);
    });
  });

  group('TrainingHistory.of', () {
    final history = TrainingHistory(
      workouts: [
        _workout('heavy', 6, [
          WorkoutExercise(
            exerciseId: 'squat',
            slotId: 'd1.squat',
            sets: [logged(0, 100, 5, daysAgo: 6)],
          ),
          WorkoutExercise(
            exerciseId: 'curl',
            sets: [logged(0, 15, 12, daysAgo: 6)],
          ),
        ]),
        _workout('light', 3, [
          WorkoutExercise(
            exerciseId: 'squat',
            slotId: 'd3.squat',
            sets: [logged(0, 70, 12, daysAgo: 3)],
          ),
        ]),
      ],
      resets: {'curl': now.subtract(const Duration(days: 8))},
    );

    test('collects the sessions of the exercise', () {
      final squat = history.of('squat');

      expect(squat.sessions, hasLength(2));
      expect(squat.best(SetType.working, 0)!.weight, 100);
      expect(squat.resetAt, isNull);
    });

    test('a slot already trained is compared with itself only: the light '
        'day is not measured against the heavy day (as in the old app)', () {
      final light = history.of('squat', slotId: 'd3.squat');

      expect(light.sessions, hasLength(1));
      expect(light.best(SetType.working, 0)!.weight, 70);
    });

    test('a slot trained for the first time uses all the exercise is '
        'known for', () {
      final fresh = history.of('squat', slotId: 'd5.squat');

      expect(fresh.best(SetType.working, 0)!.weight, 100);
    });

    test('carries the reset of the exercise', () {
      expect(history.of('curl').resetAt, now.subtract(const Duration(days: 8)));
    });

    test('an exercise never trained has an empty history', () {
      expect(history.of('press').sessions, isEmpty);
    });
  });

  group('break in training', () {
    DateTime daysAgo(int days) => now.subtract(Duration(days: days));

    test('more than ten whole days is a break', () {
      expect(breakDaysSince(daysAgo(11), now), 11);
      expect(breakDaysSince(daysAgo(40), now), 40);
    });

    test('ten days is not', () {
      expect(breakDaysSince(daysAgo(10), now), isNull);
      expect(
        breakDaysSince(now.subtract(const Duration(days: 10, hours: 23)), now),
        isNull,
      );
      expect(breakDaysSince(daysAgo(2), now), isNull);
    });

    test('never trained is not a break', () {
      expect(breakDaysSince(null, now), isNull);
    });
  });
}
