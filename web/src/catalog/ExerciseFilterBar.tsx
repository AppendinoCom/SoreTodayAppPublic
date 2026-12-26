import { Search } from 'lucide-react';
import { CheckLabel } from '../ui/CheckLabel';
import { cn } from '../ui/cn';
import { MultiSelect } from '../ui/MultiSelect';
import type { ExerciseFilter, ExerciseIndex, Listed } from './exerciseIndex';
import { equipmentGroups, equipmentText, muscleGroups, musclesText } from './filterWords';
import { t } from '../text/text';

type Change = (change: Partial<ExerciseFilter>) => void;

export function ExerciseSearch({
  query,
  onChange,
  autoFocus,
  className,
}: {
  query: string;
  onChange: Change;
  autoFocus?: boolean | undefined;
  className?: string | undefined;
}) {
  return (
    <label className={cn('relative block', className)}>
      <span className="sr-only">{t('Search exercises')}</span>
      <Search
        size={16}
        aria-hidden
        className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-li"
      />
      <input
        autoFocus={autoFocus}
        className="field pl-9"
        placeholder={t('Name or muscle')}
        value={query}
        onChange={(event) => onChange({ query: event.target.value })}
      />
    </label>
  );
}

/** The muscles and the equipment to narrow a list of exercises to, several of each. */
export function ExerciseFilterFields({
  index,
  filter,
  onChange,
  className,
}: {
  index: ExerciseIndex<Listed>;
  filter: ExerciseFilter;
  onChange: Change;
  className?: string | undefined;
}) {
  return (
    <>
      <MultiSelect
        className={className}
        label={t('Muscles')}
        all={t('All muscles')}
        text={musclesText(filter.muscles)}
        groups={() => muscleGroups(index, filter)}
        value={filter.muscles}
        onChange={(muscles) => onChange({ muscles })}
      />
      <MultiSelect
        className={className}
        label={t('Equipment')}
        all={t('All equipment')}
        text={equipmentText(filter.equipment)}
        groups={() => equipmentGroups(index, filter)}
        value={filter.equipment}
        onChange={(equipment) => onChange({ equipment })}
      />
    </>
  );
}

/** Leaves out what the gym trained at has no equipment for; nothing without a gym. */
export function GymOnly({
  gym,
  checked,
  onChange,
  className,
}: {
  gym: string | null;
  checked: boolean;
  onChange: (checked: boolean) => void;
  className?: string | undefined;
}) {
  if (gym === null) return null;
  return (
    <CheckLabel checked={checked} onChange={onChange} className={cn('max-w-full', className)}>
      <span className="truncate">{t('Only what {gym} has', { gym })}</span>
    </CheckLabel>
  );
}
