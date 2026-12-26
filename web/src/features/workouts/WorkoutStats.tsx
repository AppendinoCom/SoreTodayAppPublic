import { Link } from 'react-router-dom';
import type { Workout, WorkoutSummary } from '../../api/types';
import { isCardioOnly, type ActivityFor } from '../../cardio/activityOf';
import { distanceText } from '../../cardio/details';
import { inRangeText } from '../../cardio/labels';
import { useClientPlace } from '../../coaching/clientPlace';
import { useWorkoutTitles } from '../../history/useWorkoutTitles';
import { EASY_WEEK } from '../../history/workoutTitle';
import { formatDay, minutesLabel } from '../../lib/format';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { formatWeightOf, type AppPrefsWeb } from '../../prefs/appPrefs';
import { dayOf } from '../../stats/moment';
import { Status } from '../../ui/Status';
import { phasesOf } from './cardioRow';
import { changesFrom } from './summary/summaryView';
import { rich } from '../../text/rich';
import { t } from '../../text/text';

interface Fact {
  label: string;
  value: string;
  /** The figure of `changesFrom` it is held against. */
  change?: 'Duration' | 'Sets' | 'Volume';
}

/** The rounds of its interval sets that were run: `6 of 7`; null without any. */
function roundsOf(workout: Workout): string | null {
  const work = workout.exercises
    .flatMap((row) => phasesOf(workout, row) ?? [])
    .filter(({ kind }) => kind === 'work');
  if (work.length === 0) return null;
  return t('{done} of {total}', {
    done: work.filter(({ logged }) => logged !== null).length,
    total: work.length,
  });
}

/**
 * What a workout amounts to, from the API's totals: sets and volume for lifting, the distance, the
 * heart rate and the rounds for a session of cardio alone, as the app's history has them.
 */
export function workoutFacts(
  workout: Workout,
  activityFor: ActivityFor,
  { weightUnit, distanceUnit }: Pick<AppPrefsWeb, 'weightUnit' | 'distanceUnit'>,
): Fact[] {
  const { totals } = workout;
  const onlyCardio = isCardioOnly(workout, activityFor);
  const meters = totals.cardio_meters;
  const rounds = roundsOf(workout);
  return [
    {
      ...{ label: t('Duration'), change: 'Duration' as const },
      value: minutesLabel(totals.duration_seconds) ?? '—',
    },
    ...(onlyCardio
      ? []
      : [
          { label: t('Sets'), change: 'Sets' as const, value: String(totals.work_sets) },
          {
            ...{ label: t('Volume'), change: 'Volume' as const },
            value: totals.volume > 0 ? formatWeightOf(totals.volume, weightUnit, 0) : '—',
          },
        ]),
    ...(meters > 0 ? [{ label: t('Distance'), value: distanceText(meters, distanceUnit) }] : []),
    ...(onlyCardio && totals.cardio_heart_rate !== null
      ? [
          {
            label: t('Avg heart rate'),
            value: t('{beats} bpm', { beats: totals.cardio_heart_rate }),
          },
        ]
      : []),
    ...(onlyCardio && rounds !== null ? [{ label: t('Rounds'), value: rounds }] : []),
  ];
}

/** That a workout of an intro or a deload week is not read as progress. */
function EasyWeekLine({ workout }: { workout: Workout }) {
  const easyWeek = useWorkoutTitles([workout]).easyWeek(workout);
  if (!easyWeek) return null;
  const { name, tone, note } = EASY_WEEK[easyWeek];
  return (
    <p className="flex flex-wrap items-baseline gap-x-3 text-[13px] text-mu">
      <Status tone={tone}>{name}</Status>
      {note}
    </p>
  );
}

/** How a guided session kept to its range, and the workout the figures are held against. */
function Beside({ summary }: { summary: WorkoutSummary | undefined }) {
  const place = useClientPlace();
  const { guided = null, previous = null } = summary ?? {};
  if (guided === null && previous === null) return null;
  const workouts = place ? `${place.path}/workouts` : '/progress/history';
  return (
    <div className="mt-2.5 text-center text-[13px] text-mu lg:mt-0 lg:text-left">
      {guided && <p className="tabular-nums text-tx">{inRangeText(guided)}</p>}
      {previous && (
        <p>
          {rich(
            'Compared with <a>{day}</a>',
            {
              a: (text) => (
                <Link to={`${workouts}/${encodeURIComponent(previous.id)}`} className="link">
                  {text}
                </Link>
              ),
            },
            { day: formatDay(dayOf(previous.started_at)) },
          )}
        </p>
      )}
    </div>
  );
}

/** The app's stats strip under a workout's title, each figure with its change since last time. */
export function WorkoutStats({
  workout,
  activityFor,
  summary,
}: {
  workout: Workout;
  activityFor: ActivityFor;
  /** Of a finished workout, once it is known. */
  summary: WorkoutSummary | undefined;
}) {
  const facts = workoutFacts(workout, activityFor, usePreferences().prefs);
  const changes = changesFrom(workout.totals, summary?.previous?.totals);
  const bests = summary?.records.length ?? 0;
  if (bests > 0) facts.push({ label: t('Records'), value: String(bests) });
  const told = facts.map((fact) => ({ ...fact, changed: fact.change && changes[fact.change] }));
  return (
    <>
      <EasyWeekLine workout={workout} />
      <div className="card py-3 lg:flex lg:flex-wrap lg:items-end lg:justify-between lg:gap-x-10 lg:gap-y-2">
        <dl className="flex divide-x divide-divider lg:gap-x-10 lg:divide-x-0">
          {told.map(({ label, value, changed }) => (
            <div
              key={label}
              className="flex flex-1 flex-col-reverse items-center justify-end gap-0.5 px-2 text-center lg:flex-none lg:items-start lg:px-0 lg:text-left"
            >
              <dt className="eyebrow">
                {label}
                {/* Under the label on the phone, so the labels stay in one line. */}
                <span className="block normal-case tracking-normal lg:hidden">{changed}</span>
              </dt>
              <dd className="whitespace-nowrap text-[17px] font-semibold tabular-nums lg:text-figure">
                {value}
                {changed && (
                  <span className="ml-1.5 text-xs font-normal text-mu max-lg:hidden">
                    {changed}
                  </span>
                )}
              </dd>
            </div>
          ))}
        </dl>
        <Beside summary={summary} />
      </div>
    </>
  );
}
