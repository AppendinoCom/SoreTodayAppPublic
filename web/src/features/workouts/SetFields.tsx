import { SelectField, TextField } from '../../ui/Fields';
import { weightUnitLabel } from '../../prefs/appPrefs';
import { effortName } from '../../prefs/effort';
import type { SetFormState, SetUnits } from './setForm';
import { t, tc } from '../../text/text';

const SET_TYPES = [
  { value: 'working', label: tc('sets', 'Working') },
  { value: 'warmup', label: t('Warm-up') },
  { value: 'drop', label: t('Drop') },
  { value: 'partial', label: t('Partial') },
  { value: 'hold', label: t('Hold') },
  { value: 'myoRep', label: t('Myo-rep') },
  { value: 'extension', label: t('Extension') },
];

interface FieldsProps {
  form: SetFormState;
  onChange: (change: Partial<SetFormState>) => void;
}

export function SetTopFields({ form, isNew, onChange }: FieldsProps & { isNew: boolean }) {
  return (
    <div className="grid gap-3 sm:grid-cols-2">
      <SelectField
        label={t('Set type')}
        value={form.type}
        options={SET_TYPES}
        onChange={(event) => onChange({ type: event.target.value })}
      />
      {isNew && (
        <TextField
          label={t('Logged at')}
          type="datetime-local"
          value={form.loggedAt}
          onChange={(event) => onChange({ loggedAt: event.target.value })}
        />
      )}
    </div>
  );
}

/** Effort where it is asked for, on the lifter's scale and never of a warm-up; and the rest. */
function SetEffortFields({ form, units, onChange }: FieldsProps & { units: SetUnits }) {
  const { effort } = units;
  return (
    <>
      {effort && form.type !== 'warmup' && (
        <TextField
          label={effortName(effort)}
          type="number"
          min={0}
          max={10}
          step={0.5}
          placeholder={effort === 'rir' ? t('reps in reserve') : t('up to 10')}
          value={form.effort}
          onChange={(event) => onChange({ effort: event.target.value })}
        />
      )}
      <TextField
        label={t('Rest actual (s)')}
        type="number"
        min={0}
        value={form.rest}
        onChange={(event) => onChange({ rest: event.target.value })}
      />
    </>
  );
}

export function SetValueFields({ form, units, onChange }: FieldsProps & { units: SetUnits }) {
  return (
    <div className="grid gap-3 sm:grid-cols-3">
      <TextField
        label={t('Weight ({unit})', { unit: weightUnitLabel(units.unit) })}
        type="number"
        step="any"
        placeholder={
          units.unit === 'kg'
            ? t('e.g. {example}', { example: 80 })
            : t('e.g. {example}', { example: 175 })
        }
        value={form.weight}
        onChange={(event) => onChange({ weight: event.target.value })}
      />
      <TextField
        label={t('Load text')}
        placeholder={t('band, level…')}
        value={form.weightText}
        onChange={(event) => onChange({ weightText: event.target.value })}
      />
      <TextField
        label={t('Reps')}
        type="number"
        min={0}
        placeholder={t('e.g. {example}', { example: 8 })}
        value={form.reps}
        onChange={(event) => onChange({ reps: event.target.value })}
      />
      <TextField
        label={t('Seconds')}
        type="number"
        min={0}
        placeholder={t('hold / time')}
        value={form.seconds}
        onChange={(event) => onChange({ seconds: event.target.value })}
      />
      <TextField
        label={t('Meters')}
        type="number"
        min={0}
        placeholder="distance"
        value={form.meters}
        onChange={(event) => onChange({ meters: event.target.value })}
      />
      <SetEffortFields form={form} units={units} onChange={onChange} />
    </div>
  );
}
