import { Search } from 'lucide-react';
import { useState } from 'react';
import {
  searchEquipment,
  toggledItem,
  withCategory,
  type EquipmentCategory,
} from '../../gyms/equipment';
import { CheckLabel } from '../../ui/CheckLabel';
import { FoldRow } from '../../ui/FoldRow';
import { SectionCard } from '../../ui/States';
import { t } from '../../text/text';

interface EquipmentProps {
  categories: readonly EquipmentCategory[];
  items: ReadonlySet<string>;
  onChange: (items: Set<string>) => void;
}

function ItemChecks({
  category,
  items,
  onChange,
}: Omit<EquipmentProps, 'categories'> & { category: EquipmentCategory }) {
  return (
    <div className="grid gap-x-8 sm:grid-cols-2 xl:grid-cols-3">
      {category.items.map(({ id, name }) => (
        <CheckLabel
          key={id}
          checked={items.has(id)}
          onChange={() => onChange(toggledItem(items, id))}
        >
          <span className="min-w-0">{name}</span>
        </CheckLabel>
      ))}
    </div>
  );
}

function CategoryRow({
  category,
  items,
  onChange,
  first,
}: Omit<EquipmentProps, 'categories'> & { category: EquipmentCategory; first: boolean }) {
  const [open, setOpen] = useState(first);
  const ticked = category.items.filter(({ id }) => items.has(id));
  const set = (on: boolean) => onChange(withCategory(items, category, on));
  return (
    <FoldRow
      title={category.name}
      summary={ticked.map(({ name }) => name).join(', ') || undefined}
      aside={t('{ticked} of {all}', { ticked: ticked.length, all: category.items.length })}
      open={open}
      onToggle={() => setOpen(!open)}
    >
      <ItemChecks {...{ category, items, onChange }} />
      <div className="mt-1.5 flex gap-4 text-[13px]">
        <button
          type="button"
          className="link disabled:text-li disabled:no-underline"
          disabled={ticked.length === category.items.length}
          onClick={() => set(true)}
        >
          {t('Select all')}
        </button>
        <button
          type="button"
          className="link disabled:text-li disabled:no-underline"
          disabled={ticked.length === 0}
          onClick={() => set(false)}
        >
          {t('Clear')}
        </button>
      </div>
    </FoldRow>
  );
}

function SearchResult({ categories, items, onChange, query }: EquipmentProps & { query: string }) {
  const found = searchEquipment(categories, query);
  if (found.length === 0)
    return (
      <p className="py-3 text-[13px] text-mu">
        {t('No equipment matches “{query}”.', { query: query.trim() })}
      </p>
    );
  return found.map((category) => (
    <section key={category.id} aria-label={category.name} className="pt-3">
      <h3 className="text-[13px] text-mu">{category.name}</h3>
      <ItemChecks {...{ category, items, onChange }} />
    </section>
  ));
}

/** Everything a gym can have, ticked by category or found by name. */
export function EquipmentSection({ categories, items, onChange }: EquipmentProps) {
  const [query, setQuery] = useState('');
  const [startsEmpty] = useState(items.size === 0);
  return (
    <SectionCard
      title={t('Equipment')}
      actions={
        <span className="text-[13px] tabular-nums text-mu">
          {items.size === 0
            ? t('None selected')
            : t('{count, plural, other{{count} selected}}', { count: items.size })}
        </span>
      }
    >
      {items.size === 0 && (
        <p className="mb-3 text-[13px] text-mu">
          {t(
            'Nothing selected yet, so only bodyweight exercises fit. Tick what this gym has below.',
          )}
        </p>
      )}
      <label className="relative mb-1 block max-w-sm">
        <span className="sr-only">{t('Search equipment')}</span>
        <Search
          size={14}
          className="pointer-events-none absolute left-2.5 top-1/2 -translate-y-1/2 text-mu"
          aria-hidden
        />
        <input
          type="search"
          className="field pl-8"
          placeholder={t('Search equipment')}
          value={query}
          onChange={(event) => setQuery(event.target.value)}
        />
      </label>
      {query.trim() !== '' && <SearchResult {...{ categories, items, onChange, query }} />}
      <div hidden={query.trim() !== ''}>
        {categories.map((category, index) => (
          <CategoryRow
            key={category.id}
            {...{ category, items, onChange }}
            first={startsEmpty && index === 0}
          />
        ))}
      </div>
    </SectionCard>
  );
}
