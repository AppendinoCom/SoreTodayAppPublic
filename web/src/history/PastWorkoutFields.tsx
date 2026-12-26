import { useQuery } from '@tanstack/react-query';
import type { Routine } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { useRoutineChoices } from '../routines/useRoutineChoices';
import { SelectField, TextField } from '../ui/Fields';
import type { PastWorkoutForm } from './pastWorkout';
import { t } from '../text/text';

/** A workout of lifting done earlier: its routine, name, start and length. */
export function PastWorkoutFields({
  form,
  onChange,
}: {
  form: PastWorkoutForm;
  onChange: (change: Partial<PastWorkoutForm>) => void;
}) {
  const { api } = useAuth();
  const routines = useQuery({
    queryKey: ['routines'],
    queryFn: () => api.get<{ routines: Routine[] }>('/v1/routines'),
  });
  const choices = useRoutineChoices(routines.data?.routines ?? []);
  return (
    <div className="grid gap-4 sm:grid-cols-2">
      <SelectField
        label={t('Routine')}
        className="sm:col-span-2"
        value={form.routineId}
        onChange={(event) => onChange({ routineId: event.target.value })}
        options={[{ value: '', label: t('None, an empty workout') }, ...choices]}
      />
      <TextField
        label={t('Name')}
        className="sm:col-span-2"
        placeholder={form.routineId ? t('The routine’s name') : t('Workout')}
        value={form.name}
        maxLength={500}
        onChange={(event) => onChange({ name: event.target.value })}
      />
      <TextField
        label={t('Started')}
        type="datetime-local"
        value={form.startedAt}
        onChange={(event) => onChange({ startedAt: event.target.value })}
      />
      <TextField
        label={t('Minutes')}
        type="number"
        inputMode="numeric"
        min={1}
        value={form.minutes}
        onChange={(event) => onChange({ minutes: event.target.value })}
      />
    </div>
  );
}
