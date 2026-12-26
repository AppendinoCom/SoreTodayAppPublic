import { Save } from 'lucide-react';
import type { Workout } from '../../api/types';
import { useWorkoutTitles } from '../../history/useWorkoutTitles';
import { formatDateTime } from '../../lib/format';
import { unfinishedLabel } from '../../lib/workoutStatus';
import { TextAreaField, TextField } from '../../ui/Fields';
import { SectionCard } from '../../ui/States';
import type { useWorkoutForm } from './useWorkoutDetail';
import { LONGEST_MINUTES, type WorkoutDetails } from './workoutDetails';
import { t } from '../../text/text';

type DetailsForm = ReturnType<typeof useWorkoutForm>;

function DetailsFields({
  workout,
  form,
  change,
}: {
  workout: Workout;
  form: WorkoutDetails;
  change: DetailsForm['change'];
}) {
  const titles = useWorkoutTitles([workout]);
  return (
    <>
      <div className="grid gap-3 sm:grid-cols-[2fr_1fr_1fr] wide:grid-cols-1">
        <TextField
          label={t('Name')}
          placeholder={titles.title(workout)}
          value={form.name}
          onChange={(event) => change({ name: event.target.value })}
        />
        <TextField
          label={t('Started at')}
          type="datetime-local"
          value={form.startedAt}
          onChange={(event) => change({ startedAt: event.target.value })}
        />
        {workout.completed_at !== null && (
          <TextField
            label={t('Length (min)')}
            type="number"
            min={1}
            max={LONGEST_MINUTES}
            value={form.minutes}
            onChange={(event) => change({ minutes: event.target.value })}
          />
        )}
      </div>
      <div className="mt-3">
        <TextAreaField
          label={t('Note')}
          placeholder={t('How it went, what to change next time')}
          rows={3}
          maxLength={5000}
          value={form.note}
          onChange={(event) => change({ note: event.target.value })}
        />
      </div>
    </>
  );
}

export function WorkoutDetailsCard({
  workout,
  details,
  saving,
  onSave,
}: {
  workout: Workout;
  details: DetailsForm;
  saving: boolean;
  onSave: () => void;
}) {
  const { form, change } = details;
  if (form === null) return null;
  return (
    <SectionCard title={t('Workout details')}>
      <DetailsFields workout={workout} form={form} change={change} />
      <div className="mt-3 flex flex-wrap items-center justify-between gap-3">
        <p className="text-secondary text-mu">
          {workout.completed_at
            ? t('Finished {date}', { date: formatDateTime(workout.completed_at) })
            : unfinishedLabel(workout)}
          {workout.imported_from &&
            ` · ${t('Imported from {source}', {
              source: workout.imported_from === 'apple_health' ? 'Apple Health' : 'Health Connect',
            })}`}
        </p>
        <button
          type="button"
          className="btn btn-secondary"
          disabled={!details.ready || saving}
          onClick={onSave}
        >
          <Save size={15} /> {t('Save details')}
        </button>
      </div>
    </SectionCard>
  );
}
