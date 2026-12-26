import { Trash2 } from 'lucide-react';
import type { ReactNode } from 'react';
import { CheckLabel } from '../ui/CheckLabel';
import { setTypeName } from './cells';
import type { PlannedSet, SlotDocument } from './model';
import { PercentInput } from './PercentInput';
import { patchSet, setTypeOf, withReps, withRest } from './sets';
import { EffortTarget, NumberInput } from './SlotSetEditors';
import { t } from '../text/text';

interface FieldsProps {
  slot: SlotDocument;
  set: PlannedSet;
  onChange: (set: PlannedSet) => void;
}

const Labelled = ({ label, children }: { label: string; children: ReactNode }) => (
  <label className="block">
    <span className="label">{label}</span>
    {children}
  </label>
);

/** What a kind of set has of its own, in words, and what may stand there. */
const WORDS: Record<string, { key: keyof PlannedSet; label: string; hint: string } | undefined> = {
  drop: { key: 'weightChange', label: t('Weight'), hint: '-25%' },
  partial: { key: 'rom', label: t('Range of motion'), hint: t('e.g. stretched half') },
  hold: { key: 'holdPosition', label: t('Position'), hint: t('e.g. stretched') },
  extension: { key: 'technique', label: t('Technique'), hint: t('e.g. rest-pause') },
};

function OwnWords({ set, onChange }: Omit<FieldsProps, 'slot'>) {
  const words = WORDS[setTypeOf(set)];
  if (!words) return null;
  return (
    <Labelled label={words.label}>
      <input
        className="field"
        placeholder={words.hint}
        value={String(set[words.key] ?? '')}
        onChange={(event) => onChange(patchSet(set, { [words.key]: event.target.value || null }))}
      />
    </Labelled>
  );
}

/** A hold lasts, so it has a time in place of reps; any it came with are shown all the same. */
function Fields({ slot, set, onChange }: FieldsProps) {
  const isHold = setTypeOf(set) === 'hold';
  return (
    <div className="mt-2 grid grid-cols-2 gap-2">
      {isHold && (
        <Labelled label={t('Hold (s)')}>
          <NumberInput
            ariaLabel={t('Hold seconds')}
            min={0}
            value={set.holdSeconds ?? null}
            onChange={(holdSeconds) => onChange(patchSet(set, { holdSeconds }))}
          />
        </Labelled>
      )}
      {(!isHold || set.reps) && (
        <Labelled label={t('Reps')}>
          <input
            className="field"
            value={set.reps ?? ''}
            placeholder={t('to failure')}
            onChange={(event) => onChange(withReps(set, event.target.value))}
          />
        </Labelled>
      )}
      <OwnWords set={set} onChange={onChange} />
      {set.percent && (
        <Labelled label={t('% of 1RM')}>
          <PercentInput {...{ slot, set, onChange }} label={t('% of 1RM')} />
        </Labelled>
      )}
      <EffortTarget set={set} onChange={onChange} />
      <Labelled label={t('Rest (s)')}>
        <NumberInput
          ariaLabel={t('Intensity rest seconds')}
          min={0}
          value={set.rest ?? null}
          onChange={(rest) => onChange(withRest(set, rest))}
        />
      </Labelled>
    </div>
  );
}

/** A set after the working ones, on the phone. */
export function IntensityCard({ onRemove, ...fields }: FieldsProps & { onRemove: () => void }) {
  const { set, onChange } = fields;
  const name = setTypeName(setTypeOf(set));
  return (
    <div className="well">
      <div className="flex items-center justify-between">
        <span className="text-xs font-semibold text-mu first-letter:uppercase">{name}</span>
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Remove the {type} set', { type: name })}
          onClick={onRemove}
        >
          <Trash2 size={14} />
        </button>
      </div>
      <Fields {...fields} />
      {setTypeOf(set) === 'myoRep' && (
        <CheckLabel
          className="mt-1"
          checked={set.allowExtraSets === true}
          onChange={(isOn) => onChange(patchSet(set, { allowExtraSets: isOn || null }))}
        >
          {t('Extra sets allowed')}
        </CheckLabel>
      )}
    </div>
  );
}
