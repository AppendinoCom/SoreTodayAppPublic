import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/workout_providers.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/exercise_completion.dart';
import '../../domain/workout_sheet/sheet_progress.dart';
import 'set_drafts.dart';
import 'workout_view.dart';

/// Calling an exercise done before all of its planned sets are logged
/// ("Complete exercise"), and taking that back.
///
/// What was done is kept and nothing more: the logged sets, and the sets
/// the lifter entered values into without ticking them (see
/// [setsToLogOnCompletion]). The open sets stay unlogged; the exercise
/// remembers when it was completed (`WorkoutExercise.completedAt`), so it
/// reads as done and asks for nothing more.
///
/// In a superset only the completed exercise is closed: the others go on,
/// their rounds passing it over as they pass over a skipped one.
mixin WorkoutCompletionActions on AsyncNotifier<WorkoutView> {
  String get workoutId;

  /// Runs a write after the ones before it and lays the workout out again.
  Future<void> write(Future<void> Function() change);

  /// Opens the card of [key] and closes the others.
  void open(String? key);

  Future<void> logSet(
    ExerciseSheet sheet,
    SetLine line,
    SetEntry entry, {
    DateTime? at,
    bool startsRest = true,
  });

  /// Completes [sheet] now (or [at]) with what was done of it, and moves on
  /// to the next exercise. [logsEntered] off (a completion from the watch)
  /// leaves values typed on the phone and not ticked out of it.
  Future<void> completeExercise(
    ExerciseSheet sheet, {
    DateTime? at,
    bool logsEntered = true,
  }) async {
    final drafts = ref.read(setDraftsProvider(workoutId));
    final now = at ?? ref.read(clockProvider)();
    if (logsEntered) {
      final entered = setsToLogOnCompletion(sheet, drafts.of(sheet.key));
      for (final (line, entry) in entered) {
        await logSet(sheet, line, entry, at: now, startsRest: false);
      }
    }
    drafts.clear(sheet.key);
    if (!ref.mounted) return;
    // The entered sets may have been the last ones: then the exercise is
    // simply complete, with nothing left undone to remember.
    final after = state.value?.sheetOf(sheet.key) ?? sheet;
    if (!after.isComplete) await _setCompletedAt(sheet, now);
    final view = state.value;
    if (view == null || !ref.mounted) return;
    open(nextSheetKey(view.sheets, sheet.key));
  }

  /// Takes a completion back: the open sets of [sheet] are to do again.
  Future<void> reopenExercise(ExerciseSheet sheet) async {
    await _setCompletedAt(sheet, null);
    if (ref.mounted) open(sheet.key);
  }

  Future<void> _setCompletedAt(ExerciseSheet sheet, DateTime? at) => write(
    () => ref
        .read(workoutSessionRepositoryProvider)
        .setCompletedAt(
          workoutId,
          exerciseId: sheet.exerciseId,
          slotId: sheet.slotId,
          completedAt: at,
        ),
  );
}
