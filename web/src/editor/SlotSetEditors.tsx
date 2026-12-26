import { effortName, showEffort } from '../prefs/effort';
import { useEffortShown } from '../prefs/EffortShown';
import type { EffortScale } from '../prefs/appPrefs';
import { Trash2 } from 'lucide-react';
import type { PlannedSet, SlotDocument } from './model';
import { PercentInput } from './PercentInput';
import { patchSet, withRir, withRest, withReps } from './sets';
import { t, tc } from '../text/text';

export function NumberInput({
  value,
  onChange,
  placeholder,
  min,
  className,
  ariaLabel,
}: {
  value: number | null | undefined;
  onChange: (value: number | null) => void;
  placeholder?: string | undefined;
  min?: number | undefined;
  className?: string | undefined;
  ariaLabel: string;
}) {
  return (
    <input
      className={`field ${className ?? ''}`}
      type="number"
      inputMode="decimal"
      min={min}
      aria-label={ariaLabel}
      placeholder={placeholder}
      value={value ?? ''}
      onChange={(event) => {
        const text = event.target.value;
        onChange(text === '' ? null : Number(text));
      }}
    />
  );
}

/** A warm-up has one load: the word it was given, or else a percentage once those are open. */
export function WarmupRow({
  slot,
  set,
  inPercent,
  onChange,
}: {
  slot: SlotDocument;
  set: PlannedSet;
  inPercent: boolean;
  onChange: (set: PlannedSet) => void;
}) {
  return (
    <div className="grid grid-cols-[1fr_1.2fr_0.8fr] gap-2">
      <input
        className="field"
        aria-label={t('Warm-up reps')}
        placeholder={t('Reps')}
        value={set.reps ?? ''}
        onChange={(event) => onChange(withReps(set, event.target.value))}
      />
      {inPercent && (set.percent || !set.intensity) ? (
        <PercentInput {...{ slot, set, onChange }} label={t('Warm-up % of 1RM')} />
      ) : (
        <WarmupLoadWord set={set} onChange={onChange} />
      )}
      <NumberInput
        ariaLabel={t('Warm-up rest seconds')}
        placeholder={t('Rest')}
        min={0}
        value={set.rest ?? null}
        onChange={(rest) => onChange(withRest(set, rest))}
      />
    </div>
  );
}

function WarmupLoadWord({
  set,
  onChange,
}: {
  set: PlannedSet;
  onChange: (set: PlannedSet) => void;
}) {
  return (
    <select
      className="field"
      aria-label={t('Warm-up intensity')}
      value={set.intensity ?? ''}
      onChange={(event) =>
        onChange(
          patchSet(set, { intensity: event.target.value === '' ? null : event.target.value }),
        )
      }
    >
      <option value="">{t('Intensity')}</option>
      <option value="empty bar">{t('Empty bar')}</option>
      <option value="light">{tc('weight', 'Light')}</option>
      <option value="moderate">{t('Moderate')}</option>
      <option value="heavy">{t('Heavy')}</option>
    </select>
  );
}

function rirValue(set: PlannedSet): string {
  return set.rir === undefined || set.rir === null ? '' : String(set.rir);
}

/** The targets to pick from, as they read on the scale; the values stay RIR. */
export function EffortOptions({ scale }: { scale: EffortScale }) {
  return [0, 1, 2, 3, 4, 5].map((rir) => (
    <option key={rir} value={rir}>
      {showEffort(rir, scale)}
    </option>
  ));
}

export function EffortTarget({
  set,
  onChange,
}: {
  set: PlannedSet;
  onChange: (set: PlannedSet) => void;
}) {
  const effort = useEffortShown();
  if (effort === null) return null;
  return (
    <label className="block">
      <span className="label">{effortName(effort)}</span>
      <select
        className="field"
        aria-label={t('Target {scale}', { scale: effortName(effort) })}
        value={rirValue(set)}
        onChange={(event) =>
          onChange(withRir(set, event.target.value === '' ? null : Number(event.target.value)))
        }
      >
        <option value="">—</option>
        <EffortOptions scale={effort} />
      </select>
    </label>
  );
}

function TargetField({ set, onChange }: { set: PlannedSet; onChange: (set: PlannedSet) => void }) {
  return (
    <label className="block">
      <span className="label">{t('Reps')}</span>
      <input
        className="field"
        aria-label={t('Target reps')}
        placeholder="8-12"
        value={set.reps ?? ''}
        onChange={(event) => onChange(withReps(set, event.target.value))}
      />
    </label>
  );
}

function WorkingSetInputs({
  slot,
  set,
  inPercent,
  onChange,
}: {
  slot: SlotDocument;
  set: PlannedSet;
  inPercent: boolean;
  onChange: (set: PlannedSet) => void;
}) {
  return (
    <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
      <TargetField set={set} onChange={onChange} />
      {inPercent && (
        <label className="block">
          <span className="label">{t('% of 1RM')}</span>
          <PercentInput {...{ slot, set, onChange }} label={t('% of 1RM')} />
        </label>
      )}
      <EffortTarget set={set} onChange={onChange} />
      <label className="block">
        <span className="label">{t('Rest (s)')}</span>
        <NumberInput
          ariaLabel={t('Rest seconds')}
          min={0}
          value={set.rest ?? null}
          onChange={(rest) => onChange(withRest(set, rest))}
        />
      </label>
    </div>
  );
}

export function WorkingRow({
  slot,
  index,
  set,
  inPercent,
  canRemove,
  onChange,
  onRemove,
}: {
  slot: SlotDocument;
  index: number;
  set: PlannedSet;
  /** The sets have a field for the percentage of the maximum. */
  inPercent: boolean;
  canRemove: boolean;
  onChange: (set: PlannedSet) => void;
  onRemove: () => void;
}) {
  return (
    <div className="well">
      <div className="mb-2 flex items-center justify-between">
        <span className="text-xs font-semibold text-mu">
          {t('Set {number}', { number: index + 1 })}
        </span>
        {canRemove && (
          <button
            type="button"
            className="btn btn-ghost btn-icon"
            aria-label={t('Remove set')}
            onClick={onRemove}
          >
            <Trash2 size={14} />
          </button>
        )}
      </div>
      <WorkingSetInputs {...{ slot, set, inPercent, onChange }} />
    </div>
  );
}
