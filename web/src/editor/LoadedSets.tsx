import { useEffect, useRef, useState } from 'react';
import { FieldWrap } from '../ui/Fields';
import { ExercisePicker } from './ExercisePicker';
import type { SlotDocument } from './model';
import { takesPercent, usesPercent, withMaxOf } from './percent';
import { WarmupSection, WorkingSetsSection } from './SlotEditorSections';
import { ANOTHER, usePercentMax } from './usePercentMax';
import { t } from '../text/text';

/** Whose maximum the percentages count from, and what is known of it. */
function PercentMax({
  slot,
  onChange,
  onPick,
}: {
  slot: SlotDocument;
  onChange: (slot: SlotDocument) => void;
  onPick: () => void;
}) {
  const { value, options, about } = usePercentMax(slot);
  return (
    <FieldWrap label={t('1RM of')} hint={about ?? undefined}>
      <select
        className="field"
        value={value}
        onChange={(event) =>
          event.target.value === ANOTHER ? onPick() : onChange(withMaxOf(event.target.value)(slot))
        }
      >
        {options.map(([id, name]) => (
          <option key={id} value={id}>
            {name}
          </option>
        ))}
      </select>
    </FieldWrap>
  );
}

/**
 * The warm-ups and the working sets of a lift on the phone. Percentages show where the exercise
 * has some, or once the lifter asks for them.
 */
export function LoadedSets({
  slot,
  onChange,
  onPicking,
}: {
  slot: SlotDocument;
  onChange: (slot: SlotDocument) => void;
  /** The library is open over the editor. */
  onPicking: (isOpen: boolean) => void;
}) {
  const [openedFor, setOpenedFor] = useState<string | null>(null);
  const [picking, setPicking] = useState(false);
  const pick = (isOpen: boolean) => {
    setPicking(isOpen);
    onPicking(isOpen);
  };
  const working = useRef<HTMLDivElement>(null);
  useEffect(() => {
    // The button pressed is gone; typing goes on in the first field it opened.
    if (openedFor) working.current?.querySelector<HTMLInputElement>('[data-percent]')?.focus();
  }, [openedFor]);
  const inPercent = takesPercent(slot) && (openedFor === slot.id || usesPercent(slot));
  return (
    <>
      <WarmupSection {...{ slot, inPercent, onChange }} />
      <div ref={working}>
        <WorkingSetsSection {...{ slot, inPercent, onChange }} />
      </div>
      {inPercent && <PercentMax slot={slot} onChange={onChange} onPick={() => pick(true)} />}
      {!inPercent && takesPercent(slot) && (
        <button type="button" className="link text-sm" onClick={() => setOpenedFor(slot.id)}>
          {t('Load in % of 1RM')}
        </button>
      )}
      <ExercisePicker
        open={picking}
        title={t('1RM of another exercise')}
        onClose={() => pick(false)}
        onPick={(exercise) => {
          onChange(withMaxOf(exercise.id)(slot));
          pick(false);
        }}
      />
    </>
  );
}
