import { Plus, X } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import type { GymWeights } from '../../../api/types';
import {
  holdsWeight,
  kettlebellCount,
  kettlebellTotal,
  keptSeries,
  MAX_KETTLEBELLS,
  openingMode,
  pickedFrom,
  shownWeight,
  stepChoices,
  tickedWeights,
  toggledWeight,
  typedKilograms,
  weightChoices,
  withKettlebellCount,
  withList,
  withTypedWeight,
  type ListKind,
  type ListMode,
  type UsualWeights,
} from '../../../gyms/weights/weightLists';
import {
  changedSeries,
  heaviestChoices,
  lightestFirst,
  regularWeights,
  weightsOf,
  type WeightSeries,
} from '../../../gyms/weights/weightSeries';
import { countedKettlebells, countedPairs, weightsPreview } from '../../../gyms/weights/weightText';
import type { WeightUnit } from '../../../prefs/appPrefs';
import { CheckLabel } from '../../../ui/CheckLabel';
import { CountStepper } from '../../../ui/CountStepper';
import { SelectField } from '../../../ui/Fields';
import { Segmented } from '../../../ui/Segmented';
import { t } from '../../../text/text';

export interface WeightsProps {
  weights: GymWeights | null;
  unit: WeightUnit;
  onChange: (weights: GymWeights | null) => void;
}

interface ListProps extends WeightsProps {
  kind: ListKind;
  usual: UsualWeights;
}

/** A select of weights, with the one chosen now in it even when it is an odd one. */
function WeightSelect({
  label,
  value,
  choices,
  unit,
  onChange,
}: {
  label: string;
  value: number;
  choices: readonly number[];
  unit: WeightUnit;
  onChange: (kilograms: number) => void;
}) {
  const others = choices.filter((kg) => Math.abs(kg - value) >= 0.0025);
  return (
    <SelectField
      label={label}
      value={String(value)}
      options={lightestFirst([...others, value]).map((kg) => ({
        value: String(kg),
        label: shownWeight(kg, unit),
      }))}
      onChange={(event) => onChange(Number(event.target.value))}
    />
  );
}

interface RangeProps {
  series: WeightSeries;
  choices: readonly number[];
  unit: WeightUnit;
  onChange: (series: WeightSeries) => void;
}

/** The weights beside the range, each with its cross, and a select to add another. */
function ExtraWeights({ series, choices, unit, onChange }: RangeProps) {
  const regular = regularWeights(series);
  const all = weightsOf(series);
  const extras = series.extras.filter((kg) => !holdsWeight(regular, kg));
  const set = (next: readonly number[]) =>
    onChange(changedSeries(series, { extras: lightestFirst(next) }));
  return (
    <div className="mt-3 flex flex-wrap items-center gap-x-3 gap-y-1 text-[13.5px]">
      <span className="text-[13px] text-mu">{t('Also has')}</span>
      {extras.map((kg) => (
        <span key={kg} className="inline-flex items-center tabular-nums">
          {shownWeight(kg, unit)}
          <button
            type="button"
            className="btn btn-ghost p-1.5 max-lg:p-2.5"
            aria-label={t('Remove {weight}', { weight: shownWeight(kg, unit) })}
            onClick={() => set(series.extras.filter((extra) => extra !== kg))}
          >
            <X size={13} />
          </button>
        </span>
      ))}
      <select
        className="field w-40 py-1 text-[13px]"
        aria-label={t('Add a weight')}
        value=""
        onChange={(event) => set([...series.extras, Number(event.target.value)])}
      >
        <option value="" disabled>
          {t('Add a weight')}
        </option>
        {choices
          .filter((kg) => !holdsWeight(all, kg))
          .map((kg) => (
            <option key={kg} value={kg}>
              {shownWeight(kg, unit)}
            </option>
          ))}
      </select>
    </div>
  );
}

function RangeEditor(props: RangeProps) {
  const { series, choices, unit, onChange } = props;
  const max = Math.max(...choices, series.lightest);
  return (
    <>
      <div className="mt-3 grid grid-cols-3 gap-2">
        <WeightSelect
          label={t('Lightest')}
          value={series.lightest}
          {...{ choices, unit }}
          onChange={(lightest) => onChange(changedSeries(series, { lightest }))}
        />
        <WeightSelect
          label={t('Heaviest')}
          value={series.heaviest}
          choices={heaviestChoices(series, max)}
          unit={unit}
          onChange={(heaviest) => onChange(changedSeries(series, { heaviest }))}
        />
        <WeightSelect
          label={t('Steps of')}
          value={series.step}
          choices={stepChoices(unit)}
          unit={unit}
          onChange={(step) => onChange(changedSeries(series, { step }))}
        />
      </div>
      <ExtraWeights {...props} />
    </>
  );
}

function TypedWeight({
  unit,
  onAdd,
}: {
  unit: WeightUnit;
  onAdd: (kilograms: number | null) => void;
}) {
  const [text, setText] = useState('');
  const add = (event: FormEvent) => {
    event.preventDefault();
    onAdd(typedKilograms(text, unit));
    setText('');
  };
  return (
    <form className="mt-2 flex items-end gap-2" onSubmit={add}>
      <label className="block w-32">
        <span className="label">{t('Another weight ({unit})', { unit })}</span>
        <input
          className="field"
          inputMode="decimal"
          autoComplete="off"
          value={text}
          onChange={(event) => setText(event.target.value)}
        />
      </label>
      <button
        type="submit"
        className="btn btn-secondary"
        disabled={typedKilograms(text, unit) === null}
      >
        <Plus size={14} /> {t('Add')}
      </button>
    </form>
  );
}

/** Every weight to tick; a kettlebell that is there says how many there are. */
function PickEach({ kind, weights, usual, unit, onChange }: ListProps) {
  const ticked = tickedWeights(weights, kind, usual);
  const counts = kind === 'kettlebells';
  return (
    <>
      <div
        className={
          counts
            ? 'mt-2 grid grid-cols-[repeat(auto-fill,minmax(170px,1fr))] gap-x-6'
            : 'mt-2 grid grid-cols-[repeat(auto-fill,minmax(84px,1fr))] gap-x-3'
        }
      >
        {pickedFrom(weightChoices(kind, unit), ticked).map((kg) => {
          const on = holdsWeight(ticked, kg);
          const name = shownWeight(kg, unit);
          return (
            <div key={kg} className="flex min-h-9 items-center justify-between lg:min-h-8">
              <CheckLabel
                checked={on}
                onChange={() => onChange(toggledWeight(weights, kind, usual, kg))}
              >
                <span className="whitespace-nowrap tabular-nums">{name}</span>
              </CheckLabel>
              {counts && on && (
                <CountStepper
                  label={t('How many of {label}', { label: name })}
                  value={kettlebellCount(weights, kg)}
                  max={MAX_KETTLEBELLS}
                  onChange={(count) => onChange(withKettlebellCount(weights, usual, kg, count))}
                />
              )}
            </div>
          );
        })}
      </div>
      <TypedWeight
        unit={unit}
        onAdd={(kg) => onChange(withTypedWeight(weights, kind, usual, kg))}
      />
    </>
  );
}

const MODES = [
  { value: 'range', label: t('Range') },
  { value: 'each', label: t('Pick each') },
] as const;

/**
 * The dumbbells or kettlebells of a gym: as a range with the odd ones beside it, or ticked one by
 * one. Either way the list is what is kept; changing the view never changes it.
 */
export function WeightListEditor(props: ListProps) {
  const { kind, weights, usual, unit, onChange } = props;
  const ticked = tickedWeights(weights, kind, usual);
  const choices = weightChoices(kind, unit);
  const [mode, setMode] = useState<ListMode>(() => openingMode(kind, ticked));
  const [edited, setEdited] = useState<WeightSeries | null>(null);
  const range = mode === 'range' && ticked.length > 0;
  const setSeries = (series: WeightSeries) => {
    setEdited(series);
    onChange(withList(weights, kind, weightsOf(series)));
  };
  const total = kettlebellTotal(weights) ?? ticked.length;
  return (
    <>
      <Segmented options={MODES} value={range ? 'range' : 'each'} onChange={setMode} />
      {range ? (
        <RangeEditor
          series={keptSeries(edited, ticked, choices, unit)}
          {...{ choices, unit }}
          onChange={setSeries}
        />
      ) : (
        <PickEach {...props} />
      )}
      {ticked.length > 0 && (
        <p className="mt-3 text-[13px] text-mu">
          {kind === 'kettlebells' ? countedKettlebells(total) : countedPairs(ticked.length)}:{' '}
          <span className="tabular-nums text-tx">{weightsPreview(ticked, unit)}</span>
        </p>
      )}
    </>
  );
}
