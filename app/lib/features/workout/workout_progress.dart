import 'workout_view.dart';

/// Whether the workout got further from [before] to [after]: it was
/// finished, or one more exercise is done (all its sets logged, or called
/// complete). What the automatic backup is written after.
bool workoutMovedOn(WorkoutView? before, WorkoutView after) {
  if (before == null || before.workout.id != after.workout.id) return false;
  if (after.isFinished && !before.isFinished) return true;
  return _doneCount(after) > _doneCount(before);
}

int _doneCount(WorkoutView view) =>
    view.sheets.where((sheet) => sheet.isSettled).length;
