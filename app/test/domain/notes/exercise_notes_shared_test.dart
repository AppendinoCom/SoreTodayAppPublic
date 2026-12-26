import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/notes/note_order.dart';
import 'package:soretoday/domain/stats/workout_notes.dart';

/// The notes on exercises as the app and the API keep them, over the shared
/// cases of `fixtures/exercise-notes.json` (`exercise-notes.shared.test.ts`
/// in the API).
typedef Json = Map<String, dynamic>;

DateTime _at(Object? day) => DateTime(2026, 12, day! as int, 9);

ProgramPosition? _place(Object? json) => switch (json) {
  final Json place => ProgramPosition(
    programId: place['program'] as String,
    cycle: place['cycle'] as int,
    weekNumber: place['week'] as int,
    dayId: place['day'] as String,
  ),
  _ => null,
};

ExerciseNote _note(Object? json) {
  final note = json! as Json;
  return ExerciseNote(
    exerciseId: note['exercise'] as String? ?? 'bench',
    text: note['id'] as String,
    createdAt: _at(note['at']),
    position: _place(note['position']),
    sortOrder: note['order'] as int?,
  );
}

void main() {
  final cases = jsonDecode(
    File('../fixtures/exercise-notes.json').readAsStringSync(),
  ) as Json;
  List<Json> of(String kind) => (cases[kind] as List).cast<Json>();

  for (final entry in of('order')) {
    test('order: ${entry['name']}', () {
      final notes = (entry['notes'] as List).map(_note);
      expect([for (final n in orderedNotes(notes)) n.text], entry['expected']);
    });
  }

  for (final entry in of('place')) {
    test('place: ${entry['name']}', () {
      final stored = (entry['notes'] as List).map(_note).toList();
      final want = [
        for (final id in entry['want'] as List)
          stored.firstWhere((note) => note.text == id),
      ];
      final saved = notesToPlace(want, stored);
      expect({for (final n in saved) n.text: n.sortOrder}, entry['placed']);
    });
  }

  for (final entry in of('workout')) {
    test('workout: ${entry['name']}', () {
      final workout = Workout(
        id: 'w',
        startedAt: _at(entry['day']),
        position: _place(entry['position']),
        exercises: [
          for (final id in entry['exercises'] as List)
            WorkoutExercise(exerciseId: id as String),
        ],
      );
      final own = notesOfWorkout(workout, (entry['notes'] as List).map(_note));
      expect([for (final n in own) n.text], entry['expected']);
    });
  }
}
