import { SelectField, TextField } from '../ui/Fields';
import { METRIC_FIELDS, STROKES, type DetailFields as Fields, type DetailsForm } from './details';
import { t } from '../text/text';

/** What a machine or a watch shows: only the fields the activity has. */
export function DetailFields({
  fields,
  form,
  onChange,
}: {
  fields: Fields;
  form: DetailsForm;
  onChange: (change: DetailsForm) => void;
}) {
  return (
    <>
      {fields.has_stroke && (
        <SelectField
          label={t('Stroke')}
          value={form.stroke ?? ''}
          options={[...STROKES]}
          onChange={(event) => onChange({ stroke: event.target.value })}
        />
      )}
      {fields.metrics.map((metric) => {
        const { key, label, decimal } = METRIC_FIELDS[metric];
        return (
          <TextField
            key={metric}
            label={label}
            inputMode={decimal ? 'decimal' : 'numeric'}
            value={form[key] ?? ''}
            onChange={(event) => onChange({ [key]: event.target.value })}
          />
        );
      })}
    </>
  );
}
