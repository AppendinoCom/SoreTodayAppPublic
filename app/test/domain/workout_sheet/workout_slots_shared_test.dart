import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';

/// The cases the API and the web read too (`fixtures/workout-slots.json`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/workout-slots.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final plan = Routine(
    id: 'plan',
    name: 'Plan',
    slots: [
      for (final slot in shared['plan']! as List<Object?>)
        Slot.fromJson(slot! as Map<String, Object?>),
    ],
  );

  group('the slots of a workout', () {
    for (final raw in shared['cases']! as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      test(c['name']! as String, () {
        final sheets = buildWorkoutSheets(
          plan: plan,
          workout: Workout(
            id: 'w',
            startedAt: DateTime.utc(2026, 12, 22, 9),
            exercises: [
              for (final row
                  in (c['rows']! as List<Object?>).cast<Map<String, Object?>>())
                WorkoutExercise(
                  exerciseId: row['exercise']! as String,
                  slotId: row['slot'] as String?,
                  sets: [
                    LoggedSet(
                      type: SetType.working,
                      index: 0,
                      loggedAt: DateTime.utc(2026, 12, 22, 9, 5),
                      reps: 8,
                    ),
                  ],
                ),
            ],
          ),
        );
        bool hasLogged(ExerciseSheet sheet) =>
            sheet.lines.any((line) => line.logged != null);
        expect([
          for (final sheet in sheets)
            if (sheet.slot != null && !hasLogged(sheet)) sheet.slot!.id,
        ], c['open']);
        expect([
          for (final sheet in sheets)
            if (sheet.isOutsidePlan) sheet.exerciseId,
        ], c['outside']);
      });
    }
  });
}
