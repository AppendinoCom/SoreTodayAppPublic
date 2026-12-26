import { useState } from 'react';
import type { PlannedSet, SlotDocument } from './model';
import { percentLabel, readPercent } from './percent';
import { useSlotLoad } from './PercentLoads';
import { withPercent } from './sets';
import { t } from '../text/text';

/**
 * The percentage of one set on the phone, with its weight below. What is typed counts once it is a
 * percentage; anything else is marked, and gone when the field is left.
 */
export function PercentInput({
  slot,
  set,
  label,
  onChange,
}: {
  slot: SlotDocument;
  set: PlannedSet;
  label: string;
  onChange: (set: PlannedSet) => void;
}) {
  const [typed, setTyped] = useState<string | null>(null);
  const { weightOf } = useSlotLoad(slot);
  const wrong = typed !== null && typed.trim() !== '' && readPercent(typed) === null;
  const weight = weightOf(set.percent);
  const onType = (text: string) => {
    setTyped(text);
    const target = readPercent(text);
    if (target) onChange(withPercent(set, percentLabel(target)));
    else if (text.trim() === '') onChange(withPercent(set, null));
  };
  return (
    <span className="block">
      <input
        className="field"
        data-percent
        aria-label={label}
        aria-invalid={wrong || undefined}
        placeholder="75-80"
        value={typed ?? set.percent ?? ''}
        onChange={(event) => onType(event.target.value)}
        onBlur={() => setTyped(null)}
      />
      {(wrong || weight) && (
        <span className={`mt-1 block text-xs ${wrong ? 'text-rd' : 'tabular-nums text-mu'}`}>
          {wrong ? t('A number or a range, such as 75-80') : weight}
        </span>
      )}
    </span>
  );
}
