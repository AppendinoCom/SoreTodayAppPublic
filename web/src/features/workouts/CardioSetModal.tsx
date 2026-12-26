import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useAuth } from '../../auth/AuthProvider';
import { distanceUnitOf } from '../../cardio/cardioLog';
import { DetailFields } from '../../cardio/DetailFields';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { TextField } from '../../ui/Fields';
import { useNotice } from '../../ui/Notice';
import { Modal } from '../../ui/Overlay';
import {
  cardioSetForm,
  cardioSetWrite,
  saveCardioSet,
  type CardioSetForm,
  type CardioSetWrite,
  type CardioTarget,
} from './cardioSet';
import { t } from '../../text/text';

const TITLE = { new: t('Log a segment'), edit: t('Edit segment'), session: t('Session details') };

function useSave(workoutId: string, target: CardioTarget, onClose: () => void) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (write: CardioSetWrite) => saveCardioSet(api, workoutId, target, write),
    onSuccess: async () => {
      notice.show(target.mode === 'session' ? t('Details saved') : t('Segment saved'));
      await Promise.all(
        [['workout', workoutId], ['workouts'], ['cardio'], ['weekly-cardio']].map((queryKey) =>
          queryClient.invalidateQueries({ queryKey }),
        ),
      );
      onClose();
    },
    onError: (error) => notice.error(error),
  });
}

function SegmentFields({
  target,
  form,
  onChange,
}: {
  target: CardioTarget;
  form: CardioSetForm;
  onChange: (change: Partial<CardioSetForm>) => void;
}) {
  const { distanceUnit } = usePreferences().prefs;
  const { activity } = target;
  return (
    <div className="grid gap-4 sm:grid-cols-2">
      {target.mode !== 'session' && (
        <>
          <TextField
            label={t('Time (minutes, or 1:05:00)')}
            value={form.time}
            onChange={(event) => onChange({ time: event.target.value })}
          />
          {activity.has_distance && (
            <TextField
              label={t('Distance ({unit})', {
                unit: distanceUnitOf(activity.id, distanceUnit),
              })}
              inputMode="decimal"
              value={form.distance}
              onChange={(event) => onChange({ distance: event.target.value })}
            />
          )}
        </>
      )}
      <DetailFields
        fields={activity}
        form={form.details}
        onChange={(change) => onChange({ details: { ...form.details, ...change } })}
      />
    </div>
  );
}

/** Corrects one segment of a session, logs another, or adds details to all of it. */
export function CardioSetModal({
  workoutId,
  target,
  onClose,
}: {
  workoutId: string;
  target: CardioTarget;
  onClose: () => void;
}) {
  const { distanceUnit } = usePreferences().prefs;
  const [form, setForm] = useState(() => cardioSetForm(target, distanceUnit));
  const [error, setError] = useState<string | null>(null);
  const save = useSave(workoutId, target, onClose);
  const submit = () => {
    const write = cardioSetWrite(target, form, distanceUnit);
    setError('error' in write ? write.error : null);
    if (!('error' in write)) save.mutate(write);
  };
  return (
    <Modal
      open
      title={`${TITLE[target.mode]} · ${target.exerciseName}`}
      subtitle={
        target.mode === 'session'
          ? t('What you fill in goes to every segment; calories, climb and lengths count once.')
          : undefined
      }
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-ghost" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button
            type="button"
            className="btn btn-primary"
            disabled={save.isPending}
            onClick={submit}
          >
            {save.isPending ? t('Saving…') : t('Save')}
          </button>
        </>
      }
    >
      <SegmentFields
        target={target}
        form={form}
        onChange={(change) => setForm((old) => ({ ...old, ...change }))}
      />
      {error && <p className="mt-3 text-sm text-rd">{error}</p>}
    </Modal>
  );
}
