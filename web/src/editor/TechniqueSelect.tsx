import { useState } from 'react';
import { TextCell } from '../ui/TextCell';
import type { Technique } from './techniques';
import { t } from '../text/text';

/** The named technique of the last sets, picked from the program's own or added to it. */
export function TechniqueSelect({
  techniques,
  value,
  selectClass,
  fieldClass,
  onPick,
  onCreate,
}: {
  techniques: readonly Technique[];
  value: string;
  selectClass: string;
  fieldClass: string;
  onPick: (id: string) => void;
  onCreate: (name: string) => void;
}) {
  const [naming, setNaming] = useState(false);
  if (naming)
    return (
      <TextCell
        look={fieldClass}
        autoFocus
        value=""
        label={t('Name of the new technique')}
        placeholder={t('e.g. Myo-reps')}
        onCommit={onCreate}
        onKeyDown={(event) => (event.key === 'Enter' || event.key === 'Escape') && setNaming(false)}
      />
    );
  const isKnown = techniques.some(({ id }) => id === value);
  return (
    <select
      className={selectClass}
      aria-label={t('Technique')}
      value={value}
      onChange={(event) =>
        event.target.value === '+' ? setNaming(true) : onPick(event.target.value)
      }
    >
      <option value="">{t('None')}</option>
      {techniques.map(({ id, name }) => (
        <option key={id} value={id}>
          {name}
        </option>
      ))}
      {value && !isKnown && <option value={value}>{value}</option>}
      <option value="+">{t('New technique…')}</option>
    </select>
  );
}

/** What the program says of the technique picked. */
export function TechniqueText({ techniques, id }: { techniques: Technique[]; id: string }) {
  const text = techniques.find((technique) => technique.id === id)?.description;
  return text ? <p className="pb-1 text-xs text-mu">{text}</p> : null;
}
