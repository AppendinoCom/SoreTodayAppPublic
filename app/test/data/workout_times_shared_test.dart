import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../support/test_database.dart';

/// The cases the API reads too (`fixtures/workout-times.json`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/workout-times.json').readAsStringSync(),
  ) as Map<String, Object?>;
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  DateTime at(Object? moment) => DateTime.parse(moment! as String);

  group('correcting the times of a workout', () {
    for (final raw in shared['cases']! as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      final change = c['change']! as Map<String, Object?>;
      final after = c['after']! as Map<String, Object?>;
      test(c['name']! as String, () async {
        final workouts = WorkoutRepository(db);
        await workouts.saveAll([
          Workout(
            id: 'w',
            startedAt: at(c['startedAt']),
            completedAt: at(c['completedAt']),
            pausedSeconds: c['pausedSeconds']! as int,
            exercises: [
              WorkoutExercise(
                exerciseId: 'squat',
                sets: [
                  for (final (i, moment)
                      in (c['setsLoggedAt']! as List<Object?>).indexed)
                    LoggedSet(
                      type: SetType.working,
                      index: i,
                      loggedAt: at(moment),
                      reps: 5,
                    ),
                ],
              ),
            ],
          ),
        ]);

        await workouts.setTimes(
          'w',
          startedAt: at(change['startedAt']),
          duration: Duration(seconds: change['durationSeconds']! as int),
        );

        final moved = (await workouts.find('w'))!;
        expect(moved.startedAt.isAtSameMomentAs(at(change['startedAt'])), true);
        expect(
          moved.completedAt!.isAtSameMomentAs(at(after['completedAt'])),
          true,
        );
        expect(moved.pausedSeconds, after['pausedSeconds']);
        expect([
          for (final set in moved.exercises.single.sets)
            set.loggedAt.toUtc().toIso8601String(),
        ], after['setsLoggedAt']);
      });
    }
  });
}
