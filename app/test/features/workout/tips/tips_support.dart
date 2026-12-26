import 'dart:convert';

import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../workout_harness.dart';

/// One working set of an earlier workout.
LoggedSet earlierSet(int index, num weight, int reps, DateTime at) => LoggedSet(
  type: SetType.working,
  index: index,
  loggedAt: at.add(Duration(minutes: 5 * (index + 1))),
  weight: weight,
  reps: reps,
);

/// Seeds a workout [daysAgo] days (and an hour) before the harness'
/// workout: Bench press
/// 80 kg × 8 (the top of its 6-8) and 75 kg × 9 (inside its 8-10), and
/// Cable fly 40 kg × 12 (the top of its 10-12).
Future<void> seedEarlierWorkout(WorkoutHarness h, {int daysAgo = 3}) {
  final at = WorkoutHarness.start.subtract(Duration(days: daysAgo, hours: 1));
  return h.workouts.saveAll([
    Workout(
      id: 'earlier',
      startedAt: at,
      completedAt: at.add(const Duration(hours: 1)),
      exercises: [
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 's.press',
          sets: [earlierSet(0, 80, 8, at), earlierSet(1, 75, 9, at)],
        ),
        WorkoutExercise(
          exerciseId: 'fly',
          slotId: 's.fly',
          sets: [earlierSet(0, 40, 12, at)],
        ),
      ],
    ),
  ]);
}

/// Turns the day of the harness' program into a deload: its first week is
/// named one and both working sets of Bench press aim for RIR 3.
Future<void> makeBenchPressADeload(WorkoutHarness h) {
  final json =
      jsonDecode(jsonEncode(testProgram.toJson())) as Map<String, Object?>;
  final day = (json['days']! as List<Object?>).first! as Map<String, Object?>;
  final press = (day['slots']! as List<Object?>).first! as Map<String, Object?>;
  for (final set in press['sets']! as List<Object?>) {
    (set! as Map<String, Object?>)['rir'] = 3;
  }
  final weeks = json['weeks']! as List<Object?>;
  weeks[0] = {...weeks[0]! as Map<String, Object?>, 'label': 'Deload'};
  return ProgramRepository(h.db).save(Program.fromJson(json));
}
