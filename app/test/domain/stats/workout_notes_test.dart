import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/workout_names.dart';
import 'package:soretoday/domain/stats/workout_notes.dart';

import '../../support/workout_builders.dart';

void main() {
  ProgramPosition place(int week, [String day = 'd1']) =>
      ProgramPosition(programId: 'p', cycle: 1, weekNumber: week, dayId: day);

  ExerciseNote note(
    String exerciseId,
    DateTime at, {
    ProgramPosition? position,
  }) => ExerciseNote(
    exerciseId: exerciseId,
    text: '$exerciseId ${at.day}',
    createdAt: at,
    position: position,
  );

  group('notes of a workout', () {
    final sets = {
      'press': [loggedSet(80, 8)],
      'curl': [loggedSet(12, 12)],
    };

    test('of a program day are those written at the same place', () {
      final workout = workoutOn(DateTime(2026, 3, 2), sets, position: place(2));
      final found = notesOfWorkout(workout, [
        // Written a day late, but for this day of the program.
        note('press', DateTime(2026, 3, 3, 8), position: place(2)),
        // The same calendar day, another week of the program.
        note('curl', DateTime(2026, 3, 2, 13), position: place(1)),
        // No place: the day decides.
        note('curl', DateTime(2026, 3, 2, 14)),
        note('squat', DateTime(2026, 3, 2, 14), position: place(2)),
      ]);
      expect(found.map((n) => n.text), ['press 3', 'curl 2']);
      expect(found.last.position, isNull);
    });

    test('of a free workout are those written that day', () {
      final workout = workoutOn(DateTime(2026, 3, 2), sets);
      final found = notesOfWorkout(workout, [
        note('press', DateTime(2026, 3, 2, 23, 30), position: place(2)),
        note('press', DateTime(2026, 3, 3, 0, 30)),
      ]);
      expect(found.map((n) => n.text), ['press 2']);
    });
  });

  group('the name of a program day', () {
    const program = Program(
      id: 'p',
      name: 'P',
      days: [
        Routine(id: 'd1', name: 'Upper'),
        Routine(id: 'd2', name: 'Lower'),
      ],
      weeks: [
        ProgramWeek(),
        ProgramWeek(dayNames: {'d1': 'Upper (deload)'}),
      ],
    );
    const programs = {'p': program};

    test('is the day’s own, unless the week renames it', () {
      expect(programDayName(programs, place(1)), 'Upper');
      expect(programDayName(programs, place(2)), 'Upper (deload)');
      expect(programDayName(programs, place(2, 'd2')), 'Lower');
      // A week past the end of the program falls back to the day.
      expect(programDayName(programs, place(9)), 'Upper');
    });

    test('is unknown for a free workout, a lost program or a lost day', () {
      expect(programDayName(programs, null), isNull);
      expect(programDayName(const {}, place(1)), isNull);
      expect(programDayName(programs, place(1, 'gone')), isNull);
    });
  });
}
