import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio.dart';
import '../../domain/cardio/cardio_progress.dart';
import '../../domain/model/week_kind.dart';
import '../../domain/model/workout.dart';
import '../../domain/run/week_kinds.dart';
import '../../domain/stats/records.dart';
import '../../domain/stats/training_sets.dart';
import '../../domain/stats/workout_names.dart';
import '../../domain/stats/workout_notes.dart';

/// A past workout with what the history list says about it.
class HistoryEntry {
  const HistoryEntry({
    required this.workout,
    required this.totals,
    required this.records,
    this.cardio = const CardioTotals(),
    this.dayName,
    this.weekKind = WeekKind.normal,
    this.isCardioOnly = false,
    this.cardioDone,
  });

  final Workout workout;
  final WorkoutTotals totals;

  /// The time and distance of its exercises done as cardio.
  final CardioTotals cardio;

  /// The records it set, by exercise.
  final Map<String, Set<RecordKind>> records;

  /// The name of its program day, or the one a free workout carries;
  /// `null` when it has neither.
  final String? dayName;

  /// The kind of program week it was done in; an intro or a deload week is
  /// marked, and is not read as progress or a step back.
  final WeekKind weekKind;

  /// Every exercise done was cardio: it reads as a session, not as sets.
  final bool isCardioOnly;

  /// How far its structured cardio sessions got; `null` without any.
  final CardioDone? cardioDone;

  int get recordCount =>
      records.values.fold(0, (count, kinds) => count + kinds.length);
}

/// The training log as the history shows it, newest first.
final historyEntriesProvider = Provider<AsyncValue<List<HistoryEntry>>>((ref) {
  final programs = ref.watch(programsProvider).value ?? const {};
  final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
  final distanceIds = distanceExerciseIds(exercises.values);
  final weekKinds = WeekKinds.of(programs.values);
  return ref.watch(trainingLogProvider).whenData((log) {
    final records = recordsByWorkout(log, distanceIds: distanceIds);
    HistoryEntry entryOf(Workout workout) {
      final cardio = cardioOfWorkout(
        workout,
        planOfWorkout(programs, workout),
        distanceIds: distanceIds,
      );
      return HistoryEntry(
        workout: workout,
        totals: WorkoutTotals.of(workout),
        cardio: CardioTotals.ofWorkout(workout, distanceIds: distanceIds),
        records: records[workout.id] ?? const {},
        dayName: workoutTitle(programs, workout),
        weekKind: weekKinds.of(workout.position),
        isCardioOnly: cardio.isCardioOnly,
        cardioDone: cardio.done,
      );
    }

    return [for (final workout in log) entryOf(workout)];
  });
});

/// The notes written during one workout, by exercise id; the latest of an
/// exercise wins.
final workoutNotesProvider =
    FutureProvider.family<Map<String, ExerciseNote>, String>((
      ref,
      workoutId,
    ) async {
      ref.watch(dataEpochProvider);
      final log = await ref.watch(trainingLogProvider.future);
      final workout = log.where((w) => w.id == workoutId).firstOrNull;
      if (workout == null) return const {};
      final notes = await ref.watch(exerciseRepositoryProvider).notesOf({
        for (final exercise in workout.exercises) exercise.exerciseId,
      });
      // Newest first, so the first of an exercise is the one to keep.
      final byExercise = <String, ExerciseNote>{};
      for (final note in notesOfWorkout(workout, notes)) {
        byExercise.putIfAbsent(note.exerciseId, () => note);
      }
      return byExercise;
    });
