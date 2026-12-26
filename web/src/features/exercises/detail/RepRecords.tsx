import { Link } from 'react-router-dom';
import type { ExerciseProgress } from '../../../api/types';
import { formatDay, formatMonthDay } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { useOpens } from '../../../stats/opens';
import { useUnits } from '../../../stats/useStats';
import { RangeBar } from '../../../ui/charts/Small';
import { Section } from '../../../ui/Section';
import { repRows } from './repRows';
import { dayOf } from '../../../stats/moment';
import { t } from '../../../text/text';

/** "1 rep", "11 reps", "2–5 reps": a range is counted by its end. */
const repsName = (reps: string) =>
  t('{count, plural, one{{reps} rep} other{{reps} reps}}', {
    count: Number(reps.split('\u2013').at(-1)),
    reps,
  });

/** The heaviest weight done for each number of reps, 1 to 12. */
export function RepRecords({ data }: { data: ExerciseProgress }) {
  const unit = useUnits().weight;
  const opens = useOpens();
  const records = data.rep_records;
  if (records.length === 0) return null;
  const top = Math.max(...records.map((record) => record.weight));
  return (
    <Section title={t('Rep records')} meta={t('A set counts for fewer reps too')}>
      <ul>
        {repRows(records).map(({ reps, record }) => (
          <li key={record.reps} className="border-b border-line">
            <Link
              to={opens.workout(record.workout_id).to}
              className="grid grid-cols-[2.75rem_minmax(0,1fr)_4.5rem_5.5rem] items-center gap-3 py-1.5 text-sm tabular-nums hover:bg-hover"
              aria-label={`${repsName(reps)}: ${formatWeightOf(record.weight, unit)}, ${formatMonthDay(dayOf(record.started_at))}`}
            >
              <span className="whitespace-nowrap text-right text-mu">{reps}</span>
              <RangeBar
                value={record.weight}
                top={top}
                tip={{
                  title: repsName(reps),
                  rows: [
                    {
                      name: t('Heaviest'),
                      color: 'var(--ac)',
                      value: formatWeightOf(record.weight, unit),
                    },
                  ],
                  note: t('Done × {reps} on {day}', {
                    reps: record.set_reps,
                    day: formatDay(dayOf(record.started_at)),
                  }),
                  opens: opens.workout(record.workout_id),
                }}
              />
              <span className="text-right font-medium">{formatWeightOf(record.weight, unit)}</span>
              <span className="text-right text-xs text-mu">
                {`× ${record.set_reps} · `}
                {formatMonthDay(dayOf(record.started_at))}
              </span>
            </Link>
          </li>
        ))}
      </ul>
    </Section>
  );
}
