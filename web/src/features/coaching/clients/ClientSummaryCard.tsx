import { Link } from 'react-router-dom';
import type { CoachClientSummary } from '../../../api/types';
import { clientWorkoutPath } from '../../../coaching/clientPlace';
import { formatDay } from '../../../lib/format';
import { lastWorkoutDay, programWeek, weekDone } from './overviewFormat';
import { planText, routineText } from '../../../text/planTexts';
import { t } from '../../../text/text';

interface StatProps {
  label: string;
  value: string;
  detail?: string;
  /** What the value opens. */
  to?: string;
}

function Stat({ label, value, detail, to }: StatProps) {
  return (
    <div className="min-w-0">
      <p className="eyebrow">{label}</p>
      <p className="mt-1 truncate text-card-title tabular-nums lg:text-[15px]">
        {to ? (
          <Link to={to} className="hover:underline">
            {value}
          </Link>
        ) : (
          value
        )}
      </p>
      {detail && <p className="mt-0.5 truncate text-xs text-mu">{detail}</p>}
    </div>
  );
}

/** The same numbers as the client's row of the overview. */
export function ClientSummaryCard({ summary }: { summary: CoachClientSummary }) {
  const { program, week, last_workout: last } = summary;
  return (
    <div className="card grid grid-cols-2 gap-4 p-4 md:grid-cols-4 lg:gap-x-8">
      <Stat
        label={t('Last workout')}
        value={last ? routineText(last.title) : '—'}
        detail={last ? lastWorkoutDay(summary) : t('No workouts yet')}
        to={last ? clientWorkoutPath(summary.client.user_id, last.id) : undefined}
      />
      <Stat
        label={t('This week')}
        value={weekDone(week)}
        detail={week.planned > 0 ? t('done of planned') : t('done, nothing planned')}
      />
      <Stat
        label={t('Records this week')}
        value={String(week.records)}
        detail={t('Since {day}', { day: formatDay(week.start) })}
      />
      <Stat
        label={t('Program')}
        value={program ? planText(program.name) : t('None')}
        detail={
          program === null
            ? undefined
            : [
                programWeek(program),
                ...(program.paused ? [t('paused')] : []),
                ...(program.ends_soon ? [t('ends soon')] : []),
              ].join(' · ')
        }
      />
    </div>
  );
}
