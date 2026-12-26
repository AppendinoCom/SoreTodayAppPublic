import { Check } from 'lucide-react';
import { OTHER_NAME } from '../../cardio/plannedActivity';
import type { CardioCatalogue, CardioSettings } from '../../cardio/types';
import { useWhose, type Whose } from '../../coaching/useWhose';
import { useDesktop } from '../../ui/useDesktop';
import { cn } from '../../ui/cn';
import type { Choice } from './planItem';
import { t } from '../../text/text';

interface Group {
  label: string;
  choices: readonly { id: Choice; name: string }[];
}

/** Everything the week can hold: the activities `whose` it is does first, the others last. */
export function choiceGroups(
  catalogue: CardioCatalogue,
  settings: Pick<CardioSettings, 'skipped'> | undefined,
  whose: Whose,
): Group[] {
  const skipped = new Set(settings?.skipped);
  const cardio = catalogue.activities.filter(({ id }) => id !== 'other');
  const groups: Group[] = [
    { label: t('Cardio'), choices: cardio.filter(({ id }) => !skipped.has(id)) },
    {
      label: t('Other'),
      choices: Object.entries(OTHER_NAME).map(([id, name]) => ({ id: id as Choice, name })),
    },
    {
      label: whose === 'their' ? t('Not in their activities') : t('Not in your activities'),
      choices: cardio.filter(({ id }) => skipped.has(id)),
    },
  ];
  return groups.filter(({ choices }) => choices.length > 0);
}

export const useChoiceGroups = (
  catalogue: CardioCatalogue,
  settings: Pick<CardioSettings, 'skipped'> | undefined,
): Group[] => choiceGroups(catalogue, settings, useWhose());

/** What is planned: a list beside the session on the desktop, a select on the phone. */
export function ActivityList({
  groups,
  value,
  onChange,
}: {
  groups: readonly Group[];
  value: Choice;
  onChange: (choice: Choice) => void;
}) {
  const desktop = useDesktop();
  if (!desktop)
    return (
      <label className="block">
        <span className="label">{t('What')}</span>
        <select
          className="field"
          value={value}
          onChange={(event) => onChange(event.target.value as Choice)}
        >
          {groups.map(({ label, choices }) => (
            <optgroup key={label} label={label}>
              {choices.map(({ id, name }) => (
                <option key={id} value={id}>
                  {name}
                </option>
              ))}
            </optgroup>
          ))}
        </select>
      </label>
    );
  return (
    <div role="radiogroup" aria-label={t('What')}>
      {groups.map(({ label, choices }) => (
        <div key={label} className="mb-4">
          <h2 className="border-b border-line pb-1.5 text-[12px] text-mu">{label}</h2>
          {choices.map(({ id, name }) => (
            <button
              key={id}
              type="button"
              role="radio"
              aria-checked={id === value}
              className={cn(
                'flex w-full items-center justify-between rounded-[6px] px-1.5 py-1 text-left text-[13.5px] hover:bg-hover',
                id === value && 'font-semibold',
              )}
              onClick={() => onChange(id)}
            >
              <span className="truncate">{name}</span>
              {id === value && <Check size={14} className="shrink-0 text-ac" aria-hidden />}
            </button>
          ))}
        </div>
      ))}
    </div>
  );
}
