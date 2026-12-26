import { usePreferences } from '../prefs/PreferencesProvider';
import { SelectField, TextField } from '../ui/Fields';
import { distanceUnitOf, type CardioLogForm } from './cardioLog';
import { activityName } from './activityName';
import { DetailFields } from './DetailFields';
import type { ActivityId, CardioActivity } from './types';
import { t } from '../text/text';

interface CardioLogFieldsProps {
  form: CardioLogForm;
  activities: readonly CardioActivity[];
  onChange: (change: Partial<CardioLogForm>) => void;
}

/** What was done; one that is not in the list is named. */
function ActivityFields({ form, activities, onChange }: CardioLogFieldsProps) {
  return (
    <>
      <SelectField
        label={t('Activity')}
        className="sm:col-span-2"
        value={form.activity}
        options={activities.map((each) => ({ value: each.id, label: activityName(each) }))}
        onChange={(event) => onChange({ activity: event.target.value as ActivityId })}
      />
      {form.activity === 'other' && (
        <TextField
          label={t('What did you do?')}
          className="sm:col-span-2"
          placeholder={t('e.g. Climbing')}
          value={form.name}
          maxLength={200}
          onChange={(event) => onChange({ name: event.target.value })}
        />
      )}
    </>
  );
}

/** A finished session: what it was, when, how long and far, and what the machine showed. */
export function CardioLogFields({ form, activities, onChange }: CardioLogFieldsProps) {
  const { prefs } = usePreferences();
  const activity = activities.find(({ id }) => id === form.activity);
  return (
    <div className="grid gap-4 sm:grid-cols-2">
      <ActivityFields {...{ form, activities, onChange }} />
      <TextField
        label={t('Started')}
        type="datetime-local"
        value={form.startedAt}
        onChange={(event) => onChange({ startedAt: event.target.value })}
      />
      <TextField
        label={t('Time (minutes, or 1:05:00)')}
        placeholder="45"
        value={form.time}
        onChange={(event) => onChange({ time: event.target.value })}
      />
      {activity?.has_distance && (
        <TextField
          label={t('Distance ({unit})', {
            unit: distanceUnitOf(form.activity, prefs.distanceUnit),
          })}
          inputMode="decimal"
          value={form.distance}
          onChange={(event) => onChange({ distance: event.target.value })}
        />
      )}
      {activity && (
        <DetailFields
          fields={activity}
          form={form.details}
          onChange={(change) => onChange({ details: { ...form.details, ...change } })}
        />
      )}
    </div>
  );
}
