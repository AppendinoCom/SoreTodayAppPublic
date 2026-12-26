import { Link } from 'react-router-dom';
import type { ExerciseProgress } from '../../../api/types';
import { formatDay, formatMonthDay } from '../../../lib/format';
import { tellingFirst } from '../../../stats/recordGroups';
import { recordText } from '../../../stats/recordText';
import { useUnits } from '../../../stats/useStats';
import { Section } from '../../../ui/Section';
import { useCut } from '../../../ui/useCut';
import { recordRows } from './recordRows';
import { dayOf } from '../../../stats/moment';
import { t } from '../../../text/text';
import { countOfRecords } from '../../../text/counts';

const SHOWN = 6;

/** The bests of the whole log, and under them every record as it fell. */
export function AllRecords({ data }: { data: ExerciseProgress }) {
  const units = useUnits();
  // Of one workout the telling one first, as in the overview.
  const events = useCut(tellingFirst(data.events), SHOWN);
  const rows = recordRows(data.records, units);
  if (rows.length === 0) return null;
  return (
    <>
      <Section title={t('Records')} meta={t('Of the whole log')}>
        <ul>
          {rows.map((row) => (
            <li key={row.kind} className="border-b border-line">
              <Link
                to={`/progress/history/${row.workoutId}`}
                className="flex items-baseline justify-between gap-3 py-2 text-sm hover:bg-hover"
              >
                <span>
                  {row.label}
                  <span className="block text-xs text-mu">{formatDay(row.day)}</span>
                </span>
                <span className="font-medium tabular-nums">{row.value}</span>
              </Link>
            </li>
          ))}
        </ul>
      </Section>
      {events.rows.length > 0 && (
        <Section title={t('Every record')} meta={countOfRecords(data.events.length)}>
          <ul>
            {events.rows.map((event) => {
              const text = recordText(event, units);
              return (
                <li key={`${event.workout_id}${event.kind}`} className="border-b border-line">
                  <Link
                    to={`/progress/history/${event.workout_id}`}
                    className="grid grid-cols-[3.5rem_minmax(0,1fr)] gap-x-3 py-2 text-[13px] tabular-nums hover:bg-hover"
                  >
                    <span className="text-mu">{formatMonthDay(dayOf(event.started_at))}</span>
                    <span>
                      {text.label} <span className="font-medium">{text.value}</span>
                      <span className="block text-xs text-mu">
                        {t('before {before}', { before: text.before })}
                      </span>
                    </span>
                  </Link>
                </li>
              );
            })}
          </ul>
          {events.more}
        </Section>
      )}
    </>
  );
}
