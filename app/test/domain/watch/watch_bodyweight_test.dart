import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/tip.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';
import 'package:soretoday/domain/watch/watch_view_builder.dart';
import 'package:soretoday/domain/workout_sheet.dart';

import 'watch_fixtures.dart';

/// A bodyweight exercise on the watch: no weight, the phone's rep target.
void main() {
  test('the watch starts a bodyweight set at the rep tip, with no weight', () {
    final plan = Routine(
      id: 'd',
      name: 'Pull',
      slots: [
        Slot.fromJson({
          'id': 'd.pullup',
          'exercise': 'pullup',
          'sets': [
            {'reps': '8-12'},
          ],
        }),
      ],
    );
    final sheets = buildWorkoutSheets(
      plan: plan,
      workout: Workout(id: 'w', startedAt: watchStart),
      previous: {
        'pullup': PreviousPerformance(
          at: DateTime.utc(2026, 12, 5),
          sets: [loggedSet(SetType.working, 0, reps: 10)],
        ),
      },
    );
    final workout = buildWatchWorkout(
      workout: Workout(id: 'w', startedAt: watchStart),
      name: 'Pull',
      sheets: sheets,
      exerciseNames: const {'pullup': 'Pull-Up'},
      tips: {
        sheets.single.key: const SlotTips(
          sets: [
            SetTip(
              type: SetType.working,
              index: 0,
              reason: TipReason.aimHigher,
              repsMin: 11,
              repsMax: 11,
              baseReps: 10,
            ),
          ],
        ),
      },
      bodyweight: {sheets.single.key},
      unit: WeightUnit.kg,
    );
    final set = workout.exercises.single.sets.single;
    expect((set.suggested.weight, set.suggested.reps), (null, 11));
    expect(set.last?.reps, 10);
    // No weight anywhere: no weight wheel, only reps.
    expect(workout.exercises.single.crownWeights, isEmpty);
  });
}
