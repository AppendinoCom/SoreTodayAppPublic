import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/activity.dart';
import 'package:soretoday/domain/stats/activity_year.dart';

import '../../support/workout_builders.dart';

/// A finished workout on [day] with [sets] work sets of one exercise.
Workout trained(DateTime day, int sets, {String? id}) => workoutOn(
  day,
  {
    'press': [for (var i = 0; i < sets; i++) loggedSet(60, 8)],
  },
  id: id,
  lasted: const Duration(minutes: 45),
);

void main() {
  group('ActivityLog', () {
    test('is empty without workouts', () {
      final log = ActivityLog.of(const []);
      expect(log.days, isEmpty);
      expect(log.firstDay, isNull);
      expect(log.levelOf(DateTime(2026, 3, 2)), 0);
    });

    test('leaves out a day with only an unfinished, empty workout', () {
      final log = ActivityLog.of([
        Workout(id: 'begun', startedAt: DateTime(2026, 3, 2, 18)),
        Workout(
          id: 'finished-empty',
          startedAt: DateTime(2026, 3, 3, 18),
          completedAt: DateTime(2026, 3, 3, 19),
        ),
        workoutOn(DateTime(2026, 3, 4), {
          'press': [loggedSet(40, 10, type: SetType.warmup)],
        }, id: 'warm-up-only'),
      ]);
      expect(log.of(DateTime(2026, 3, 2)), isNull);
      // Finished, or with any set logged, counts as having trained.
      expect(log.of(DateTime(2026, 3, 3))!.sets, 0);
      expect(log.of(DateTime(2026, 3, 4))!.sets, 0);
      expect(log.firstDay, DateTime(2026, 3, 3));
    });

    test('adds up two workouts of one day and skips warm-ups', () {
      final log = ActivityLog.of([
        trained(DateTime(2026, 3, 2), 3, id: 'am'),
        workoutOn(DateTime(2026, 3, 2), {
          'squat': [loggedSet(60, 5, type: SetType.warmup), loggedSet(100, 5)],
        }, id: 'pm'),
      ]);
      final day = log.of(DateTime(2026, 3, 2, 23, 59))!;
      expect(day.workoutIds, ['am', 'pm']);
      expect(day.sets, 4);
    });

    test('shades days by quartiles of the lifter\'s own training days', () {
      final log = ActivityLog.of([
        for (var i = 1; i <= 8; i++) trained(DateTime(2026, 3, i), i * 3),
      ]);
      // Set counts 3..24; quartiles 9, 15, 21.
      expect(log.levelOf(DateTime(2026, 3, 1)), 1);
      expect(log.levelOf(DateTime(2026, 3, 2)), 1);
      expect(log.levelOf(DateTime(2026, 3, 3)), 2);
      expect(log.levelOf(DateTime(2026, 3, 5)), 3);
      expect(log.levelOf(DateTime(2026, 3, 7)), 4);
      expect(log.levelOf(DateTime(2026, 3, 8)), 4);
      expect(log.levelOf(DateTime(2026, 3, 9)), 0);
    });

    test('gives every day the middle shade when all had as many sets', () {
      final log = ActivityLog.of([
        trained(DateTime(2026, 3, 2), 10),
        trained(DateTime(2026, 3, 4), 10),
      ]);
      expect(log.levelOf(DateTime(2026, 3, 2)), 3);
      expect(log.levelOf(DateTime(2026, 3, 4)), 3);
    });
  });

  group('activityYearOf', () {
    test('lays a year out in weeks that start on the given weekday', () {
      final log = ActivityLog.of(const []);
      final monday = activityYearOf(log, year: 2026, now: DateTime(2026, 6));
      // 1 January 2026 is a Thursday, 31 December a Thursday.
      expect(monday.weekStarts.first, DateTime(2025, 12, 29));
      expect(monday.weekStarts.last, DateTime(2026, 12, 28));
      expect(monday.weekStarts, hasLength(53));
      final sunday = activityYearOf(
        log,
        year: 2026,
        now: DateTime(2026, 6),
        firstWeekday: DateTime.sunday,
      );
      expect(sunday.weekStarts.first, DateTime(2025, 12, 28));
      expect(sunday.weekStarts.last, DateTime(2026, 12, 27));
    });

    test('counts only the days of its year, also in a week across New '
        'Year', () {
      final log = ActivityLog.of([
        trained(DateTime(2025, 12, 22), 5),
        trained(DateTime(2025, 12, 30), 5),
        trained(DateTime(2026, 1, 2), 5),
        trained(DateTime(2026, 1, 5), 5),
      ]);
      final y2025 = activityYearOf(log, year: 2025, now: DateTime(2026, 2));
      expect(y2025.workouts, 2);
      expect(y2025.trainingDays, 2);
      expect(y2025.longestRun, 2);
      final y2026 = activityYearOf(log, year: 2026, now: DateTime(2026, 2));
      expect(y2026.workouts, 2);
      // The week of 29 December counts for 2026 through 2 January.
      expect(y2026.longestRun, 2);
    });

    test('finds the longest run of trained weeks', () {
      final log = ActivityLog.of([
        for (final day in [2, 9, 16, 30]) trained(DateTime(2026, 3, day), 4),
        for (final day in [6, 13, 20, 27]) trained(DateTime(2026, 4, day), 4),
        trained(DateTime(2026, 5, 4), 4),
      ]);
      final year = activityYearOf(log, year: 2026, now: DateTime(2026, 6));
      // 30 March, then five weeks from 6 April to 4 May.
      expect(year.longestRun, 6);
    });

    test('averages workouts per week from the first workout to today', () {
      final log = ActivityLog.of([
        for (var week = 0; week < 4; week++) ...[
          trained(DateTime(2026, 3, 2 + 7 * week), 4, id: 'a$week'),
          trained(DateTime(2026, 3, 4 + 7 * week), 4, id: 'b$week'),
        ],
      ]);
      // 2 March to Sunday 29 March: four weeks, eight workouts.
      final year = activityYearOf(log, year: 2026, now: DateTime(2026, 3, 29));
      expect(year.workouts, 8);
      expect(year.averagePerWeek, closeTo(2, 0.001));
      final before = activityYearOf(log, year: 2025, now: DateTime(2026, 3));
      expect(before.averagePerWeek, 0);
      expect(before.workouts, 0);
    });

    test('a past year averages over all of it', () {
      final log = ActivityLog.of([
        trained(DateTime(2024, 1, 1), 4),
        for (var i = 0; i < 104; i++)
          trained(DateTime(2025, 1, 1 + i * 3), 4, id: 'w$i'),
      ]);
      final year = activityYearOf(log, year: 2025, now: DateTime(2026, 6));
      expect(year.workouts, 104);
      expect(year.averagePerWeek, closeTo(104 / (365 / 7), 0.001));
    });

    test('lists the years from now back to the first workout', () {
      final log = ActivityLog.of([trained(DateTime(2024, 5, 1), 3)]);
      expect(activityYears(log, DateTime(2026, 2)), [2026, 2025, 2024]);
      expect(activityYears(ActivityLog.of(const []), DateTime(2026, 2)), [
        2026,
      ]);
    });
  });

  group('currentWeekRun', () {
    final log = ActivityLog.of([
      trained(DateTime(2026, 11, 17), 3),
      trained(DateTime(2026, 11, 24), 3),
      trained(DateTime(2026, 12, 1), 3),
    ]);

    test('the running week does not break the run before it has a '
        'workout', () {
      expect(currentWeekRun(log, now: DateTime(2026, 12, 9)), 3);
    });

    test('a week without a workout ends it', () {
      expect(currentWeekRun(log, now: DateTime(2026, 12, 16)), 0);
    });

    test('follows the week start of the locale', () {
      // With Sunday weeks, Sunday 6 December starts a new, empty week.
      final sundayLog = ActivityLog.of([trained(DateTime(2026, 12, 5), 3)]);
      expect(
        currentWeekRun(
          sundayLog,
          now: DateTime(2026, 12, 6),
          firstWeekday: DateTime.sunday,
        ),
        1,
      );
      expect(
        currentWeekRun(
          sundayLog,
          now: DateTime(2026, 12, 13),
          firstWeekday: DateTime.sunday,
        ),
        0,
      );
    });
  });
}
