import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/app_backup.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/model/workout.dart';

const _position = ProgramPosition(
  programId: 'p',
  cycle: 2,
  weekNumber: 1,
  dayId: 'd1',
);

/// A backup with one of everything, optional fields filled and left out.
final _backup = AppBackup(
  exportedAt: DateTime.utc(2026, 12, 5, 9),
  settings: const {
    'weightUnit': 'lb',
    'timerEnabled': false,
    'timerLowersAudio': true,
    'plates': {
      'bar': 20,
      'plates': [20, 2.5],
    },
  },
  exercises: const [
    Exercise(
      id: 'dip',
      name: 'Dip',
      primaryMuscles: ['Chest'],
      equipment: ['dip-bars'],
      videoUrl: 'https://v/dip',
      substitutionIds: ['press'],
    ),
    Exercise(id: 'press', name: 'Press'),
  ],
  programs: [
    ProgramBackup(
      program: const Program(
        id: 'p',
        name: 'P',
        days: [Routine(id: 'd1', name: 'Day 1')],
        weeks: [
          ProgramWeek(label: 'Block 1'),
          ProgramWeek(),
        ],
      ),
      run: RunState(
        cycle: 2,
        isActive: true,
        startedAt: DateTime.utc(2026, 1, 5),
        pausedAt: DateTime.utc(2026, 11, 30, 8),
      ),
      changes: [
        SlotChange(
          slotId: 'd1.press',
          cycle: 2,
          weekNumber: 1,
          dayId: 'd1',
          patch: const {'exercise': 'dip'},
          changedAt: DateTime.utc(2026, 3, 2),
        ),
        const SlotChange(
          slotId: 'd1.press',
          cycle: 3,
          weekNumber: 1,
          dayId: 'd1',
        ),
      ],
    ),
    const ProgramBackup(
      program: Program(id: 'q', name: 'Never started'),
    ),
  ],
  workouts: [
    Workout(
      id: 'w1',
      startedAt: DateTime.utc(2026, 3, 2, 9),
      completedAt: DateTime.utc(2026, 3, 2, 10),
      position: _position,
      exercises: [
        WorkoutExercise(
          exerciseId: 'dip',
          slotId: 'd1.press',
          sets: [
            LoggedSet(
              type: SetType.warmup,
              index: 0,
              loggedAt: DateTime.utc(2026, 3, 2, 9, 1),
              weight: 20,
              reps: 10,
            ),
            LoggedSet(
              type: SetType.working,
              index: 0,
              loggedAt: DateTime.utc(2026, 3, 2, 9, 5),
              weight: 52.5,
              reps: 8,
              rir: 1,
              restSecondsActual: 95,
              modifiedAt: DateTime.utc(2026, 3, 2, 9, 6),
            ),
          ],
        ),
      ],
    ),
    Workout(
      id: 'w2',
      startedAt: DateTime.utc(2026, 3, 4, 18),
      exercises: [
        WorkoutExercise(
          exerciseId: 'press',
          sets: [
            LoggedSet(
              type: SetType.working,
              index: 0,
              loggedAt: DateTime.utc(2026, 3, 4, 18, 2),
              weightText: 'red band',
              reps: 12,
            ),
          ],
        ),
      ],
    ),
  ],
  notes: [
    ExerciseNote(
      exerciseId: 'dip',
      text: 'L3, ski handle',
      createdAt: DateTime.utc(2026, 3, 2, 9, 30),
      editedAt: DateTime.utc(2026, 3, 3),
      position: _position,
    ),
    ExerciseNote(
      exerciseId: 'press',
      text: 'Elbows in',
      createdAt: DateTime.utc(2026, 3, 4),
    ),
  ],
  progressResets: {'dip': DateTime.utc(2026, 3, 1)},
);

void main() {
  test('a backup survives the round trip through its file', () {
    final text = encodeBackup(_backup);
    final read = decodeBackup(text);
    expect(encodeBackup(read), text);

    expect(read.exportedAt, DateTime.utc(2026, 12, 5, 9));
    expect(read.settings, _backup.settings);
    expect([for (final e in read.exercises) e.id], ['dip', 'press']);
    expect(read.exercises.first.substitutionIds, ['press']);

    final program = read.programs.first;
    expect(program.program.weeks.first.label, 'Block 1');
    expect(program.run!.cycle, 2);
    expect(program.run!.isActive, isTrue);
    expect(program.run!.pausedAt, DateTime.utc(2026, 11, 30, 8));
    expect(program.changes.first.patch, {'exercise': 'dip'});
    expect(program.changes.last.patch, isNull);
    expect(read.programs.last.run, isNull);

    final sets = read.workouts.first.exercises.single.sets;
    expect(read.workouts.first.position!.dayId, 'd1');
    expect(sets.first.type, SetType.warmup);
    expect((sets.last.weight, sets.last.reps, sets.last.rir), (52.5, 8, 1));
    expect(sets.last.restSecondsActual, 95);
    expect(sets.last.modifiedAt, DateTime.utc(2026, 3, 2, 9, 6));
    expect(read.workouts.last.position, isNull);
    expect(read.workouts.last.completedAt, isNull);
    expect(
      read.workouts.last.exercises.single.sets.single.weightText,
      'red band',
    );

    expect(read.notes.first.editedAt, DateTime.utc(2026, 3, 3));
    expect(read.notes.last.position, isNull);
    expect(read.progressResets, {'dip': DateTime.utc(2026, 3, 1)});
  });

  test('the file says what it is and in which version', () {
    final json = jsonDecode(encodeBackup(_backup)) as Map<String, Object?>;
    expect(json['format'], 'soretoday.backup');
    expect(json['version'], backupVersion);
    expect(json['exportedAt'], '2026-12-05T09:00:00.000Z');
    expect(isBackupDocument(json), isTrue);
    expect(isBackupDocument(const {'program': <String, Object?>{}}), isFalse);
    expect(isBackupDocument(const [1, 2]), isFalse);
  });

  test('a summary counts what the backup holds', () {
    final summary = _backup.summary;
    expect(summary.programCount, 2);
    expect(summary.routineCount, _backup.routines.length);
    expect(summary.gymCount, _backup.gyms.length);
    expect(summary.exerciseCount, 2);
    expect(summary.workoutCount, 2);
    expect(summary.setCount, 3);
    expect(summary.noteCount, 2);
    expect(summary.settingCount, 4);
  });

  test('a summary counts routines and gyms', () {
    final summary = AppBackup(
      exportedAt: DateTime.utc(2026, 12, 5),
      routines: [
        RoutineBackup(
          routine: const Routine(id: 'r', name: 'Upper'),
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      ],
      gyms: const [
        Gym(id: 'a', name: 'A'),
        Gym(id: 'b', name: 'B'),
      ],
    ).summary;
    expect(summary.routineCount, 1);
    expect(summary.gymCount, 2);
  });

  test('an empty app gives a backup that reads back empty', () {
    final read = decodeBackup(
      encodeBackup(AppBackup(exportedAt: DateTime.utc(2026))),
    );
    expect(read.programs, isEmpty);
    expect(read.workouts, isEmpty);
    expect(read.settings, isEmpty);
    expect(read.summary.setCount, 0);
  });

  group('what is not a readable backup is turned down', () {
    BackupProblem problemOf(String text) {
      try {
        decodeBackup(text);
      } on BackupFormatException catch (error) {
        return error.problem;
      }
      fail('read without complaint');
    }

    String edited(void Function(Map<String, Object?> json) edit) {
      final json = jsonDecode(encodeBackup(_backup)) as Map<String, Object?>;
      edit(json);
      return jsonEncode(json);
    }

    test('other files', () {
      expect(problemOf('not json'), BackupProblem.notABackup);
      expect(problemOf('[1, 2]'), BackupProblem.notABackup);
      expect(problemOf('{"program": {}}'), BackupProblem.notABackup);
    });

    test('a backup of a newer app', () {
      final newer = edited((json) => json['version'] = backupVersion + 1);
      expect(problemOf(newer), BackupProblem.newerVersion);
    });

    test('a backup with something broken inside', () {
      expect(
        problemOf(edited((json) => json.remove('version'))),
        BackupProblem.damaged,
      );
      expect(
        problemOf(edited((json) => json['workouts'] = 'many')),
        BackupProblem.damaged,
      );
      expect(
        problemOf(edited((json) => json['exportedAt'] = 'yesterday')),
        BackupProblem.damaged,
      );
      expect(
        problemOf(
          edited(
            (json) => (json['exercises']! as List<Object?>).add({'id': 1}),
          ),
        ),
        BackupProblem.damaged,
      );
    });
  });

  test('the file is named by the day of the export', () {
    expect(
      backupFileName(DateTime(2026, 12, 5, 9)),
      'soretoday-backup-2026-12-05.json',
    );
    expect(
      backupFileName(DateTime(2027, 1, 9)),
      'soretoday-backup-2027-01-09.json',
    );
  });
}
