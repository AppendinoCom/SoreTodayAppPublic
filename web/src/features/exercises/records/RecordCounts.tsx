import { muscleWord } from '../../../catalog/shownWords';
import type { RecordEvent } from '../../../api/types';
import { countRecords, filterRecords, type RecordFilter } from '../../../stats/recordGroups';
import { recordLabel } from '../../../stats/words';
import { RangeBar } from '../../../ui/charts/Small';
import { cn } from '../../../ui/cn';
import { Section } from '../../../ui/Section';
import { t } from '../../../text/text';

interface CountsProps {
  events: readonly RecordEvent[];
  filter: RecordFilter;
  onChange: (change: Partial<RecordFilter>) => void;
}

/** How many records fell of each kind and for each muscle; a row narrows the timeline to it. */
export function RecordCounts({ events, filter, onChange }: CountsProps) {
  const kinds = countRecords(filterRecords(events, { ...filter, kind: '' }), (event) => [
    event.kind,
  ]);
  const muscles = countRecords(
    filterRecords(events, { ...filter, muscle: '' }),
    (event) => event.muscles,
  );
  return (
    <>
      <Section title={t('By kind')}>
        <CountRows
          rows={kinds.map(({ key, count }) => ({
            key,
            count,
            label: recordLabel(key as RecordEvent['kind']),
          }))}
          picked={filter.kind}
          onPick={(kind) => onChange({ kind: kind as RecordFilter['kind'] })}
        />
      </Section>
      {muscles.length > 0 && (
        <Section title={t('By main muscle')}>
          <CountRows
            rows={muscles.map(({ key, count }) => ({ key, count, label: muscleWord(key) }))}
            picked={filter.muscle}
            onPick={(muscle) => onChange({ muscle })}
          />
        </Section>
      )}
    </>
  );
}

function CountRows({
  rows,
  picked,
  onPick,
}: {
  rows: readonly { key: string; label: string; count: number }[];
  picked: string;
  onPick: (key: string) => void;
}) {
  const top = Math.max(1, ...rows.map((row) => row.count));
  return (
    <ul>
      {rows.map((row) => {
        const isPicked = row.key === picked;
        return (
          <li key={row.key} className="border-b border-line">
            <button
              type="button"
              aria-pressed={isPicked}
              className={cn(
                'grid w-full grid-cols-[6rem_minmax(0,1fr)_2.5rem] items-center gap-3 py-1.5 text-left text-sm hover:bg-hover',
                isPicked && 'font-semibold',
                picked !== '' && !isPicked && 'text-mu',
              )}
              onClick={() => onPick(isPicked ? '' : row.key)}
            >
              <span className="truncate">{row.label}</span>
              <RangeBar
                value={row.count}
                top={top}
                tip={{
                  title: row.label,
                  rows: [{ name: t('Records'), color: 'var(--ac)', value: String(row.count) }],
                  opens: {
                    text: isPicked ? t('Shows all records') : t('Shows only these records'),
                  },
                }}
              />
              <span className="text-right tabular-nums">{row.count}</span>
            </button>
          </li>
        );
      })}
    </ul>
  );
}
