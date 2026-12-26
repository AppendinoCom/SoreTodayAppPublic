import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

/// A bodyweight exercise done with no added weight: more reps is progress.
void main() {
  SlotTips bodyweight(
    ExerciseHistory history, {
    DateTime? lastTrainedAt,
    WeekEffort week = WeekEffort.none,
  }) => suggestSets(
    plan: plan(['8-12', '8-12']),
    grid: kgGrid,
    now: now,
    history: history,
    lastTrainedAt: lastTrainedAt,
    week: week,
    isBodyweight: true,
  );

  final noWeight = ExerciseHistory(
    sessions: [
      session(3, [
        logged(0, null, 10, daysAgo: 3),
        logged(1, 0, 9, daysAgo: 3),
      ]),
    ],
  );

  test('aims for one rep more than the best reps without weight', () {
    final tips = bodyweight(noWeight);
    final first = tips.of(SetType.working, 0)!;
    expect(first.weight, isNull);
    expect((first.repsMin, first.repsMax), (11, 11));
    expect(first.reason, TipReason.aimHigher);
    expect(first.baseReps, 10);
    // A weight of 0 typed by hand is bodyweight too.
    expect(tips.of(SetType.working, 1)!.repsMax, 10);
  });

  test('more reps last time raises the target, past the top of the range', () {
    final history = ExerciseHistory(
      sessions: [
        session(10, [logged(0, null, 10, daysAgo: 10)]),
        session(3, [logged(0, null, 13, daysAgo: 3)]),
      ],
    );
    expect(bodyweight(history).of(SetType.working, 0)!.repsMax, 14);
  });

  test('without the bodyweight mark a set with no weight gets no tip', () {
    final tips = tipsFor(plan(['8-12', '8-12']), history: noWeight);
    expect(tips.of(SetType.working, 0), isNull);
  });

  test('after a break it asks for the same reps again', () {
    final tips = bodyweight(
      noWeight,
      lastTrainedAt: now.subtract(const Duration(days: 20)),
    );
    final first = tips.of(SetType.working, 0)!;
    expect((first.reason, first.repsMax), (TipReason.afterBreak, 10));
  });

  test('a deload week asks for nothing more', () {
    final tips = bodyweight(
      noWeight,
      week: const WeekEffort(kind: WeekKind.deload),
    );
    expect(tips.of(SetType.working, 0), isNull);
  });

  test('with added weight last time the weighted rules apply', () {
    final tips = bodyweight(lastTime([(10, 12), (10, 10)]));
    final first = tips.of(SetType.working, 0)!;
    expect(first.weight, greaterThan(10));
    expect(first.reason, TipReason.historyIncrease);
  });
}
