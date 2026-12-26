import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';

/// A day of incline press (a warm-up, two working sets, RIR on the second)
/// and curls without a plan for their reps.
final watchPlan = Routine(
  id: 'd1',
  name: 'Push A',
  slots: [
    Slot.fromJson({
      'id': 'd1.press',
      'exercise': 'press',
      'warmups': [
        {'reps': '8', 'rest': 30},
      ],
      'sets': [
        {'reps': '6-8', 'rest': 120},
        {'reps': '6-8', 'rir': 2, 'rest': 120},
      ],
    }),
    const Slot(
      id: 'd1.curl',
      exerciseId: 'curl',
      sets: [PlannedSet(), PlannedSet()],
    ),
  ],
);

final watchStart = DateTime.utc(2026, 12, 9, 17);

LoggedSet loggedSet(
  SetType type,
  int index, {
  num? weight,
  int? reps,
  DateTime? at,
  DateTime? modifiedAt,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: at ?? watchStart.add(Duration(minutes: index + 1)),
  modifiedAt: modifiedAt,
  weight: weight,
  reps: reps,
);

/// The sheets of the day with [logged] press sets in this workout; last
/// time's press was 30 × 9 and 30 × 7, curls 12 × 10 and 12 × 9.
List<ExerciseSheet> watchSheets({
  List<LoggedSet> logged = const [],
  bool finished = false,
  DateTime? pressCompletedAt,
}) => buildWorkoutSheets(
  plan: watchPlan,
  workout: Workout(
    id: 'w1',
    startedAt: watchStart,
    completedAt: finished ? watchStart.add(const Duration(hours: 1)) : null,
    exercises: [
      if (logged.isNotEmpty)
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 'd1.press',
          sets: logged,
          completedAt: pressCompletedAt,
        ),
    ],
  ),
  previous: {
    'press': PreviousPerformance(
      at: DateTime.utc(2026, 12, 5),
      sets: [
        loggedSet(SetType.working, 0, weight: 30, reps: 9),
        loggedSet(SetType.working, 1, weight: 30, reps: 7),
      ],
    ),
    'curl': PreviousPerformance(
      at: DateTime.utc(2026, 12, 5),
      sets: [
        loggedSet(SetType.working, 0, weight: 12, reps: 10),
        loggedSet(SetType.working, 1, weight: 12, reps: 9),
      ],
    ),
  },
);
