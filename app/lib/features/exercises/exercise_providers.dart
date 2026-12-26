import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_providers.dart';
import '../../data/providers.dart';
import '../../domain/model/workout.dart';
import '../../domain/notes/note_order.dart';
import '../../domain/stats/exercise_sessions.dart';
import 'exercise_list_logic.dart';

/// The lifter's notes on one exercise, in the lifter's order: the first
/// is the one a workout shows.
final exerciseNotesProvider = FutureProvider.family<List<ExerciseNote>, String>(
  (ref, exerciseId) async {
    ref.watch(dataEpochProvider);
    final notes = await ref.watch(exerciseRepositoryProvider).notesOf({
      exerciseId,
    });
    return orderedNotes(notes);
  },
);

/// When each exercise was trained last, by its id.
final lastTrainedProvider = Provider<Map<String, DateTime>>(
  (ref) => lastTrained(ref.watch(trainingLogProvider).value ?? const []),
);

/// The exercises ready for browsing and searching, made once for the
/// exercise list and the picker; `null` while they load.
final exerciseIndexProvider = Provider<ExerciseIndex?>((ref) {
  final catalogue = ref.watch(exerciseCatalogueProvider).value;
  if (catalogue == null) return null;
  return ExerciseIndex(
    catalogue.values,
    used: ref.watch(lastTrainedProvider).keys.toSet(),
  );
});
