import { useInfiniteQuery } from '@tanstack/react-query';
import { CalendarDays, History, Search } from 'lucide-react';
import { useMemo, useState } from 'react';
import type { WorkoutPage, WorkoutRecords } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { useWorkoutTitles } from '../../history/useWorkoutTitles';
import { workoutPath, type DaySpan } from '../../stats/opens';
import { spanText } from '../../stats/period';
import { usePeriod, useStats, useUnits } from '../../stats/useStats';
import type { Units } from '../../stats/words';
import { cn } from '../../ui/cn';
import { DataTable } from '../../ui/DataTable';
import { EmptyState, ErrorState, PageLoader } from '../../ui/States';
import { isCardioOnly } from '../../cardio/activityOf';
import { useActivityFor } from '../../cardio/useActivityFor';
import { LogPastWorkout } from '../../history/LogPastWorkout';
import { HistoryCalendar, useHistoryDays, WorkoutCounts } from './HistoryCalendar';
import { byMonth, HistoryCard, historyColumns, type HistoryEntry } from './HistoryRows';
import { t } from '../../text/text';
import { countOfWorkouts } from '../../text/counts';

function HistoryList({
  entries,
  filtered,
  complete,
  units,
}: {
  entries: HistoryEntry[];
  filtered: boolean;
  complete: boolean;
  units: Units;
}) {
  const { link } = usePeriod();
  if (entries.length === 0) {
    return (
      <EmptyState
        icon={<History />}
        title={filtered ? t('No workouts here') : t('No workouts yet')}
        body={
          filtered
            ? t('Try another word, or show all workouts.')
            : t(
                'Every workout you finish shows up here, with its sets, records and your progress over time.',
              )
        }
      />
    );
  }
  const months = byMonth(entries);
  return (
    <>
      <DataTable
        label={t('Workouts')}
        columns={historyColumns(units, entries)}
        rows={entries}
        rowKey={(entry) => entry.workout.id}
        rowHref={(entry) => link(workoutPath(entry.workout.id))}
      />
      <div className="space-y-5 lg:hidden">
        {months.map((month, index) => (
          <section key={month.key} aria-label={month.label}>
            <div className="mb-2 flex items-baseline justify-between px-1">
              <h2 className="text-section">{month.label}</h2>
              {(complete || index < months.length - 1) && !filtered && (
                <span className="text-secondary text-mu">
                  {countOfWorkouts(month.entries.length)}
                </span>
              )}
            </div>
            <ul className="space-y-2.5">
              {month.entries.map((entry) => (
                <HistoryCard key={entry.workout.id} entry={entry} units={units} />
              ))}
            </ul>
          </section>
        ))}
      </div>
    </>
  );
}

function filterEntries(
  entries: HistoryEntry[],
  text: string,
  nameOf: (id: string) => string,
): HistoryEntry[] {
  if (!text) return entries;
  return entries.filter(({ workout, title }) => {
    const names = workout.exercises.map((exercise) => nameOf(exercise.exercise_id)).join(' ');
    return `${title} ${names}`.toLowerCase().includes(text);
  });
}

function HistoryFilter({ value, onChange }: { value: string; onChange: (next: string) => void }) {
  return (
    <div className="relative w-full sm:w-auto sm:max-w-md sm:flex-1">
      <label htmlFor="history-filter" className="sr-only">
        {t('Filter workouts')}
      </label>
      <Search
        size={16}
        className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-li"
      />
      <input
        id="history-filter"
        className="field pl-9"
        placeholder={t('Filter loaded workouts by name or exercise')}
        value={value}
        onChange={(event) => onChange(event.target.value)}
      />
    </div>
  );
}

/** The days a chart narrowed the list to. */
function PickedDays({ days, onClear }: { days: DaySpan; onClear: () => void }) {
  return (
    <p className="mb-3 flex flex-wrap items-baseline gap-x-3 text-sm">
      <span className="font-medium">{spanText(days)}</span>
      <button type="button" className="link" onClick={onClear}>
        {t('Show all workouts')}
      </button>
    </p>
  );
}

/** The workouts of the address's days, page by page, as the rows of the list. */
function useHistoryEntries(days: DaySpan | null) {
  const { api } = useAuth();
  const catalog = useExerciseCatalog();
  const activityFor = useActivityFor(catalog);
  const query = useInfiniteQuery({
    queryKey: days ? ['workouts', 'days', days.from, days.to] : ['workouts'],
    queryFn: ({ pageParam }) =>
      api.get<WorkoutPage>('/v1/workouts', { limit: 20, before: pageParam, ...days }),
    initialPageParam: undefined as string | undefined,
    getNextPageParam: (last) => last.next ?? undefined,
  });
  const workouts = useMemo(
    () => query.data?.pages.flatMap((page) => page.workouts) ?? [],
    [query.data],
  );
  const titles = useWorkoutTitles(workouts);
  const records = useStats<WorkoutRecords>('/v1/stats/workout-records').data?.workouts;
  const recordsOf = useMemo(
    () => new Map(records?.map(({ workout_id: id, records: count }) => [id, count])),
    [records],
  );
  const entries = workouts.map((workout) => ({
    workout,
    title: titles.title(workout),
    position: titles.position(workout),
    easyWeek: titles.easyWeek(workout),
    records: recordsOf.get(workout.id) ?? 0,
    isCardio: isCardioOnly(workout, activityFor),
  }));
  return { query, entries, nameOf: catalog.nameOf };
}

/** The list itself, by the word typed above it. */
function Entries({ filter }: { filter: string }) {
  const { days, showAll } = useHistoryDays();
  const { query, entries, nameOf } = useHistoryEntries(days);
  const units = useUnits();
  const text = filter.trim().toLowerCase();
  if (query.isPending) return <PageLoader label={t('Loading workouts…')} />;
  if (query.isError && entries.length === 0) {
    return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  }
  return (
    <>
      {days && <PickedDays days={days} onClear={showAll} />}
      <HistoryList
        entries={filterEntries(entries, text, nameOf)}
        filtered={text !== '' || days !== null}
        complete={!query.hasNextPage}
        units={units}
      />
      {query.hasNextPage && !text && (
        <div className="mt-4 flex justify-center">
          <button
            type="button"
            className="btn btn-secondary"
            disabled={query.isFetchingNextPage}
            onClick={() => void query.fetchNextPage()}
          >
            {query.isFetchingNextPage ? t('Loading…') : t('Load more workouts')}
          </button>
        </div>
      )}
    </>
  );
}

/** The log of past training: the list, and a month of training days beside it or over it. */
export function WorkoutHistory() {
  const [filter, setFilter] = useState('');
  const [hasCalendar, setCalendar] = useState(false);
  return (
    <div className="grid gap-y-4 min-[1360px]:grid-cols-[minmax(0,1fr)_292px] min-[1360px]:grid-rows-[auto_1fr] min-[1360px]:gap-x-10">
      <div className="min-w-0">
        <div className="mb-3 flex flex-wrap items-start justify-between gap-3">
          <HistoryFilter value={filter} onChange={setFilter} />
          <button
            type="button"
            className="btn btn-secondary min-[1360px]:hidden"
            aria-expanded={hasCalendar}
            onClick={() => setCalendar(!hasCalendar)}
          >
            <CalendarDays size={15} aria-hidden /> {t('Calendar')}
          </button>
          <LogPastWorkout />
        </div>
        <WorkoutCounts />
      </div>
      <aside
        className={cn(
          'min-[1360px]:col-start-2 min-[1360px]:row-span-2 min-[1360px]:row-start-1 min-[1360px]:block min-[1360px]:border-l min-[1360px]:border-line min-[1360px]:pl-8',
          !hasCalendar && 'hidden',
        )}
      >
        <HistoryCalendar />
      </aside>
      <div className="min-w-0">
        <Entries filter={filter} />
      </div>
    </div>
  );
}
