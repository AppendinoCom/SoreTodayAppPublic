import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/model/planned_set.dart';
import '../../domain/workout_sheet/exercise_completion.dart';

/// The set rows of a workout that hold typed values not ticked yet, per
/// exercise (`ExerciseSheet.key`). Rows on screen keep it current; it is
/// read when the lifter completes an exercise, not watched, so it holds
/// plain values and tells no one of a change.
class SetDrafts {
  final _byExercise = <String, Map<SetPlace, SetDraft>>{};

  /// The drafts of the exercise [sheetKey].
  Map<SetPlace, SetDraft> of(String sheetKey) =>
      Map.unmodifiable(_byExercise[sheetKey] ?? const {});

  /// Whether a row of [sheetKey] that counts (not a warm-up) holds
  /// something entered.
  bool hasEntered(String sheetKey) =>
      _byExercise[sheetKey]?.entries.any(
        (row) => row.key.type != SetType.warmup && !row.value.typed.isEmpty,
      ) ??
      false;

  /// Whether any row of the workout holds something entered.
  bool get hasAny => _byExercise.values.any(
    (rows) => rows.values.any((draft) => !draft.typed.isEmpty),
  );

  /// Keeps [draft] for the row at [place]; `null` forgets the row.
  void put(String sheetKey, SetPlace place, SetDraft? draft) {
    final rows = _byExercise.putIfAbsent(sheetKey, () => {});
    if (draft == null) {
      rows.remove(place);
    } else {
      rows[place] = draft;
    }
    if (rows.isEmpty) _byExercise.remove(sheetKey);
  }

  void clear(String sheetKey) => _byExercise.remove(sheetKey);
}

/// The drafts of the workout with the given id.
final setDraftsProvider = Provider.family<SetDrafts, String>(
  (ref, workoutId) => SetDrafts(),
);
