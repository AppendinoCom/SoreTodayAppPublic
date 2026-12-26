import { ChevronLeft, ChevronRight } from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { RunDays } from '../../api/types';
import { cn } from '../../ui/cn';
import { ErrorState, SectionCard, Spinner } from '../../ui/States';
import { Status } from '../../ui/Status';
import { programPlanPath } from '../../programs/paths';
import { useRunDays } from '../../programs/runDays';
import { dayNameOf, useRunSkips } from '../../programs/runSkips';
import { usePlanUnit } from '../../programs/useProgramDocuments';
import { lowerUnit } from '../../editor/planUnit';
import { DAY_STATUS, DayActions } from './DayActions';
import { t } from '../../text/text';

function WeekDays({ view, weekNumber }: { view: RunDays; weekNumber: number }) {
  const skips = useRunSkips(view.program_id);
  const week = view.weeks.find((w) => w.week_number === weekNumber)?.days ?? [];
  return (
    <ul className="divide-y divide-bd lg:-mt-3 lg:divide-line">
      {week.map((day) => (
        <li key={day.day_id} className="flex flex-wrap items-center gap-3 py-2.5">
          <span className="min-w-0 grow">
            <span
              className={cn('block truncate font-medium', day.status === 'skipped' && 'text-mu')}
            >
              {day.status === 'rest' ? (
                dayNameOf(day)
              ) : (
                <Link
                  to={programPlanPath(view.program_id, day.week_number, day.day_id)}
                  className="hover:underline"
                >
                  {dayNameOf(day)}
                </Link>
              )}
            </span>
          </span>
          <Status tone={DAY_STATUS[day.status].tone}>{DAY_STATUS[day.status].label}</Status>
          <DayActions {...{ run: view, day, week, skips }} />
        </li>
      ))}
    </ul>
  );
}

/** The days of a week of the program followed, where each stands, and skipping them (ADR 0007). */
export function RunDaysCard({ programId }: { programId: string }) {
  const query = useRunDays(programId);
  const unit = usePlanUnit(programId);
  const [picked, setPicked] = useState<number | null>(null);
  if (query.isPending) return <Spinner />;
  if (query.isError) {
    return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  }
  const view = query.data;
  const weeks = view.weeks.map((w) => w.week_number);
  const current = view.next?.week_number ?? weeks[weeks.length - 1] ?? 1;
  const week = picked !== null && weeks.includes(picked) ? picked : current;
  const at = weeks.indexOf(week);
  return (
    <SectionCard
      title={t('{unit, select, Cycle{Cycle} other{Week}} {week} of {count}', {
        unit,
        week,
        count: weeks.length,
      })}
      description={
        week === current
          ? t('The {word, select, cycle{cycle} other{week}} the program is up to', {
              word: lowerUnit(unit),
            })
          : undefined
      }
      actions={
        <span className="flex gap-1">
          <button
            type="button"
            aria-label={t('{unit, select, Cycle{Cycle} other{Week}} before', { unit })}
            className="btn btn-ghost btn-icon"
            disabled={at <= 0}
            onClick={() => setPicked(weeks[at - 1] ?? week)}
          >
            <ChevronLeft size={18} />
          </button>
          <button
            type="button"
            aria-label={t('{unit, select, Cycle{Cycle} other{Week}} after', { unit })}
            className="btn btn-ghost btn-icon"
            disabled={at >= weeks.length - 1}
            onClick={() => setPicked(weeks[at + 1] ?? week)}
          >
            <ChevronRight size={18} />
          </button>
        </span>
      }
    >
      <WeekDays view={view} weekNumber={week} />
    </SectionCard>
  );
}
