import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useEffect, useState } from 'react';
import type { LoggedSet } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { fromLocalInput } from '../../lib/format';
import { Modal } from '../../ui/Overlay';
import { useNotice } from '../../ui/Notice';
import { SetTopFields, SetValueFields } from './SetFields';
import { emptySetForm, formOfSet, setFieldsOf, type SetFormState, type SetUnits } from './setForm';
import { t } from '../../text/text';

export type SetModalTarget =
  | { mode: 'new'; exerciseId: string; workoutExerciseId: string | null; slotId?: string }
  | { mode: 'edit'; set: LoggedSet; exerciseName: string };

interface WorkoutSetModalProps {
  open: boolean;
  workoutId: string;
  completedAt: string | null;
  target: SetModalTarget | null;
  exerciseName: string;
  units: SetUnits;
  onClose: () => void;
}

function useSetSave(
  workoutId: string,
  target: SetModalTarget | null,
  form: SetFormState,
  units: SetUnits,
  onClose: () => void,
) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: async () => {
      if (!target) throw new Error(t('No set selected'));
      if (target.mode === 'edit')
        return api.patch(`/v1/sets/${target.set.id}`, setFieldsOf(form, units, target.set));
      return api.post(`/v1/workouts/${workoutId}/sets`, {
        exercise_id: target.exerciseId,
        ...(target.workoutExerciseId ? { workout_exercise_id: target.workoutExerciseId } : {}),
        ...(target.slotId !== undefined && { slot_id: target.slotId }),
        ...(form.loggedAt ? { logged_at: fromLocalInput(form.loggedAt) } : {}),
        ...setFieldsOf(form, units),
      });
    },
    onSuccess: async () => {
      notice.show(target?.mode === 'edit' ? t('Set updated') : t('Set logged'));
      await queryClient.invalidateQueries({ queryKey: ['workout', workoutId] });
      await queryClient.invalidateQueries({ queryKey: ['workouts'] });
      await queryClient.invalidateQueries({ queryKey: ['sync-overview'] });
      onClose();
    },
    onError: (error) => notice.error(error),
  });
}

export function WorkoutSetModal({
  open,
  workoutId,
  completedAt,
  target,
  exerciseName,
  units,
  onClose,
}: WorkoutSetModalProps) {
  const [form, setForm] = useState<SetFormState>(emptySetForm());
  useEffect(() => {
    if (open && target)
      setForm(target.mode === 'edit' ? formOfSet(target.set, units) : emptySetForm(completedAt));
  }, [open, target, completedAt, units.unit, units.effort]);
  const save = useSetSave(workoutId, target, form, units, onClose);
  const title =
    target?.mode === 'edit'
      ? t('Edit set · {exerciseName}', { exerciseName })
      : t('Log set · {exerciseName}', { exerciseName });
  const change = (patch: Partial<SetFormState>) => setForm((current) => ({ ...current, ...patch }));
  return (
    <Modal
      open={open && target !== null}
      title={title}
      onClose={onClose}
      footer={
        <>
          <button
            type="button"
            className="btn btn-secondary"
            onClick={onClose}
            disabled={save.isPending}
          >
            {t('Cancel')}
          </button>
          <button
            type="button"
            className="btn btn-primary"
            onClick={() => save.mutate()}
            disabled={save.isPending}
          >
            {save.isPending ? t('Saving…') : target?.mode === 'edit' ? t('Save set') : t('Log set')}
          </button>
        </>
      }
    >
      <div className="space-y-4">
        <SetTopFields form={form} isNew={target?.mode === 'new'} onChange={change} />
        <SetValueFields form={form} units={units} onChange={change} />
      </div>
    </Modal>
  );
}
