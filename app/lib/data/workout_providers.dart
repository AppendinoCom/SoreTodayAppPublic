import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'slot_change_repository.dart';
import 'workout_exercise_notes.dart';
import 'workout_session_repository.dart';

final workoutSessionRepositoryProvider = Provider(
  (ref) => WorkoutSessionRepository(ref.watch(databaseProvider)),
);

final slotChangeRepositoryProvider = Provider(
  (ref) => SlotChangeRepository(ref.watch(databaseProvider)),
);

final workoutExerciseNotesProvider = Provider(
  (ref) => WorkoutExerciseNotes(ref.watch(databaseProvider)),
);

/// The Readiness mark of a workout as stored, for the workout screen to
/// reload on (`WorkoutRepository.watchReadiness`).
final workoutMarkProvider = StreamProvider.autoDispose.family<String?, String>(
  (ref, workoutId) =>
      ref.watch(workoutRepositoryProvider).watchReadiness(workoutId),
);
