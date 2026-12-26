import { Clock, Footprints, ListOrdered, MoveDiagonal2, Trophy } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { Workout } from '../../api/types';
import { distanceText } from '../../cardio/details';
import { EASY_WEEK, type EasyWeek } from '../../history/workoutTitle';
import { minutesLabel } from '../../lib/format';
import { formatWeightOf, type WeightUnit } from '../../prefs/appPrefs';
import { workoutPath } from '../../stats/opens';
import { usePeriod } from '../../stats/useStats';
import type { Units } from '../../stats/words';
import type { Column } from '../../ui/DataTable';
import { Status } from '../../ui/Status';
import { unfinishedLabel } from '../../lib/workoutStatus';
import { locale, t } from '../../text/text';
import { countOfRecords, countOfSets } from '../../text/counts';

export interface HistoryEntry {
  workout: Workout;
  title: string;
  /** "Cycle 1 · Week 6" of its program; null outside one. */
  position: string | null;
  /** The easy week of its program it was done in. */
  easyWeek: EasyWeek | null;
  /** How many records it set. */
  records: number;
  /** Every exercise done was cardio: it reads as a session, not as sets. */
  isCardio: boolean;
}

const weekday = new Intl.DateTimeFormat(locale(), { weekday: 'short' });
const tableDate = new Intl.DateTimeFormat(locale(), {
  weekday: 'short',
  month: 'short',
  day: 'numeric',
});

const volumeLabel = (volume: number, unit: WeightUnit) =>
  volume > 0 ? formatWeightOf(volume, unit, 0) : null;
const farLabel = ({ totals }: Workout, { distance }: Units) =>
  totals.cardio_meters > 0 ? distanceText(totals.cardio_meters, distance) : null;

function DateTile({ startedAt }: { startedAt: string }) {
  const date = new Date(startedAt);
  return (
    <span className="grid h-[58px] w-[54px] shrink-0 place-content-center rounded-[14px] bg-acl text-center text-acd">
      <span className="text-[11px] font-semibold uppercase tracking-[0.06em]">
        {weekday.format(date)}
      </span>
      <span className="text-[26px] font-semibold leading-none tracking-tight">
        {date.getDate()}
      </span>
    </span>
  );
}

const EasyWeekStatus = ({ week }: { week: EasyWeek }) => (
  <Status tone={EASY_WEEK[week].tone}>{EASY_WEEK[week].name}</Status>
);

function Stat({ icon: Icon, text }: { icon: typeof Clock; text: string }) {
  return (
    <span className="inline-flex items-center gap-1.5">
      <Icon size={15} className="text-li" aria-hidden />
      {text}
    </span>
  );
}

/** The app's history card (history_workout_card.dart), for phones and narrow windows. */
export function HistoryCard({ entry, units }: { entry: HistoryEntry; units: Units }) {
  const { workout, title, position, easyWeek, records, isCardio } = entry;
  const { link } = usePeriod();
  const duration = minutesLabel(workout.totals.duration_seconds);
  const volume = volumeLabel(workout.totals.volume, units.weight);
  const far = farLabel(workout, units);
  return (
    <li>
      <Link
        to={link(workoutPath(workout.id))}
        className="card flex items-center gap-4 p-3.5 hover:bg-seg"
      >
        <DateTile startedAt={workout.started_at} />
        <div className="min-w-0 flex-1">
          <p className="truncate text-[17px] font-semibold leading-tight">{title}</p>
          {position && (
            <p className="mt-0.5 flex flex-wrap items-center gap-x-3 text-secondary text-acd">
              {position}
              {easyWeek && <EasyWeekStatus week={easyWeek} />}
            </p>
          )}
          {unfinishedLabel(workout) && (
            <p className="mt-0.5 text-secondary text-am">{unfinishedLabel(workout)}</p>
          )}
          <p className="mt-1.5 flex flex-wrap gap-x-4 gap-y-1 text-secondary text-mu">
            {duration && <Stat icon={Clock} text={duration} />}
            {!isCardio && <Stat icon={ListOrdered} text={countOfSets(workout.totals.work_sets)} />}
            {volume && <Stat icon={MoveDiagonal2} text={volume} />}
            {far && <Stat icon={Footprints} text={far} />}
            {records > 0 && <Stat icon={Trophy} text={countOfRecords(records)} />}
          </p>
        </div>
      </Link>
    </li>
  );
}

/** The distance, only in a list with some: without cardio it would be a column of dashes. */
const distanceColumn = (units: Units): Column<HistoryEntry> => ({
  key: 'distance',
  header: t('Distance'),
  numeric: true,
  width: 'w-24',
  className: 'whitespace-nowrap',
  cell: ({ workout }) => farLabel(workout, units) ?? '—',
});

/** Where in its program, and whether that week was an easy one. */
const programColumn = (hasEasyWeek: boolean): Column<HistoryEntry> => ({
  key: 'program',
  header: t('Program'),
  width: hasEasyWeek ? 'w-52' : 'w-40',
  className: 'whitespace-nowrap text-mu',
  cell: ({ position, easyWeek }) => (
    <>
      {position}
      {easyWeek && (
        <span className="ml-3">
          <EasyWeekStatus week={easyWeek} />
        </span>
      )}
    </>
  ),
});

/** The records, only in a list with some. */
const recordsColumn: Column<HistoryEntry> = {
  key: 'records',
  header: t('Records'),
  numeric: true,
  width: 'w-20',
  cell: ({ records }) => records || '—',
};

/** The same workouts as the dense desktop table. */
export function historyColumns(
  units: Units,
  entries: readonly HistoryEntry[],
): Column<HistoryEntry>[] {
  const hasDistance = entries.some(({ workout }) => workout.totals.cardio_meters > 0);
  const hasRecords = entries.some(({ records }) => records > 0);
  return [
    {
      key: 'workout',
      header: t('Workout'),
      className: 'max-w-0 w-[36%]',
      cell: ({ workout, title }) => (
        <span className="block min-w-0">
          <span className="block truncate font-medium text-tx">{title}</span>
          {unfinishedLabel(workout) && <Status tone="warn">{unfinishedLabel(workout)}</Status>}
        </span>
      ),
    },
    {
      key: 'date',
      header: t('Date'),
      width: 'w-36',
      className: 'whitespace-nowrap text-mu',
      cell: ({ workout }) => tableDate.format(new Date(workout.started_at)),
    },
    programColumn(entries.some(({ easyWeek }) => easyWeek !== null)),
    {
      key: 'duration',
      header: t('Time'),
      numeric: true,
      width: 'w-24',
      className: 'whitespace-nowrap',
      cell: ({ workout }) => minutesLabel(workout.totals.duration_seconds) ?? '—',
    },
    {
      key: 'sets',
      header: t('Sets'),
      numeric: true,
      width: 'w-20',
      cell: ({ workout, isCardio }) => (isCardio ? '—' : workout.totals.work_sets),
    },
    {
      key: 'volume',
      header: t('Volume'),
      numeric: true,
      width: 'w-28',
      className: 'whitespace-nowrap',
      cell: ({ workout }) => volumeLabel(workout.totals.volume, units.weight) ?? '—',
    },
    ...(hasDistance ? [distanceColumn(units)] : []),
    ...(hasRecords ? [recordsColumn] : []),
  ];
}

/** Workouts by calendar month, latest first, as the app's history list groups them. */
export function byMonth(entries: readonly HistoryEntry[]) {
  const months: { key: string; label: string; entries: HistoryEntry[] }[] = [];
  const label = new Intl.DateTimeFormat(locale(), { month: 'long', year: 'numeric' });
  for (const entry of entries) {
    const date = new Date(entry.workout.started_at);
    const key = `${date.getFullYear()}-${date.getMonth()}`;
    let month = months.at(-1);
    if (month?.key !== key) {
      month = {
        key,
        label: label.format(new Date(date.getFullYear(), date.getMonth(), 1)),
        entries: [],
      };
      months.push(month);
    }
    month.entries.push(entry);
  }
  return months;
}
