import { CircleAlert, CircleCheck, Gift, SkipForward, Trophy, UsersRound } from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { CoachClientSummary, CoachFeedEvent } from '../../../api/types';
import { clientPath, clientWorkoutPath } from '../../../coaching/clientPlace';
import { formatMemberId, personLabel } from '../../../coaching/coachingFormat';
import { useCoachOverview } from '../../../coaching/useCoachOverview';
import { DataTable, type Column } from '../../../ui/DataTable';
import { EmptyState, ErrorState, PageLoader, SectionCard } from '../../../ui/States';
import { AssignPlanDialog } from './AssignPlanDialog';
import {
  lastWorkoutDay,
  programWeek,
  weekDone,
  feedPath,
  feedText,
  feedWhen,
} from './overviewFormat';
import { planText, routineText } from '../../../text/planTexts';
import { t } from '../../../text/text';

const clientHref = (summary: CoachClientSummary) => clientPath(summary.client.user_id);

function ProgramCell({ summary }: { summary: CoachClientSummary }) {
  const { program } = summary;
  if (program === null) return <span className="text-mu">{t('No program')}</span>;
  return (
    <span className="block min-w-0">
      <span className="block truncate">{planText(program.name)}</span>
      <span className="block text-xs text-mu">
        {programWeek(program)}
        {program.paused && ` · ${t('paused')}`}
        {program.ends_soon && !program.paused && (
          <span className="text-am"> · {t('ends soon')}</span>
        )}
      </span>
    </span>
  );
}

const COLUMNS: readonly Column<CoachClientSummary>[] = [
  {
    key: 'client',
    header: t('Client'),
    cell: (s) => (
      <span className="block min-w-0">
        <span className="block truncate font-medium">{personLabel(s.client)}</span>
        <span className="block font-mono text-xs text-mu">
          {formatMemberId(s.client.member_id)}
        </span>
      </span>
    ),
  },
  {
    key: 'last',
    header: t('Last workout'),
    cell: (s) => (
      <span className="block min-w-0">
        {s.last_workout ? (
          // Over the row's own link, which opens the client.
          <Link
            to={clientWorkoutPath(s.client.user_id, s.last_workout.id)}
            className="relative z-[1] block w-fit max-w-full truncate hover:underline"
          >
            {routineText(s.last_workout.title)}
          </Link>
        ) : (
          <span className="block">—</span>
        )}
        <span className="block text-xs text-mu">{lastWorkoutDay(s)}</span>
      </span>
    ),
  },
  {
    key: 'week',
    header: t('This week'),
    numeric: true,
    width: 'w-28',
    cell: (s) => weekDone(s.week),
  },
  {
    key: 'records',
    header: t('Records'),
    numeric: true,
    width: 'w-24',
    cell: (s) => s.week.records,
  },
  { key: 'program', header: t('Program'), width: 'w-72', cell: (s) => <ProgramCell summary={s} /> },
];

function ClientCards({ clients }: { clients: CoachClientSummary[] }) {
  return (
    <ul className="card divide-y divide-divider lg:hidden">
      {clients.map((s) => (
        <li key={s.client.user_id}>
          <Link to={clientHref(s)} className="block px-4 py-3 hover:bg-seg">
            <span className="flex items-baseline justify-between gap-3">
              <span className="truncate font-semibold">{personLabel(s.client)}</span>
              <span className="shrink-0 font-mono text-sm tabular-nums">{weekDone(s.week)}</span>
            </span>
            <span className="mt-0.5 block truncate text-xs text-mu">
              {s.last_workout
                ? `${routineText(s.last_workout.title)} · ${lastWorkoutDay(s)}`
                : t('No workouts yet')}
              {s.week.records > 0 &&
                ` · ${t(
                  '{records, plural, one{{records} record this week} other{{records} records this week}}',
                  { records: s.week.records },
                )}`}
            </span>
            <span className="mt-1 block text-xs">
              <ProgramCell summary={s} />
            </span>
          </Link>
        </li>
      ))}
    </ul>
  );
}

function FeedIcon({ event }: { event: CoachFeedEvent }) {
  if (event.kind === 'planned_missed')
    return <CircleAlert size={18} className="text-am" aria-hidden />;
  if (event.kind === 'day_skipped')
    return <SkipForward size={18} className="text-mu" aria-hidden />;
  if (event.records && event.records > 0)
    return <Trophy size={18} className="text-mu" aria-hidden />;
  return <CircleCheck size={18} className="text-gr" aria-hidden />;
}

function ActivityFeed({ feed }: { feed: CoachFeedEvent[] }) {
  return (
    <SectionCard
      title={t('Activity')}
      description={t('Finished, missed and skipped sessions of the last 14 days.')}
    >
      {feed.length === 0 ? (
        <p className="text-sm text-mu">{t('Nothing in the last 14 days.')}</p>
      ) : (
        <ul className="divide-y divide-divider">
          {feed.map((event) => (
            <li
              key={`${event.kind}:${event.client.user_id}:${event.workout_id ?? event.planned_id}:${event.day ?? ''}:${event.at}`}
              className="flex items-start gap-3 py-2.5"
            >
              <FeedIcon event={event} />
              <span className="min-w-0 flex-1 text-sm">
                <Link to={feedPath(event)} className="hover:underline">
                  {feedText(event)}
                </Link>
                <span className="mt-0.5 block text-xs text-mu">{feedWhen(event)}</span>
              </span>
            </li>
          ))}
        </ul>
      )}
    </SectionCard>
  );
}

/** The coach's overview: every client in one dense table, then the activity feed. */
export function CoachOverviewSection() {
  const overview = useCoachOverview(true);
  const [assigning, setAssigning] = useState(false);
  if (overview.isPending) return <PageLoader label={t('Loading clients…')} />;
  if (overview.isError)
    return <ErrorState error={overview.error} onRetry={() => void overview.refetch()} />;
  const { clients, feed } = overview.data;
  return (
    <section className="mb-6 space-y-4 lg:mb-8 lg:space-y-8" aria-label={t('Clients overview')}>
      <div className="flex flex-wrap items-center justify-between gap-2 lg:mb-2 lg:justify-end">
        <h2 className="text-section lg:sr-only">{t('Clients')}</h2>
        {clients.length > 0 && (
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => setAssigning(true)}
          >
            <Gift size={14} /> {t('Give a plan')}
          </button>
        )}
      </div>
      {clients.length === 0 ? (
        <div className="card">
          <EmptyState
            icon={<UsersRound />}
            title={t('No clients yet')}
            body={t('Add a client by member ID or send an invite link below.')}
          />
        </div>
      ) : (
        <>
          <DataTable
            label={t('Clients')}
            columns={COLUMNS}
            rows={clients}
            rowKey={(s) => s.client.user_id}
            rowHref={clientHref}
          />
          <ClientCards clients={clients} />
        </>
      )}
      <ActivityFeed feed={feed} />
      <AssignPlanDialog open={assigning} clients={clients} onClose={() => setAssigning(false)} />
    </section>
  );
}
