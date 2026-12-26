import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/week_kinds.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/weekly_progress.dart';

import '../../support/shared_sheets.dart';
import '../tips/tips_support.dart';

/// The cases the API and the web read too (`fixtures/weekly-progress.json`).
void main() {
  final plan = Routine(
    id: 'd1',
    name: 'Push',
    slots: [
      Slot(id: 's', exerciseId: 'bench', sets: [work('6-8'), work('6-8')]),
    ],
  );
  ProgramPosition? position(Object? json) {
    if (json == null) return null;
    final at = json as Map<String, Object?>;
    return ProgramPosition(
      programId: 'p',
      cycle: at['cycle']! as int,
      weekNumber: at['week']! as int,
      dayId: at['day']! as String,
    );
  }

  Workout workout(int order, ProgramPosition? at, Object? weights) => Workout(
    id: 'w$order',
    startedAt: now.subtract(Duration(days: 30 - order)),
    position: at,
    exercises: [
      WorkoutExercise(
        exerciseId: 'bench',
        slotId: 's',
        sets: [
          for (final (index, weight)
              in (weights! as List<Object?>).cast<num?>().indexed)
            if (weight != null) logged(index, weight, 8),
        ],
      ),
    ],
  );

  for (final each in casesOf(sharedFixture('weekly-progress'))) {
    test(each['name']! as String, () {
      final at = position(each['now']);
      final earlier = casesOf(each, 'earlier');
      final today = workout(20, at, each['today']);
      final progress = weeklyProgressOf(
        buildWorkoutSheets(plan: plan, workout: today).single,
        position: at,
        earlier: [
          for (final (order, day) in earlier.indexed)
            workout(order, position(day), day['weights']),
        ],
        weekKinds: WeekKinds.of([
          Program.fromJson({
            'id': 'p',
            'name': 'Program',
            'days': <Object?>[],
            'weeks': each['weeks'],
          }),
        ]),
      );
      expect(
        progress == null
            ? null
            : {
                'week': progress.previousWeek,
                'weight': progress.previousWeight,
                'kind': progress.weekKind.name,
                'percent': progress.percent,
              },
        each['then'],
      );
    });
  }
}
