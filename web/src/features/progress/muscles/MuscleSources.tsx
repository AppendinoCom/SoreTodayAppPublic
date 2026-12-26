import { ChevronRight } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { MuscleOverTime } from '../../../api/types';
import { formatDay, formatNumber } from '../../../lib/format';
import { Change, growthTone } from '../../../stats/Figures';
import { trendText } from '../../../stats/lifts';
import { dayOf } from '../../../stats/moment';
import { exercisePath, useOpens, workoutPath, type OpensOf } from '../../../stats/opens';
import { bucketNames, stretchOf } from '../../../stats/period';
import { usePeriod, useUnits } from '../../../stats/useStats';
import { percentChange } from '../../../stats/words';
import { SparkBars, type SmallPoint } from '../../../ui/charts/Small';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import { useSorting } from '../../../ui/sorting';
import { useCut } from '../../../ui/useCut';
import { isIn, type PickedBucket } from './pickedBucket';
import { routineText } from '../../../text/planTexts';
import { t, tc } from '../../../text/text';
import { countOfSets, countOfWorkouts } from '../../../text/counts';

type Source = MuscleOverTime['exercises'][number];

const nameOf = (source: Pick<Source, 'exercise_id' | 'exercise_name'>) =>
  source.exercise_name ?? source.exercise_id;

const setsText = (value: number) => countOfSets(Math.round(value));

/** The weeks or months of an exercise; one with sets leads to that stretch of the muscle. */
function pointsOf(source: Source, { muscle, buckets }: MuscleOverTime, opens: OpensOf) {
  const names = bucketNames(buckets);
  const by = stretchOf(buckets);
  return buckets.map((bucket, index): SmallPoint => {
    const value = source.series[index] ?? 0;
    return {
      value,
      title: names[index]?.title ?? '',
      label: names[index]?.label ?? '',
      opens: value > 0 ? opens.muscleIn(muscle, bucket.from, by) : undefined,
    };
  });
}

function Weeks({
  source,
  data,
  opens,
  top,
  isInLink = false,
}: {
  source: Source;
  data: MuscleOverTime;
  opens: OpensOf;
  top: number;
  isInLink?: boolean;
}) {
  return (
    <SparkBars
      name={t('Sets')}
      of={nameOf(source)}
      points={pointsOf(source, data, opens)}
      format={setsText}
      top={top}
      isInLink={isInLink}
      width={isInLink ? 56 : 88}
    />
  );
}

function sourceColumns(
  data: MuscleOverTime,
  opens: OpensOf,
  top: number,
  picked: PickedBucket | null,
): Column<Source>[] {
  const setsOf = (source: Source) => (picked ? (source.series[picked.index] ?? 0) : source.sets);
  return [
    {
      key: 'name',
      header: t('Exercise'),
      className: 'max-w-0 w-[36%] truncate font-medium',
      sortBy: nameOf,
      cell: nameOf,
    },
    {
      key: 'role',
      header: t('Works it as'),
      className: 'whitespace-nowrap text-mu',
      cell: (source) => (source.is_primary ? t('Main muscle') : t('Helper, half a set')),
    },
    {
      key: 'series',
      header: t('Over time'),
      cell: (source) => <Weeks source={source} data={data} opens={opens} top={top} />,
    },
    {
      key: 'sets',
      header: t('Sets'),
      numeric: true,
      className: 'font-medium',
      sortBy: setsOf,
      cell: (source) => formatNumber(setsOf(source)),
    },
    {
      key: 'workouts',
      header: t('Workouts'),
      numeric: true,
      sortBy: (source) => source.workouts,
      cell: (source) => source.workouts,
    },
    {
      key: 'last',
      header: tc('day', 'Last'),
      numeric: true,
      className: 'whitespace-nowrap text-mu',
      sortBy: (source) => source.last_at,
      cell: (source) => formatDay(dayOf(source.last_at)),
    },
  ];
}

interface PartProps {
  data: MuscleOverTime;
  /** The week or month the page is narrowed to. */
  picked: PickedBucket | null;
}

/** Which exercises the sets of the muscle came from. */
export function MuscleExercises({ data, picked }: PartProps) {
  const { link } = usePeriod();
  const opens = useOpens();
  const top = Math.max(0, ...data.exercises.flatMap((source) => source.series));
  const columns = sourceColumns(data, opens, top, picked).filter(
    // Both are of the whole period, which a narrowed page does not show.
    ({ key }) => picked === null || (key !== 'workouts' && key !== 'last'),
  );
  const sources = picked
    ? data.exercises.filter((source) => (source.series[picked.index] ?? 0) > 0)
    : data.exercises;
  const { rows, sort } = useSorting(sources, columns, { key: 'sets', isDescending: true });
  if (sources.length === 0) return null;
  const sets = picked ? (data.series[picked.index] ?? 0) : data.now.sets;
  return (
    <Section
      title={t('Exercises')}
      meta={`${setsText(sets)}, ${picked?.title ?? t('in this period')}`}
    >
      <DataTable
        label={t('Exercises')}
        columns={columns}
        rows={rows}
        rowKey={(source) => source.exercise_id}
        rowHref={(source) => link(exercisePath(source.exercise_id))}
        sort={sort}
      />
      <ul className="lg:hidden">
        {rows.map((source) => (
          <li key={source.exercise_id} className="border-b border-line">
            <Link
              to={link(exercisePath(source.exercise_id))}
              className="flex items-center gap-3 py-2.5 text-sm"
            >
              <span className="min-w-0 flex-1">
                <span className="block truncate font-medium">{nameOf(source)}</span>
                <span className="block text-xs text-mu">
                  {source.is_primary ? t('Main muscle') : t('Helper')} ·{' '}
                  {countOfWorkouts(source.workouts)}
                </span>
              </span>
              <Weeks source={source} data={data} opens={opens} top={top} isInLink />
              <span className="w-16 text-right tabular-nums">
                {setsText(picked ? (source.series[picked.index] ?? 0) : source.sets)}
              </span>
            </Link>
          </li>
        ))}
      </ul>
    </Section>
  );
}

const NO_TREND = t('Too few sessions of the same exercise to compare.');

/** How the lifts of the muscle moved over the last four weeks: why it has its status. */
export function MuscleLifts({ data }: { data: MuscleOverTime }) {
  const units = useUnits();
  const { link } = usePeriod();
  return (
    <Section title={t('Its lifts')} meta={t('Last 4 weeks against the 4 before')}>
      {data.lifts.length === 0 && <p className="py-2.5 text-sm text-mu">{NO_TREND}</p>}
      <ul>
        {data.lifts.map((lift) => (
          <li key={lift.exercise_id} className="border-b border-line">
            <Link
              to={link(exercisePath(lift.exercise_id))}
              className="flex items-center justify-between gap-3 py-2 text-sm hover:bg-hover"
            >
              <span className="min-w-0">
                <span className="block truncate">{nameOf(lift)}</span>
                <span className="block text-xs tabular-nums text-mu">{trendText(lift, units)}</span>
              </span>
              <Change tone={growthTone(lift.change)}>{percentChange(lift.change)}</Change>
            </Link>
          </li>
        ))}
      </ul>
    </Section>
  );
}

const SHOWN_WORKOUTS = 10;

/** The workouts that trained it, the latest first. */
export function MuscleWorkouts({ data, picked }: PartProps) {
  const { link } = usePeriod();
  const all = picked
    ? data.workouts.filter((workout) => isIn(picked, dayOf(workout.started_at)))
    : data.workouts;
  const { rows, more } = useCut(all, SHOWN_WORKOUTS);
  if (all.length === 0) return null;
  return (
    <Section
      title={t('Workouts')}
      meta={[countOfWorkouts(all.length), picked?.title].filter(Boolean).join(', ')}
    >
      <ul>
        {rows.map((workout) => (
          <li key={workout.workout_id} className="border-b border-line">
            <Link
              to={link(workoutPath(workout.workout_id))}
              className="flex items-center gap-3 py-2 text-sm hover:bg-hover"
            >
              <span className="min-w-0 flex-1">
                <span className="block truncate">
                  {workout.name === null ? t('Workout') : routineText(workout.name)}
                </span>
                <span className="block text-xs text-mu">
                  {formatDay(dayOf(workout.started_at))}
                </span>
              </span>
              <span className="tabular-nums">{setsText(workout.sets)}</span>
              <ChevronRight size={16} className="text-li" aria-hidden />
            </Link>
          </li>
        ))}
      </ul>
      {more}
    </Section>
  );
}
