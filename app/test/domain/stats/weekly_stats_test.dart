import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/stats/consistency.dart';
import 'package:soretoday/domain/stats/periods.dart';
import 'package:soretoday/domain/stats/weekly_stats.dart';

import '../../support/workout_builders.dart';

void main() {
  // Wednesday.
  final now = DateTime(2026, 3, 18, 9);

  test('a week starts on its first weekday', () {
    expect(weekStartOf(now), DateTime(2026, 3, 16));
    expect(
      weekStartOf(now, firstWeekday: DateTime.sunday),
      DateTime(2026, 3, 15),
    );
    expect(weekStartOf(DateTime(2026, 3, 16)), DateTime(2026, 3, 16));
    // Across the clock change of the end of March.
    expect(addWeeks(DateTime(2026, 3, 23), 1), DateTime(2026, 3, 30));
    expect(weekStartOf(DateTime(2026, 3, 29, 23)), DateTime(2026, 3, 23));
  });

  final workouts = [
    workoutOn(DateTime(2026, 2, 24), {
      'press': [loggedSet(80, 10)],
    }),
    workoutOn(DateTime(2026, 3, 3), {
      'press': [loggedSet(80, 10), loggedSet(80, 10)],
    }),
    workoutOn(DateTime(2026, 3, 9), {
      'squat': [loggedSet(100, 5)],
    }, id: 'a'),
    workoutOn(DateTime(2026, 3, 9), {
      'curl': [loggedSet(10, 10)],
    }, id: 'b'),
    workoutOn(DateTime(2026, 3, 17), {
      'press': [loggedSet(40, 10, type: SetType.warmup), loggedSet(90, 5)],
      'squat': [loggedSet(100, 5), loggedSet(100, 5)],
    }),
  ];

  test('weekly volume fills every week, the empty ones too', () {
    final weeks = weeklyVolume(workouts, now: now, weeks: 5);
    expect(weeks.map((w) => w.weekStart), [
      DateTime(2026, 2, 16),
      DateTime(2026, 2, 23),
      DateTime(2026, 3, 2),
      DateTime(2026, 3, 9),
      DateTime(2026, 3, 16),
    ]);
    expect(weeks.map((w) => w.value), [0, 800, 1600, 600, 1450]);
  });

  test('two workouts on one day are one training day', () {
    final weeks = weeklyTrainingDays(workouts, now: now, weeks: 3);
    expect(weeks.map((w) => w.value), [1, 1, 1]);
  });

  group('consistency', () {
    test('counts this week, this month and everything', () {
      final consistency = consistencyOf(workouts, now: now);
      expect(consistency.thisWeek, 1);
      expect(consistency.thisMonth, 4);
      expect(consistency.total, 5);
      expect(consistency.trainingDays, 4);
      expect(consistency.weekStreak, 4);
      expect(consistency.averagePerWeek, 1);
    });

    test('a week without a workout yet does not break the streak', () {
      final consistency = consistencyOf(workouts.take(4), now: now);
      expect(consistency.thisWeek, 0);
      expect(consistency.weekStreak, 3);
    });

    test('a missed week does', () {
      final consistency = consistencyOf(workouts.take(2), now: now);
      expect(consistency.weekStreak, 0);
    });

    test('is all zero without workouts', () {
      final consistency = consistencyOf(const [], now: now);
      expect(consistency.total, 0);
      expect(consistency.weekStreak, 0);
      expect(consistency.averagePerWeek, 0);
    });
  });
}
