import { useState } from 'react';
import { SelectField, TextField } from '../../ui/Fields';
import { GOALS, LEVELS, RIR, SPLITS, VARIETY, type FormState } from './profileOptions';
import { t } from '../../text/text';

interface ProfileFormProps {
  initial: FormState;
  saving: boolean;
  onCancel: () => void;
  onSubmit: (form: FormState) => void;
}

function ProfileFields({ form, onForm }: { form: FormState; onForm: (form: FormState) => void }) {
  return (
    <div className="grid gap-3 sm:grid-cols-2">
      <SelectField
        label={t('Goal')}
        value={form.goal}
        options={GOALS}
        onChange={(event) => onForm({ ...form, goal: event.target.value })}
      />
      <SelectField
        label={t('Experience')}
        value={form.level}
        options={LEVELS}
        onChange={(event) => onForm({ ...form, level: event.target.value })}
      />
      <TextField
        label={t('Days per week')}
        type="number"
        min={1}
        max={7}
        placeholder="e.g. 4"
        value={form.days}
        onChange={(event) => onForm({ ...form, days: event.target.value })}
      />
      <TextField
        label={t('Session length (min)')}
        type="number"
        min={10}
        max={240}
        placeholder="e.g. 60"
        value={form.minutes}
        onChange={(event) => onForm({ ...form, minutes: event.target.value })}
      />
      <SelectField
        label={t('Split')}
        value={form.split}
        options={SPLITS}
        onChange={(event) => onForm({ ...form, split: event.target.value })}
      />
      <SelectField
        label={t('RIR targets')}
        value={form.rir}
        options={RIR}
        onChange={(event) => onForm({ ...form, rir: event.target.value })}
      />
      <SelectField
        label={t('Exercise variety')}
        value={form.variety}
        options={VARIETY}
        onChange={(event) => onForm({ ...form, variety: event.target.value })}
      />
    </div>
  );
}

export function ProfileForm({ initial, saving, onCancel, onSubmit }: ProfileFormProps) {
  const [form, setForm] = useState(initial);
  return (
    <div className="space-y-4">
      <ProfileFields form={form} onForm={setForm} />
      <div className="flex justify-end gap-2">
        <button type="button" className="btn btn-secondary" onClick={onCancel} disabled={saving}>
          {t('Cancel')}
        </button>
        <button
          type="button"
          className="btn btn-primary"
          onClick={() => onSubmit(form)}
          disabled={saving}
        >
          {saving ? t('Saving…') : t('Save profile')}
        </button>
      </div>
    </div>
  );
}
