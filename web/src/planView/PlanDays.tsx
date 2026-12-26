import { CirclePlay } from 'lucide-react';
import { Fragment, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { effortName, type EffortShown } from '../prefs/effort';
import { DataTable, type Column } from '../ui/DataTable';
import { Section } from '../ui/Section';
import type { Named, PlanDayView, PlanRow } from './planDay';
import { countOfExercises, countOfSets, countOfWarmups } from '../text/counts';
import { t, tc } from '../text/text';

const VIDEO = { target: '_blank', rel: 'noreferrer noopener' } as const;

function VideoLink({ of }: { of: Named }) {
  if (of.videoUrl === null) return null;
  return (
    <a
      {...VIDEO}
      href={of.videoUrl}
      title={t('Play the video')}
      aria-label={t('Play the video of {name}', { name: of.name })}
      className="relative ml-1.5 inline-block align-[-3px] text-mu after:absolute after:-inset-1.5 after:content-[''] hover:text-acd"
    >
      <CirclePlay size={15} aria-hidden />
    </a>
  );
}

/** What may be done instead of the exercise; a name opens its video where there is one. */
function Instead({ exercises }: { exercises: readonly Named[] }) {
  if (exercises.length === 0) return null;
  return (
    <span className="mt-0.5 block text-[13px] text-mu">
      {t('Or')}{' '}
      {exercises.map((exercise, index) => (
        <Fragment key={exercise.id}>
          {index > 0 && ', '}
          {exercise.videoUrl === null ? (
            exercise.name
          ) : (
            <a
              {...VIDEO}
              href={exercise.videoUrl}
              title={t('Play the video')}
              className="underline decoration-line underline-offset-[3px] hover:text-acd"
            >
              {exercise.name}
            </a>
          )}
        </Fragment>
      ))}
    </span>
  );
}

function ExerciseCell({ row, exerciseTo }: { row: PlanRow } & Pick<Shown, 'exerciseTo'>) {
  const to = exerciseTo?.(row.exercise.id) ?? null;
  return (
    <>
      {to === null ? (
        <span className="font-medium">{row.exercise.name}</span>
      ) : (
        <Link to={to} className="font-medium hover:text-acd">
          {row.exercise.name}
        </Link>
      )}
      <VideoLink of={row.exercise} />
      {row.superset && (
        <span className="text-[13px] text-mu">
          {' · '}
          {t('Superset {place}', { place: row.superset })}
        </span>
      )}
      {row.note && (
        <span className="mt-0.5 block whitespace-pre-line text-[13px] text-mu">{row.note}</span>
      )}
      <Instead exercises={row.instead} />
    </>
  );
}

const dash = (text: string) => text || <span className="text-mu">–</span>;

const warmupsText = ({ warmups }: PlanRow): string => (warmups > 0 ? countOfWarmups(warmups) : '');

/** The working sets; under `wide` with the warm-ups, which have no column of their own there. */
function WorkingCell({ row }: { row: PlanRow }) {
  return (
    <>
      {dash(row.working)}
      {row.intensity && <span className="block text-[13px] text-mu">{row.intensity}</span>}
      {row.warmups > 0 && (
        <span className="block text-[13px] text-mu wide:hidden">{warmupsText(row)}</span>
      )}
    </>
  );
}

const fact = (
  key: string,
  header: string,
  width: string,
  cell: Column<PlanRow>['cell'],
): Column<PlanRow> => ({ key, header, width, className: 'align-top tabular-nums', cell });

/** A fact no exercise of the day has takes no column. */
function columnsOf(
  day: PlanDayView,
  effort: EffortShown,
  { exerciseTo, logOf }: Pick<Shown, 'exerciseTo' | 'logOf'>,
): Column<PlanRow>[] {
  const has = (said: (row: PlanRow) => unknown) => day.rows.some((row) => Boolean(said(row)));
  return [
    {
      key: 'exercise',
      header: t('Exercise'),
      className: 'align-top',
      cell: (row) => (
        <>
          <ExerciseCell row={row} exerciseTo={exerciseTo} />
          {logOf?.(row)}
        </>
      ),
    },
    ...(has((row) => row.warmups)
      ? [
          fact('warmups', t('Warm-up'), 'hidden w-16 wide:table-cell', ({ warmups }) =>
            dash(warmups > 0 ? String(warmups) : ''),
          ),
        ]
      : []),
    fact('working', tc('sets', 'Working'), 'w-24 wide:w-32', (row) => <WorkingCell row={row} />),
    ...(effort && has((row) => row.effort)
      ? [fact('effort', effortName(effort), 'w-14', (row) => dash(row.effort))]
      : []),
    ...(has((row) => row.load)
      ? [fact('load', tc('weight', 'Load'), 'w-[134px]', (row) => dash(row.load))]
      : []),
    ...(has((row) => row.rest) ? [fact('rest', t('Rest'), 'w-20', (row) => dash(row.rest))] : []),
  ];
}

/** The app's line of a slot, below `lg`: `2 warm-ups · 3 × 8–10 · 75% 1RM · RIR 2 · 2–3 min`. */
const lineOf = (row: PlanRow, effort: EffortShown): string =>
  [
    warmupsText(row),
    row.working,
    row.load,
    effort && row.effort ? `${effortName(effort)} ${row.effort}` : '',
    row.intensity,
    row.rest,
  ]
    .filter(Boolean)
    .join(' · ');

interface Shown {
  effort: EffortShown;
  /** Over the exercises of the only day, where the page itself is named after it. */
  title?: string | undefined;
  /** What is done with a day, at the end of its heading. */
  actionsOf?: ((day: PlanDayView) => ReactNode) | undefined;
  /** Where an exercise is told about; left out where there is no such page. */
  exerciseTo?: ((exerciseId: string) => string | null) | undefined;
  /** What the log says of an exercise, under what the plan does. */
  logOf?: ((row: PlanRow) => ReactNode) | undefined;
}

function PlanDay({
  day,
  effort,
  title = day.name,
  actionsOf,
  exerciseTo,
  logOf,
}: Shown & { day: PlanDayView }) {
  return (
    <Section
      title={title}
      meta={<DayLength day={day} isShort={actionsOf !== undefined} />}
      actions={actionsOf?.(day)}
    >
      {day.note && <p className="mt-2 max-w-2xl text-body-sm text-mu">{day.note}</p>}
      <DataTable
        label={day.name}
        columns={columnsOf(day, effort, { exerciseTo, logOf })}
        rows={day.rows}
        rowKey={(row) => row.id}
      />
      <ol className="lg:hidden">
        {day.rows.map((row) => (
          <li key={row.id} className="border-b border-line py-2.5 text-sm">
            <ExerciseCell row={row} exerciseTo={exerciseTo} />
            <span className="mt-0.5 block tabular-nums">{lineOf(row, effort)}</span>
            {logOf?.(row)}
          </li>
        ))}
      </ol>
    </Section>
  );
}

/** The days of the week shown, or the routines of a folder. */
export function PlanDays({ days, ...shared }: Shown & { days: readonly PlanDayView[] }) {
  return (
    <div className="space-y-8">
      {days.map((day) => (
        <PlanDay key={day.id} day={day} {...shared} />
      ))}
    </div>
  );
}

/** How long a day is; beside its actions a phone has room only for the sets. */
function DayLength({ day, isShort }: { day: PlanDayView; isShort: boolean }) {
  const [exercises, sets] = [countOfExercises(day.rows.length), countOfSets(day.sets)];
  if (!isShort) return `${exercises} · ${sets}`;
  return (
    <>
      <span className="max-sm:hidden">{exercises} · </span>
      {sets}
    </>
  );
}
