import type { SlotDocument } from '../model';
import { withMaxOf } from '../percent';
import { ANOTHER, usePercentMax } from '../usePercentMax';
import type { OnSlotChange } from '../slotPatches';
import { Choice } from './SlotFields';
import { t } from '../../text/text';

/** Whose maximum the percentages count from, and what is known of it. */
export function PercentMaxField({
  slot,
  onChange,
  onPickMax,
}: {
  slot: SlotDocument;
  onChange: OnSlotChange;
  /** Opens the library for another exercise. */
  onPickMax: () => void;
}) {
  const { value, options, about } = usePercentMax(slot);
  return (
    <>
      <Choice
        label={t('1RM of')}
        value={value}
        options={options}
        onPick={(id) =>
          id === ANOTHER ? onPickMax() : onChange(withMaxOf(id), t('change the maximum'))
        }
      />
      {about && <p className="pb-1 text-xs text-mu">{about}</p>}
    </>
  );
}

/** Opens the percentages of an exercise that has none; until then nothing else shows of them. */
export function PercentOpener({ onOpen }: { onOpen: () => void }) {
  return (
    <button type="button" className="link py-1 text-[13px]" onClick={onOpen}>
      {t('Load in % of 1RM')}
    </button>
  );
}
