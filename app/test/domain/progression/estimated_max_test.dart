import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/progression/estimated_max.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/domain/tips/tip_history.dart';
import 'package:soretoday/domain/tips/weight_grid.dart';

import '../../support/workout_builders.dart';

final _now = DateTime.utc(2026, 6, 30, 18);

PreviousPerformance _session(
  int daysAgo,
  num weight,
  int reps, {
  SetType type = SetType.working,
}) => PreviousPerformance(
  at: _now.subtract(Duration(days: daysAgo)),
  sets: [loggedSet(weight, reps, type: type)],
);

double? _recent(List<PreviousPerformance> sessions, {int? resetDaysAgo}) =>
    recentMax(
      ExerciseHistory(
        sessions: sessions,
        resetAt: resetDaysAgo == null
            ? null
            : _now.subtract(Duration(days: resetDaysAgo)),
      ),
      now: _now,
    );

void main() {
  group('bestEstimatedMax', () {
    test('names the best set and the day it was done', () {
      final sessions = sessionsOf('squat', [
        workoutOn(DateTime(2026, 3, 2), {
          'squat': [loggedSet(100, 5), loggedSet(100, 4, index: 1)],
        }),
        workoutOn(DateTime(2026, 3, 9), {
          'squat': [loggedSet(120, 8, type: SetType.warmup), loggedSet(105, 3)],
        }),
      ]);

      final best = bestEstimatedMax(sessions)!;

      // 100 x 5 is worth 116.7; 105 x 3 only 115.5; the warm-up does not
      // count.
      expect(best.estimate, closeTo(116.67, 0.01));
      expect((best.weight, best.reps), (100, 5));
      expect(best.at, DateTime(2026, 3, 2, 12));
      expect(best.workoutId, 'w-2026-03-02');
    });

    test('no estimate above 12 reps, without a weight or from a single', () {
      final sessions = sessionsOf('squat', [
        workoutOn(DateTime(2026, 3, 2), {
          'squat': [loggedSet(60, 13), loggedSet(null, 8, index: 1)],
        }),
      ]);
      expect(bestEstimatedMax(sessions), isNull);

      final single = sessionsOf('squat', [
        workoutOn(DateTime(2026, 3, 2), {
          'squat': [loggedSet(140, 1)],
        }),
      ]);
      expect(bestEstimatedMax(single)!.estimate, 140);
    });
  });

  test('of equal estimates the first one, however the sessions come', () {
    final sessions = sessionsOf('squat', [
      workoutOn(DateTime(2026, 3, 2), {
        'squat': [loggedSet(100, 5), loggedSet(100, 5, index: 1)],
      }),
      workoutOn(DateTime(2026, 3, 9), {
        'squat': [loggedSet(100, 5)],
      }),
    ]);

    for (final order in [sessions, sessions.reversed]) {
      expect(bestEstimatedMax(order)!.at, DateTime(2026, 3, 2, 12));
    }
    expect(bestEstimatedMax(const []), isNull);
  });

  group('recentMax', () {
    test('the best of the last 120 days', () {
      expect(
        _recent([_session(130, 200, 1), _session(119, 140, 1)]),
        140,
        reason: 'an older best no longer counts',
      );
      expect(_recent([_session(120, 140, 1)]), isNull);
      expect(
        _recent([_session(3, 100, 10), _session(9, 120, 1)]),
        closeTo(133.33, 0.01),
      );
    });

    test('nothing without a set to estimate from', () {
      expect(_recent(const []), isNull);
      expect(_recent([_session(3, 60, 13)]), isNull);
      expect(_recent([_session(3, 60, 5, type: SetType.warmup)]), isNull);
    });

    test('nothing before the new reference', () {
      expect(
        _recent([
          _session(30, 150, 1),
          _session(10, 120, 1),
          _session(3, 110, 1),
        ], resetDaysAgo: 5),
        120,
      );
    });
  });

  group('the calculator', () {
    test('one-rep max of a set, nothing past 12 reps', () {
      expect(oneRepMaxOf(100, 10), closeTo(133.33, 0.01));
      expect(oneRepMaxOf(100, 13), isNull);
      expect(oneRepMaxOf(0, 5), isNull);
      expect(oneRepMaxOf(140, 1), 140);
      expect(oneRepMaxOf(100, 0), isNull);
    });

    test('loads for 1 to 12 reps, on the lifter\'s steps', () {
      final table = loadTable(100, const WeightGrid(WeightUnit.kg));

      expect(table, hasLength(12));
      expect(table.first, (reps: 1, weight: 100.0));
      // 100 / (1 + 5/30) = 85.7
      expect(table[4], (reps: 5, weight: 85.0));
      expect(table.last.reps, 12);

      final pounds = loadTable(100, const WeightGrid(WeightUnit.lb));
      expect(WeightUnit.lb.fromKg(pounds[4].weight), 190);
    });
  });
}
