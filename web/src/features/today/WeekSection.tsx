import { Link } from 'react-router-dom';
import { formatMonthDay, formatShortWeekday, parseDay } from '../../lib/format';
import { cn } from '../../ui/cn';
import { Section } from '../../ui/Section';
import type { WeekColumn, WeekEntry } from './homeWeek';
import { WeekFoot } from './WeekFoot';
import { routineText } from '../../text/planTexts';
import { t, tc } from '../../text/text';

const STATE_LABEL: Record<WeekEntry['state'], string> = {
  done: t('done'),
  running: t('in progress'),
  next: t('up next'),
  planned: t('planned'),
  rest: tc('day', 'rest'),
};

function EntryTitle({ entry }: { entry: WeekEntry }) {
  const title = (
    <>
      {routineText(entry.title)}
      <span className="sr-only">, {STATE_LABEL[entry.state]}</span>
    </>
  );
  if (!entry.to) return title;
  return (
    <Link to={entry.to} className="hover:underline">
      {title}
    </Link>
  );
}

function DayEntry({ entry }: { entry: WeekEntry }) {
  return (
    <li className="min-w-0 text-[13px] leading-[1.35]">
      <p
        className={cn(
          '[overflow-wrap:anywhere]',
          entry.state === 'rest' ? 'text-mu' : 'font-medium',
        )}
      >
        {entry.state === 'done' && (
          <span
            className="mr-1.5 inline-block h-1.5 w-1.5 -translate-y-px rounded-full bg-gr"
            aria-hidden
          />
        )}
        <EntryTitle entry={entry} />
      </p>
      {entry.detail && <p className="text-xs text-mu">{entry.detail}</p>}
    </li>
  );
}

function DayColumn({ column }: { column: WeekColumn }) {
  return (
    <li className="min-w-0 py-2.5 max-wide:grid max-wide:grid-cols-[92px_minmax(0,1fr)] max-wide:gap-x-3 max-wide:border-b max-wide:border-line wide:pb-3.5">
      <p
        className={cn(
          'text-xs tabular-nums',
          column.isToday ? 'font-semibold text-acd' : 'text-mu',
        )}
      >
        {formatShortWeekday(column.day)} {parseDay(column.day).getDate()}
        {column.isToday && ` · ${t('today')}`}
      </p>
      <ul className="space-y-1.5 wide:mt-1.5">
        {column.entries.length === 0 ? (
          <li className="text-[13px] text-mu" aria-label={t('Nothing planned')}>
            –
          </li>
        ) : (
          column.entries.map((entry) => <DayEntry key={entry.id} entry={entry} />)
        )}
      </ul>
    </li>
  );
}

/** The week as seven columns, or seven rows while the window is too narrow for the names. */
export function WeekSection({
  columns,
  sum,
}: {
  columns: readonly WeekColumn[];
  sum: string | null;
}) {
  const first = columns[0]?.day;
  const last = columns.at(-1)?.day;
  return (
    <Section
      title={t('This week')}
      meta={first && last && `${formatMonthDay(first)} – ${formatMonthDay(last)}`}
      actions={
        <Link to="/workouts/plan" className="text-[13px] text-mu hover:text-tx hover:underline">
          {t('Weekly plan')}
        </Link>
      }
    >
      <ol className="wide:grid wide:grid-cols-7 wide:gap-x-3">
        {columns.map((column) => (
          <DayColumn key={column.day} column={column} />
        ))}
      </ol>
      <WeekFoot sum={sum} className="pt-2.5 wide:border-t wide:border-line" />
    </Section>
  );
}
