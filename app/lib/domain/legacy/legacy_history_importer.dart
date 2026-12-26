import '../model/program.dart';
import '../model/slot_change.dart';
import '../model/workout.dart';
import 'legacy_changes.dart';
import 'legacy_index.dart';
import 'legacy_program_importer.dart';
import 'legacy_workouts.dart';

/// Everything a SoreToday v2 export ("Export progress") holds, converted.
class LegacyHistory {
  const LegacyHistory({
    required this.program,
    required this.workouts,
    required this.notes,
    required this.changes,
    required this.progressResets,
    required this.cycle,
    required this.warnings,
  });

  /// The exported program, with the lifter's custom exercises added to its
  /// catalogue.
  final Program program;
  final List<Workout> workouts;
  final List<ExerciseNote> notes;

  /// Swaps and custom exercises applied to the run.
  final List<SlotChange> changes;

  /// Exercise id to the moment the lifter restarted its progress baseline.
  final Map<String, DateTime> progressResets;

  /// The cycle the run is in.
  final int cycle;
  final List<String> warnings;
}

/// Converts a v2 export file: program, training log, notes, swaps.
///
/// App settings (units, timer, plates) are not part of the result yet.
LegacyHistory importLegacyExport(Map<String, Object?> export) {
  final imported = importLegacyProgram(
    export['program']! as Map<String, Object?>,
  );
  final warnings = [...imported.warnings];
  final index = LegacyIndex(imported.program);
  final changes = importLegacyChanges(
    export['exerciseAlternatives'],
    index,
    warnings,
  );
  final workouts = importLegacyWorkouts(export, index, changes, warnings);
  final notes = _notes(export['exerciseNotes'], index);
  final resets = _progressResets(export['logs'], index);
  return LegacyHistory(
    program: imported.program.withExercises([
      ...imported.program.exercises,
      ...index.extras.values,
    ]),
    workouts: workouts,
    notes: notes,
    changes: changes,
    progressResets: resets,
    cycle: (export['cycleCount'] as num?)?.toInt() ?? 1,
    warnings: warnings,
  );
}

List<ExerciseNote> _notes(Object? exerciseNotes, LegacyIndex index) {
  final byExercise = (exerciseNotes as Map<String, Object?>?) ?? const {};
  return [
    for (final MapEntry(key: name, value: notes) in byExercise.entries)
      for (final note in (notes! as List<Object?>).cast<Map<String, Object?>>())
        ExerciseNote(
          exerciseId: index.exerciseIdOf(name),
          text: note['text']! as String,
          createdAt: DateTime.parse(note['date']! as String),
          editedAt: note['editedAt'] == null
              ? null
              : DateTime.parse(note['editedAt']! as String),
          position: _position(note, index),
        ),
  ];
}

ProgramPosition? _position(Map<String, Object?> note, LegacyIndex index) {
  final dayId = index.dayIdOf(note['day']);
  final week = LegacyIndex.weekNumberOf(note['week']);
  if (dayId == null || week == null) return null;
  return ProgramPosition(
    programId: index.program.id,
    cycle: (note['cycle'] as num?)?.toInt() ?? 1,
    weekNumber: week,
    dayId: dayId,
  );
}

/// v2 marked a new progress baseline on the log rows of the exercise.
Map<String, DateTime> _progressResets(Object? logs, LegacyIndex index) {
  final resets = <String, DateTime>{};
  final byExercise = (logs as Map<String, Object?>?) ?? const {};
  for (final MapEntry(key: name, value: rows) in byExercise.entries) {
    for (final row in (rows! as List<Object?>).cast<Map<String, Object?>>()) {
      final resetAt = row['progressReferenceResetAt'] as String?;
      if (resetAt == null) continue;
      final moment = DateTime.parse(resetAt);
      final id = index.exerciseIdOf(name);
      final latest = resets[id];
      if (latest == null || moment.isAfter(latest)) resets[id] = moment;
    }
  }
  return resets;
}
