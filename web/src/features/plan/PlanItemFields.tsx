import type { ReactNode } from 'react';
import type { Routine } from '../../api/types';
import { useWhose, type Whose } from '../../coaching/useWhose';
import { formatMinutes, formatWeekday } from '../../lib/format';
import { useRoutineChoices } from '../../routines/useRoutineChoices';
import { SelectField, TextField } from '../../ui/Fields';
import { Segmented } from '../../ui/Segmented';
import { AS_PLANNED, FREE, SMART, type Effort, type Importance, type PlanForm } from './planItem';
import { t, tc } from '../../text/text';

type OnChange = (patch: Partial<PlanForm>) => void;

const EFFORTS: readonly { value: Effort; label: string }[] = [
  { value: 'easy', label: t('Easy') },
  { value: 'moderate', label: t('Moderate') },
  { value: 'hard', label: t('Hard') },
];

/** What each means, of whoever's week it is. */
const importanceOf = (whose: Whose): { value: Importance; label: string; hint: string }[] => [
  {
    value: 'routine',
    label: tc('importance', 'Routine'),
    hint: t(
      'Part of {whose, select, their{their} other{your}} week: the plan only nudges around it.',
      { whose },
    ),
  },
  {
    value: 'key',
    label: tc('importance', 'Key'),
    hint: t('The 48 hours before it stay free of heavy work for what it loads.'),
  },
  {
    value: 'race',
    label: t('Race'),
    hint: t(
      'As a key one, and {whose, select, their{their} other{your}} lifting gets lighter in the two weeks before it.',
      { whose },
    ),
  },
];

/** A group of choices under its label. */
export function Choices({
  label,
  hint,
  children,
}: {
  label: string;
  hint?: string | undefined;
  children: ReactNode;
}) {
  return (
    <div role="group" aria-label={label}>
      <span className="label">{label}</span>
      {children}
      {hint && <p className="mt-1.5 text-xs text-mu">{hint}</p>}
    </div>
  );
}

/** The day, and whether it comes back every week. */
export function WhenFields({
  form,
  isNew,
  ofSeries,
  onChange,
}: {
  form: PlanForm;
  isNew: boolean;
  ofSeries: boolean;
  onChange: OnChange;
}) {
  const everyWeek = ofSeries && form.weekly;
  return (
    <div className="grid gap-4 sm:grid-cols-[200px_minmax(0,1fr)] sm:gap-6">
      <TextField
        label={t('When')}
        type="date"
        required
        value={form.day}
        disabled={everyWeek}
        onChange={(event) => event.target.value && onChange({ day: event.target.value })}
      />
      {(isNew || ofSeries) && (
        <Choices label={t('How often')}>
          <Segmented
            value={form.weekly ? 'weekly' : 'once'}
            options={[
              { value: 'once', label: ofSeries ? t('Just this one') : t('Just this day') },
              {
                value: 'weekly',
                label: t('Every {weekday}', { weekday: formatWeekday(form.day) }),
              },
            ]}
            onChange={(value) => onChange({ weekly: value === 'weekly' })}
          />
        </Choices>
      )}
    </div>
  );
}

export function EffortField({ form, onChange }: { form: PlanForm; onChange: OnChange }) {
  return (
    <Choices label={t('How hard')}>
      <Segmented
        value={form.effort}
        options={EFFORTS}
        onChange={(effort) => onChange({ effort })}
      />
    </Choices>
  );
}

export function ImportanceField({ form, onChange }: { form: PlanForm; onChange: OnChange }) {
  const importance = importanceOf(useWhose());
  return (
    <Choices
      label={t('Does it matter?')}
      hint={importance.find(({ value }) => value === form.importance)?.hint}
    >
      <Segmented
        value={form.importance}
        options={importance}
        onChange={(picked) => onChange({ importance: picked })}
      />
    </Choices>
  );
}

export function DurationField({ form, onChange }: { form: PlanForm; onChange: OnChange }) {
  return (
    <TextField
      label={t('Duration (min)')}
      type="number"
      inputMode="numeric"
      min={1}
      max={1440}
      value={form.minutes}
      onChange={(event) => onChange({ minutes: event.target.value })}
    />
  );
}

/** The length of a session built from blocks, which is not typed. */
export function DurationOfBlocks({ minutes }: { minutes: number }) {
  return (
    <div>
      <span className="label">{t('Duration')}</span>
      <p className="py-1.5 text-sm tabular-nums">
        {t('{minutes}, by its blocks', { minutes: formatMinutes(minutes) })}
      </p>
    </div>
  );
}

/** Which workout a lifting session starts as, and about how long it takes. */
export function LiftingFields({
  form,
  routines,
  plannedTitle,
  onChange,
}: {
  form: PlanForm;
  routines: Routine[];
  /** The program day the item was planned as; undefined when it was not. */
  plannedTitle: string | undefined;
  onChange: OnChange;
}) {
  const choices = useRoutineChoices(routines);
  return (
    <div className="grid gap-4 sm:grid-cols-[minmax(0,1fr)_140px]">
      <SelectField
        label={t('Workout')}
        value={form.workout}
        options={[
          ...(plannedTitle === undefined ? [] : [{ value: AS_PLANNED, label: plannedTitle }]),
          { value: FREE, label: t('Free workout') },
          { value: SMART, label: t('Smart workout') },
          ...choices,
        ]}
        onChange={(event) => onChange({ workout: event.target.value })}
      />
      <DurationField form={form} onChange={onChange} />
    </div>
  );
}
