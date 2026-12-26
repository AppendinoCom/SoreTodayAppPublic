import type { UserTransaction } from '../../db/user-scope.js';
import {
  activityLog,
  activityYear,
  activityYears,
  currentWeekRun,
  workoutCounts,
} from '../../engine/stats/activity-year.js';
import { weightRate } from '../../engine/stats/body-weight.js';
import { cardioOfLog, cardioPeriod } from '../../engine/stats/cardio-period.js';
import { exerciseRecords } from '../../engine/stats/exercise-history.js';
import { detailedSessions } from '../../engine/stats/exercise-sessions.js';
import { exerciseTable } from '../../engine/stats/exercise-table.js';
import { insights, stalledLifts, type EstimatePoint } from '../../engine/stats/insights.js';
import { weekKindAt, type LogSet } from '../../engine/stats/log.js';
import { musclesOverTime, muscleWork } from '../../engine/stats/muscle-period.js';
import { muscleProgress } from '../../engine/stats/muscle-progress.js';
import {
  bucketsOf,
  isWithin,
  type Bucket,
  type DaySpan,
  type StatsPeriod,
} from '../../engine/stats/period.js';
import { primaryReach } from '../../engine/stats/muscles.js';
import { progressVerdict } from '../../engine/stats/progress-verdict.js';
import { recordsByWorkout, sessionsByWorkout } from '../../engine/stats/records.js';
import { repRecords } from '../../engine/stats/rep-records.js';
import { estimateOneRepMax } from '../../engine/stats/one-rep-max.js';
import { isWorkSet } from '../../engine/stats/sets.js';
import {
  exerciseTrend,
  keyLifts,
  progressWindow,
  windowSets,
  type ExerciseTrend,
} from '../../engine/stats/strength-trend.js';
import {
  trainingSeries,
  trainingTimes,
  trainingTotals,
} from '../../engine/stats/training-series.js';
import { workoutName } from '../../engine/stats/workout-name.js';
import {
  periodOfLog,
  planFacts,
  windowOf,
  type PlannedItem,
  type ProgressDeps,
  type TrainingLog,
} from './progress-log.js';

/** What each page of the progress reads, worked out of the log. */

/** Which stretch of the log to look at. */
export interface PeriodQuery {
  /** Whole weeks up to the running one; null for the whole log. */
  weeks: number | null;
  by: Bucket;
  /** The lifter's day to count as today. */
  day?: string | undefined;
}

/** Of the muscles alone: the days the lifter picked, or weeks that are over. */
export interface MusclesQuery extends PeriodQuery {
  days?: DaySpan | undefined;
  isPast?: boolean | undefined;
}

export const nameOf = (log: TrainingLog, exerciseId: string): string | null =>
  log.infoOf(exerciseId)?.name ?? null;

export const named = <T extends { exerciseId: string }>(log: TrainingLog, value: T) => ({
  ...value,
  exerciseName: nameOf(log, value.exerciseId),
});

export const namesOfWorkouts = (log: TrainingLog) =>
  new Map(log.workouts.map((workout) => [workout.id, workoutName(workout, log.documents)]));

/** Every estimated max of a session in a normal week, by lift, oldest first. */
function estimatesOf(log: TrainingLog): Map<string, EstimatePoint[]> {
  const found = new Map<string, EstimatePoint[]>();
  for (const { startedAt, position, exercises } of log.workouts) {
    if (weekKindAt(position, log.documents) !== 'normal') continue;
    for (const { exerciseId, sets } of exercises) {
      const maxes = sets
        .filter(isWorkSet)
        .flatMap((set) => estimateOneRepMax(set.weight, set.reps) ?? []);
      if (maxes.length === 0) continue;
      found.set(exerciseId, [
        ...(found.get(exerciseId) ?? []),
        { at: startedAt, value: Math.max(...maxes) },
      ]);
    }
  }
  return found;
}

const trendsIn = (log: TrainingLog, period: StatsPeriod): ExerciseTrend[] =>
  [...windowSets(log.workouts, windowOf(log, period), log.documents)].flatMap(
    ([id, sets]) => exerciseTrend(id, sets) ?? [],
  );

function insightsOf(log: TrainingLog, period: StatsPeriod) {
  const muscles = musclesOverTime(muscleWork(log.workouts, log.infoOf, log.calendar), period, []);
  return insights({
    period,
    trends: trendsIn(log, period),
    estimates: estimatesOf(log),
    events: log.events,
    muscles,
    workouts: log.facts,
    calendar: log.calendar,
    dayOf: log.dayOf,
  }).map((insight) => {
    if (insight.kind === 'biggest_gain') return { ...insight, trend: named(log, insight.trend) };
    if (insight.kind === 'biggest_loss') return { ...insight, trend: named(log, insight.trend) };
    if (insight.kind === 'new_records') return { ...insight, top: named(log, insight.top) };
    return insight.kind === 'stalled' ? named(log, insight) : insight;
  });
}

export async function progressView(
  deps: ProgressDeps,
  trx: UserTransaction,
  log: TrainingLog,
  { weeks }: PeriodQuery,
) {
  const period = periodOfLog(log, weeks);
  const window = progressWindow(log.now);
  const trends = [...windowSets(log.workouts, window, log.documents)].flatMap(
    ([id, sets]) => exerciseTrend(id, sets) ?? [],
  );
  const lifts = keyLifts(trends);
  const muscles = muscleProgress(log.workouts, log.infoOf, window, log.documents);
  const { goal } = await deps.repository.profile(trx);
  const rate = weightRate(await deps.weighIns(trx), log.today);
  return {
    period,
    goal,
    ...progressVerdict({
      goal,
      workouts: log.workouts,
      now: log.now,
      muscles,
      lifts,
      weightPerWeek: rate?.kilogramsPerWeek ?? null,
      dayOf: log.dayOf,
    }),
    keyLifts: lifts.map((lift) => named(log, lift)),
    muscles: muscles.map((muscle) => ({
      ...muscle,
      lifts: muscle.lifts.map((lift) => named(log, lift)),
    })),
    insights: insightsOf(log, period),
  };
}

const shownSet = ({ type, weight, weightText, reps, seconds, meters, rir, cardio }: LogSet) => ({
  type,
  weight,
  weightText,
  reps,
  seconds,
  meters,
  rir,
  heartRate: typeof cardio?.hr === 'number' ? Math.round(cardio.hr) : null,
});

export function exerciseView(log: TrainingLog, exerciseId: string, query: PeriodQuery) {
  const { period, exercises } = exercisesView(log, query);
  const sessions = detailedSessions(log.workouts, exerciseId, log.documents);
  const info = log.infoOf(exerciseId);
  const names = namesOfWorkouts(log);
  const byDistance = new Set(info?.inputMode === 'distance' ? [exerciseId] : []);
  const kinds = recordsByWorkout(
    sessionsByWorkout(sessions.map((session) => ({ ...session, exerciseId }))),
    byDistance,
  );
  const stalled = stalledLifts(
    {
      estimates: new Map([[exerciseId, estimatesOf(log).get(exerciseId) ?? []]]),
      period: periodOfLog(log, null),
      dayOf: log.dayOf,
    },
    1,
  )[0];
  return {
    period,
    summary: exercises.find((row) => row.exerciseId === exerciseId) ?? null,
    exerciseId,
    name: info?.name ?? null,
    muscles: [...primaryReach(info?.primaryMuscles ?? [])],
    isCardio:
      info?.inputMode === 'distance' ||
      sessions.some((session) => session.sets.some((set) => set.meters !== null)),
    records: exerciseRecords(sessions),
    repRecords: repRecords(sessions),
    events: log.events.filter((event) => event.exerciseId === exerciseId).reverse(),
    stalled: stalled === undefined ? null : { ...stalled },
    trend:
      exerciseTrend(
        exerciseId,
        windowSets(log.workouts, progressWindow(log.now), log.documents).get(exerciseId),
        { highReps: true },
      ) ?? null,
    sessions: sessions
      .map(({ position, sets, ...session }) => ({
        ...session,
        isInPeriod: isWithin(log.dayOf(session.startedAt), period),
        name: names.get(session.workoutId) ?? null,
        program:
          position === null
            ? null
            : { ...position, name: log.programs.get(position.programId)?.name ?? null },
        records: [...(kinds.get(session.workoutId)?.get(exerciseId) ?? [])],
        sets: sets.map(shownSet),
      }))
      .reverse(),
  };
}

export function activityView(log: TrainingLog, year: number | undefined) {
  const activity = activityLog(log.workouts, log.calendar);
  const years = activityYears(activity, log.today);
  const shown = year ?? (years[0] as number);
  return {
    ...activityYear(activity, shown, log.today, log.calendar),
    years,
    today: log.today,
    currentRun: currentWeekRun(activity, log.today, log.calendar),
    counts: workoutCounts(activity, log.today, log.calendar),
    thresholds: activity.thresholds,
    days: activity.days.filter(({ day }) => day.startsWith(`${shown}-`)),
  };
}

/** The workouts that set records, with how many: one per exercise and kind. */
export const workoutRecordsView = ({ facts }: TrainingLog) => ({
  workouts: facts
    .filter(({ records }) => records > 0)
    .map(({ id, records }) => ({ workoutId: id, records })),
});

export async function trainingView(
  deps: ProgressDeps,
  trx: UserTransaction,
  log: TrainingLog,
  { weeks, by }: PeriodQuery,
  planned: readonly PlannedItem[],
) {
  const period = periodOfLog(log, weeks);
  const plan = await planFacts(deps, trx, log, planned);
  const totals = (span: DaySpan) => trainingTotals(log.facts, plan, span);
  return {
    period,
    firstDay: log.firstDay,
    totals: totals(period),
    before: period.before === null ? null : totals(period.before),
    series: trainingSeries(log.facts, plan, period, by, log.calendar),
    ...trainingTimes(log.facts, period, log.calendar),
    programWeeks: plan.programWeeks.filter((week) => isWithin(week.startedOn, period)),
    run: await deps.activeRun(trx, log.today, log.calendar),
  };
}

export function exercisesView(log: TrainingLog, { weeks }: PeriodQuery) {
  const period = periodOfLog(log, weeks);
  return {
    period,
    exercises: exerciseTable({
      workouts: log.workouts,
      infoOf: log.infoOf,
      programs: log.documents,
      period,
      window: windowOf(log, period),
      calendar: log.calendar,
    }),
  };
}

export function recordEventsView(log: TrainingLog, { weeks }: PeriodQuery) {
  const period = periodOfLog(log, weeks);
  const within = (span: DaySpan) =>
    log.events.filter((event) => isWithin(log.dayOf(event.startedAt), span));
  return {
    period,
    before: period.before === null ? null : within(period.before).length,
    events: within(period)
      .map((event) => ({
        ...named(log, event),
        muscles: [...primaryReach(log.infoOf(event.exerciseId)?.primaryMuscles ?? [])],
      }))
      .reverse(),
  };
}

export function cardioView(log: TrainingLog, { weeks, by }: PeriodQuery) {
  const period = periodOfLog(log, weeks);
  const buckets = bucketsOf(period, by, log.calendar);
  const activities = cardioOfLog(log.workouts, log.infoOf);
  return { period, ...cardioPeriod(activities, period, buckets, log.calendar) };
}
