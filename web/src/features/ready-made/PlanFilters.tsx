import { Search, SlidersHorizontal } from 'lucide-react';
import { useId, useState, type ReactNode } from 'react';
import { cn } from '../../ui/cn';
import {
  criteriaOf,
  NO_FILTER,
  PLAN_AUDIENCES,
  PLAN_DAYS,
  PLAN_LEVELS,
  PLAN_TYPES,
  toggled,
  type PlanFilter,
} from './planFilter';
import { AUDIENCE_NAME, criterionText, LEVEL_NAME, plansText, TYPE_NAME } from './planWords';
import { t } from '../../text/text';

/** A name and the words to pick from; more than one of them may be on. */
function Choices({ label, children }: { label: string; children: ReactNode }) {
  const id = useId();
  return (
    <div
      role="group"
      aria-labelledby={id}
      className="lg:flex lg:items-baseline lg:gap-3 lg:text-[13px]"
    >
      <span id={id} className="label lg:mb-0 lg:shrink-0">
        {label}
      </span>
      <div className="flex flex-wrap gap-2 lg:gap-x-1 lg:gap-y-0">{children}</div>
    </div>
  );
}

function Word({ on, onClick, children }: { on: boolean; onClick: () => void; children: string }) {
  return (
    <button
      type="button"
      className={cn('chip', on && 'chip-active')}
      aria-pressed={on}
      onClick={onClick}
    >
      {children}
    </button>
  );
}

function FilterGroups({
  filter,
  onChange,
}: {
  filter: PlanFilter;
  onChange: (change: Partial<PlanFilter>) => void;
}) {
  return (
    <>
      <Choices label={t('Type')}>
        {PLAN_TYPES.map((type) => (
          <Word
            key={type}
            on={filter.types.includes(type)}
            onClick={() => onChange({ types: toggled(filter.types, type) })}
          >
            {TYPE_NAME[type]}
          </Word>
        ))}
      </Choices>
      <Choices label={t('Days a week')}>
        {PLAN_DAYS.map((count) => (
          <Word
            key={count}
            on={filter.days.includes(count)}
            onClick={() => onChange({ days: toggled(filter.days, count) })}
          >
            {`${count}`}
          </Word>
        ))}
      </Choices>
      <Choices label={t('Experience')}>
        {PLAN_LEVELS.map((level) => (
          <Word
            key={level}
            on={filter.levels.includes(level)}
            onClick={() => onChange({ levels: toggled(filter.levels, level) })}
          >
            {LEVEL_NAME[level]}
          </Word>
        ))}
      </Choices>
      <Choices label={t('Who it is for')}>
        <Word on={filter.audience === null} onClick={() => onChange({ audience: null })}>
          {t('Anyone')}
        </Word>
        {PLAN_AUDIENCES.map((audience) => (
          <Word
            key={audience}
            on={filter.audience === audience}
            onClick={() => onChange({ audience })}
          >
            {AUDIENCE_NAME[audience]}
          </Word>
        ))}
      </Choices>
    </>
  );
}

/** The search and the filters. Below `lg` the filters open under a button that counts them. */
export function PlanFilters({
  text,
  onText,
  filter,
  onFilter,
}: {
  text: string;
  onText: (text: string) => void;
  filter: PlanFilter;
  onFilter: (filter: PlanFilter) => void;
}) {
  const [open, setOpen] = useState(false);
  const picked = criteriaOf(filter).filter((criterion) => criterion !== 'query').length;
  return (
    <div className="space-y-4 lg:space-y-3">
      <div className="flex gap-2">
        <label className="relative block min-w-0 flex-1 lg:max-w-xs">
          <span className="sr-only">{t('Search by name')}</span>
          <Search
            size={16}
            className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-li"
            aria-hidden
          />
          <input
            className="field pl-9"
            type="search"
            placeholder={t('Search by name')}
            value={text}
            onChange={(event) => onText(event.target.value)}
          />
        </label>
        <button
          type="button"
          className="btn btn-secondary lg:hidden"
          aria-expanded={open}
          aria-controls="plan-filters"
          onClick={() => setOpen(!open)}
        >
          <SlidersHorizontal size={16} aria-hidden />
          {picked > 0 ? t('Filter ({count})', { count: picked }) : t('Filter')}
        </button>
      </div>
      <div
        id="plan-filters"
        className={cn(
          'space-y-3 lg:flex lg:flex-wrap lg:gap-x-8 lg:gap-y-1 lg:space-y-0',
          !open && 'max-lg:hidden',
        )}
      >
        <FilterGroups
          filter={filter}
          onChange={(change) => onFilter({ ...filter, ...change, query: text.trim() })}
        />
      </div>
    </div>
  );
}

/** How many plans fit, what was asked for and the way to clear it all at once. */
export function FoundLine({
  filter,
  count,
  onClear,
}: {
  filter: PlanFilter;
  count: number;
  onClear: (filter: PlanFilter) => void;
}) {
  const asked = criteriaOf(filter);
  return (
    <p className="mt-4 flex flex-wrap items-baseline gap-x-3 gap-y-1 text-[13px] text-mu lg:mt-3">
      <span role="status" className="tabular-nums">
        {plansText(count)}
      </span>
      {asked.length > 0 && (
        <>
          <span className="min-w-0 lg:sr-only">
            {asked.map((criterion) => criterionText(filter, criterion)).join(' · ')}
          </span>
          <button type="button" className="link" onClick={() => onClear(NO_FILTER)}>
            {t('Clear filters')}
          </button>
        </>
      )}
    </p>
  );
}
