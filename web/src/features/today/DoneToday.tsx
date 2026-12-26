import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import type { RecentTraining } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useWellnessFocus } from '../../prefs/useWellnessFocus';
import { Status } from '../../ui/Status';
import { recordNames, type DayDone } from './dayDone';
import type { NextTraining } from './restView';
import { SomethingElse } from './SomethingElse';
import type { TodaySoFar } from './useHomeData';
import { countOfRecords } from '../../text/counts';
import { t } from '../../text/text';

const ROW = 'flex flex-wrap items-baseline justify-between gap-x-4 border-b border-line py-2.5';

/** `2 records: Bench Press, Squat`: what today's training brought. */
export function RecordsToday({ day, done }: { day: string; done: DayDone }) {
  const { api } = useAuth();
  const { data } = useQuery({
    queryKey: ['workouts', 'records-today', day],
    queryFn: () => api.get<RecentTraining>('/v1/stats/recent', { days: 1, day }),
  });
  const isProgressHidden = useWellnessFocus();
  if (!data || data.records === 0) return null;
  const records = countOfRecords(data.records);
  return (
    <p className="mt-3 text-[13.5px]">
      {isProgressHidden ? (
        <span className="font-medium">{records}</span>
      ) : (
        <Link to="/progress/records" className="font-medium hover:underline">
          {records}
        </Link>
      )}
      <span className="text-mu">: {recordNames(data, done).join(', ')}</span>
    </p>
  );
}

/** The workouts of today, each with its numbers and the way into it. */
export function DoneList({ done }: { done: DayDone }) {
  return (
    <ul className="text-[13.5px]">
      {done.sessions.map(({ id, title, facts, to }) => (
        <li key={id} className={ROW}>
          <Link to={to} className="min-w-0 font-medium hover:underline">
            {title}
          </Link>
          <span className="tabular-nums text-mu">{facts}</span>
        </li>
      ))}
      {done.total && (
        <li className={ROW}>
          <span className="text-mu">{t('Total')}</span>
          <span className="tabular-nums">{done.total}</span>
        </li>
      )}
    </ul>
  );
}

/** What is trained after today, and the way to it. */
export function UpNextLine({ next }: { next: NextTraining }) {
  return (
    <p className="mt-4 text-[13.5px]">
      <span className="text-mu">{t('Up next · {when}', { when: next.when })}</span>
      <br />
      <Link to={next.to} className="link font-medium">
        {next.title}
      </Link>
    </p>
  );
}

export const doneTitle = ({ sessions }: DayDone): string =>
  sessions.length === 1
    ? (sessions[0]?.title ?? '')
    : t('{count, plural, one{{count} session} other{{count} sessions}}', {
        count: sessions.length,
      });

/** Today is done: what was trained with its numbers, the records and what comes next. */
export function DoneDetails({ day, today }: { day: string; today: TodaySoFar }) {
  if (!today.done) return null;
  return (
    <>
      <div className="mt-3">
        <DoneList done={today.done} />
      </div>
      <RecordsToday day={day} done={today.done} />
      {today.after && <UpNextLine next={today.after} />}
      <div className="mt-4 flex flex-wrap gap-2">
        <SomethingElse />
      </div>
    </>
  );
}

/** Home's first section once nothing of today is left. */
export function DoneSection({ day, today }: { day: string; today: TodaySoFar }) {
  if (!today.done) return null;
  return (
    <section aria-label={t('Done for today')}>
      <p className="text-xs">
        <Status tone="ok">{t('Done for today')}</Status>
      </p>
      <h2 className="mt-1 text-[28px] font-semibold leading-[1.15] tracking-[-0.025em]">
        {doneTitle(today.done)}
      </h2>
      <DoneDetails day={day} today={today} />
    </section>
  );
}

/** What was trained today while more of it is left. */
export function DoneAlready({ done }: { done: DayDone | null }) {
  if (!done) return null;
  return (
    <div className="mt-6">
      <h3 className="border-b border-line pb-1 text-xs text-mu">{t('Done today')}</h3>
      <DoneList done={done} />
    </div>
  );
}

/** What yesterday left undone, over what today holds. */
export function MissedYesterday({ missed }: { missed: string | null }) {
  return missed && <Status tone="warn">{t('Missed yesterday: {missed}', { missed })}</Status>;
}
