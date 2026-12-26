import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/tips/plausible_sets.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

/// Sessions of one working set each, as (weight, reps), a day apart.
List<PreviousPerformance> _sessions(List<(num?, int?)> sets) => [
  for (final (day, (weight, reps)) in sets.indexed)
    session(day + 1, [logged(0, weight, reps, daysAgo: day + 1)]),
];

List<(num?, int?)> _kept(List<PreviousPerformance> sessions) => [
  for (final session in withoutOutliers(sessions))
    for (final set in session.sets) (set.weight, set.reps),
];

void main() {
  group('a set no lifter could have done', () {
    test('a weighted set of more than 100 reps, even alone', () {
      expect(_kept(_sessions([(999, 999)])), isEmpty);
      expect(_kept(_sessions([(20, 100)])), [(20, 100)]);
    });

    test('three times heavier than the median of the others', () {
      final sessions = _sessions([(97, 10), (97, 11), (95, 10), (300, 8)]);

      expect(_kept(sessions), [(97, 10), (97, 11), (95, 10)]);
    });

    test('three times the median reps, once over 30', () {
      final sessions = _sessions([
        (85, 10),
        (85, 10),
        (85, 12),
        (99, 99),
        (60, 25),
      ]);

      expect(_kept(sessions), [(85, 10), (85, 10), (85, 12), (60, 25)]);
    });

    test('is judged among sets of its own kind only', () {
      // Warm-ups are light; the working sets are not outliers against them.
      final sessions = [
        for (var day = 1; day <= 4; day++)
          session(day, [
            logged(0, 20, 10, type: SetType.warmup, daysAgo: day),
            logged(0, 100, 8, daysAgo: day),
          ]),
      ];

      expect(withoutOutliers(sessions), same(sessions));
    });
  });

  group('a real set stays', () {
    test('when too few others are known to judge it', () {
      final sessions = _sessions([(20, 10), (20, 10), (80, 10)]);

      expect(withoutOutliers(sessions), same(sessions));
    });

    test('a bodyweight set of many reps, as the lifter always does', () {
      final sessions = _sessions([
        (null, 150),
        (null, 140),
        (null, 160),
        (null, 155),
      ]);

      expect(withoutOutliers(sessions), same(sessions));
    });

    test('a lifter who got much stronger over time', () {
      final sessions = _sessions([(40, 10), (60, 8), (80, 8), (100, 6)]);

      expect(withoutOutliers(sessions), same(sessions));
    });

    test('the stored session keeps its other facts', () {
      final sessions = [
        PreviousPerformance(
          at: now,
          sets: [logged(0, 999, 999), logged(1, 50, 8)],
          weekKind: WeekKind.intro,
          madeLighter: true,
        ),
      ];

      final kept = withoutOutliers(sessions).single;

      expect(kept.sets.single.weight, 50);
      expect(kept.weekKind, WeekKind.intro);
      expect(kept.madeLighter, isTrue);
      expect(sessions.single.sets, hasLength(2));
    });
  });

  test('the best earlier set and the reference skip the outlier', () {
    final history = ExerciseHistory(
      sessions: _sessions([(50, 10), (52.5, 8), (55, 8), (999, 999)]),
    );

    expect(history.best(SetType.working, 0)!.weight, 55);
    expect(history.counted.expand((s) => s.sets), hasLength(3));
  });
}
