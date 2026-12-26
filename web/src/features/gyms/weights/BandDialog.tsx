import { useState, type FormEvent } from 'react';
import {
  BAND_PALETTE,
  bandForm,
  bandOf,
  MAX_BAND_COUNT,
  shownBandName,
  type BandForm,
  type GymBand,
} from '../../../gyms/weights/gymBands';
import type { WeightUnit } from '../../../prefs/appPrefs';
import { cn } from '../../../ui/cn';
import { CountStepper } from '../../../ui/CountStepper';
import { TextField } from '../../../ui/Fields';
import { Modal } from '../../../ui/Overlay';
import { t, tc } from '../../../text/text';

function ColourPicker({ value, onChange }: { value: string; onChange: (hex: string) => void }) {
  const known = BAND_PALETTE.some(({ hex }) => hex === value);
  const colours = [
    ...BAND_PALETTE.map(({ name, hex }) => ({ name: shownBandName(name), hex })),
    ...(known ? [] : [{ name: t('Its own colour'), hex: value }]),
  ];
  return (
    <fieldset>
      <legend className="label">{t('Colour')}</legend>
      <div className="flex flex-wrap gap-1.5">
        {colours.map(({ name, hex }) => (
          <label
            key={hex}
            title={name}
            className={cn(
              'grid h-8 w-8 cursor-pointer place-items-center rounded-full border-2 has-[:focus-visible]:outline has-[:focus-visible]:outline-2',
              hex === value ? 'border-tx' : 'border-transparent hover:border-bds',
            )}
          >
            <input
              type="radio"
              name="band-colour"
              className="sr-only"
              aria-label={name}
              checked={hex === value}
              onChange={() => onChange(hex)}
            />
            <span className="h-[22px] w-[22px] rounded-full" style={{ backgroundColor: hex }} />
          </label>
        ))}
      </div>
    </fieldset>
  );
}

function StrengthFields({
  form,
  unit,
  change,
}: {
  form: BandForm;
  unit: WeightUnit;
  change: (part: Partial<BandForm>) => void;
}) {
  const number = (part: 'from' | 'to', label: string) => (
    <TextField
      label={label}
      inputMode="decimal"
      autoComplete="off"
      value={form[part]}
      onChange={(event) => change({ [part]: event.target.value })}
    />
  );
  return (
    <fieldset>
      <legend className="mb-1 text-[13px] font-medium">{t('Resistance ({unit})', { unit })}</legend>
      <div className="grid grid-cols-2 gap-3">
        {number('from', tc('range', 'From'))}
        {number('to', tc('range', 'To'))}
      </div>
      <p className="mt-1 text-xs text-mu">
        {t('Optional. Bands are sold as a range; one value is fine.')}
      </p>
    </fieldset>
  );
}

/** One band of a gym: its colour, name, resistance and how many there are. */
export function BandDialog({
  band,
  label,
  unit,
  onSave,
  onRemove,
  onClose,
}: {
  band: GymBand;
  label: string;
  unit: WeightUnit;
  onSave: (band: GymBand) => void;
  onRemove: () => void;
  onClose: () => void;
}) {
  const [form, setForm] = useState(() => bandForm(band, unit));
  const change = (part: Partial<BandForm>) => setForm((now) => ({ ...now, ...part }));
  const submit = (event: FormEvent) => {
    event.preventDefault();
    onSave(bandOf(form, unit, band));
  };
  return (
    <Modal
      open
      title={t('Edit {label}', { label })}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-danger mr-auto" onClick={onRemove}>
            {t('Remove band')}
          </button>
          <button type="submit" form="band-form" className="btn btn-primary">
            {t('Done')}
          </button>
        </>
      }
    >
      <form id="band-form" className="space-y-4" onSubmit={submit}>
        <ColourPicker value={form.color} onChange={(color) => change({ color })} />
        <TextField
          label={t('Name')}
          placeholder={t('Optional, e.g. Light or 41 mm')}
          maxLength={60}
          value={form.name}
          onChange={(event) => change({ name: event.target.value })}
        />
        <StrengthFields form={form} unit={unit} change={change} />
        <div className="flex items-center justify-between text-[13.5px]">
          {t('How many')}
          <CountStepper
            label={t('How many of {label}', { label })}
            value={form.count}
            max={MAX_BAND_COUNT}
            onChange={(count) => change({ count })}
          />
        </div>
      </form>
    </Modal>
  );
}
