import type { Workout } from '../../api/types';
import { ExercisePicker } from '../../editor/ExercisePicker';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import type { SetUnits } from './setForm';
import { WorkoutSetModal, type SetModalTarget } from './WorkoutSetModal';
import { t } from '../../text/text';

export function WorkoutDetailDialogs({
  workout,
  pickerOpen,
  onClosePicker,
  onPickExercise,
  setTarget,
  targetName,
  units,
  onCloseSet,
  deleteOpen,
  deleting,
  onCancelDelete,
  onConfirmDelete,
}: {
  workout: Pick<Workout, 'id' | 'completed_at'>;
  pickerOpen: boolean;
  onClosePicker: () => void;
  onPickExercise: (exercise: { id: string }) => void;
  setTarget: SetModalTarget | null;
  targetName: string;
  units: SetUnits;
  onCloseSet: () => void;
  deleteOpen: boolean;
  deleting: boolean;
  onCancelDelete: () => void;
  onConfirmDelete: () => void;
}) {
  return (
    <>
      <ExercisePicker
        open={pickerOpen}
        title={t('Choose the exercise for the new set')}
        onClose={onClosePicker}
        onPick={onPickExercise}
      />
      <WorkoutSetModal
        open={setTarget !== null}
        workoutId={workout.id}
        completedAt={workout.completed_at}
        target={setTarget}
        exerciseName={targetName}
        units={units}
        onClose={onCloseSet}
      />
      <ConfirmDialog
        open={deleteOpen}
        title={t('Delete workout?')}
        body={t(
          'The workout and every set logged in it will be deleted on every device. This cannot be undone.',
        )}
        confirmLabel={t('Delete workout')}
        danger
        busy={deleting}
        onCancel={onCancelDelete}
        onConfirm={onConfirmDelete}
      />
    </>
  );
}
