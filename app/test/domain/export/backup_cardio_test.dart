import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/app_backup.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

final _backup = AppBackup(
  exportedAt: DateTime.utc(2026, 12, 6, 9),
  settings: const {'distanceUnit': 'mi', 'effortScale': 'rpe'},
  exercises: const [
    Exercise(id: 'run', name: 'Run', inputMode: SetInputMode.distance),
  ],
  routines: [
    RoutineBackup(
      routine: const Routine(
        id: 'r',
        name: 'Easy run',
        slots: [
          Slot(
            id: 's',
            exerciseId: 'run',
            inputMode: SetInputMode.distance,
            sets: [PlannedSet(seconds: 1800, meters: 5000, rir: 3)],
          ),
        ],
      ),
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    ),
  ],
  workouts: [
    Workout(
      id: 'w',
      startedAt: DateTime.utc(2026, 12, 2, 7),
      exercises: [
        WorkoutExercise(
          exerciseId: 'run',
          sets: [
            LoggedSet(
              type: SetType.working,
              index: 0,
              loggedAt: DateTime.utc(2026, 12, 2, 7, 30),
              seconds: 1530,
              meters: 5200,
            ),
          ],
        ),
      ],
    ),
  ],
);

void main() {
  test('a run keeps its time, distance and targets through a backup', () {
    final text = encodeBackup(_backup);
    final read = decodeBackup(text);
    expect(encodeBackup(read), text);

    final set = read.workouts.single.exercises.single.sets.single;
    expect((set.seconds, set.meters), (1530, 5200));
    final slot = read.routines.single.routine.slots.single;
    expect(slot.inputMode, SetInputMode.distance);
    final planned = slot.sets.single;
    expect((planned.seconds, planned.meters, planned.rir), (1800, 5000, 3));
    expect(read.exercises.single.inputMode, SetInputMode.distance);
    expect(read.settings, {'distanceUnit': 'mi', 'effortScale': 'rpe'});
  });

  test('the new fields are written under their own names', () {
    final json = jsonEncode(backupToJson(_backup));
    expect(json, contains('"meters":5200'));
    expect(json, contains('"seconds":1800'));
    expect(json, contains('"input":"distance"'));
  });

  test('a backup from before cardio reads with no distances', () {
    final older = jsonDecode(encodeBackup(_backup)) as Map<String, Object?>;
    // What an older app wrote: the same set without a distance.
    final text = jsonEncode(older).replaceAll(',"meters":5200', '');
    final set = decodeBackup(text).workouts.single.exercises.single.sets.single;
    expect(set.seconds, 1530);
    expect(set.meters, isNull);
  });
}
