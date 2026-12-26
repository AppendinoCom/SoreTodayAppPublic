import { localDay, type LifterCalendar } from '../calendar/lifter-calendar.js';
import { cardioActivities, type CardioActivity } from '../cardio/log.js';
import type { ModalityId } from '../cardio/modality.js';
import { loggedLoad } from '../stats/cardio-load.js';
import type { InfoOf, LogExercise, LogWorkout } from '../stats/log.js';
import { hasLifted, weekActuals, type DayActual } from '../week-planner/actuals.js';
import { demandOfLoad, type Demand } from '../week-planner/demand.js';

/** What the lifter trained today so far (the app's `today_training.dart`). */

/** A workout left open this long is not in progress any more: it was forgotten. */
const OPEN_MS = 12 * 3_600_000;
/** Hard sets from which a session counts as long: an hour easy, half an hour moderate. */
const LONG_SETS = 3;
/** Minutes of a block of a lifting workout that make it a session of its own. */
const SESSION_MINUTES = 20;
/** Shorter after lifting is a warm-up. */
export const MIN_AFTER_LIFTING = 8;

/** A cardio session done today, whatever it was logged with. */
export interface DoneCardio {
  workoutId: string;
  modality: ModalityId;
  at: string;
  seconds: number;
  meters: number;
  isHard: boolean;
  /** Hard or long: after it, more today means easy only. */
  isTiring: boolean;
  /** A block of a lifting workout. */
  withLifting: boolean;
  /** What it asked of the body, on the planner's scale. */
  demand: Demand;
  /** Enough that a cardio block on top of a Smart workout is not needed. */
  coversCardio: boolean;
  /** A session of its own, not a short block of a lifting workout. */
  isSession: boolean;
  /** It is today's cardio, not a warm-up. */
  countsAsCardio: boolean;
}

export interface TodayTraining {
  /** Finished workouts of today with lifting in them. */
  liftedIds: string[];
  /** In the order they were done. */
  cardio: DoneCardio[];
  /** The primary muscles today's lifting worked. */
  trainedMuscles: Set<string>;
  /** The workout in progress. */
  open: { id: string; isCardio: boolean } | null;
}

export interface TodayInput {
  workouts: readonly LogWorkout[];
  infoOf: InfoOf;
  now: Date;
  calendar: LifterCalendar;
}

/** The lifting of some workouts on one day. */
const liftingOn = (
  day: string,
  workouts: readonly LogWorkout[],
  { infoOf, calendar }: TodayInput,
): DayActual | undefined =>
  weekActuals(day, {
    ...{ workouts, calendar, cardio: [] },
    musclesOf: (id) => infoOf(id)?.primaryMuscles ?? [],
    isByDistance: (id) => infoOf(id)?.inputMode === 'distance',
  }).find((actual) => actual.day === day);

const activityOf = (
  workout: LogWorkout,
  { exerciseId, slotId, sets }: LogExercise,
  infoOf: InfoOf,
): CardioActivity | undefined =>
  cardioActivities(
    [
      {
        ...{ workoutId: workout.id, startedAt: workout.startedAt, plan: workout.plan },
        ...{ exerciseId, slotId, sets },
      },
    ],
    infoOf,
  )[0];

function doneCardio(
  workout: LogWorkout,
  exercise: LogExercise,
  infoOf: InfoOf,
  withLifting: boolean,
): DoneCardio[] {
  const info = infoOf(exercise.exerciseId);
  const activity = activityOf(workout, exercise, infoOf);
  const load = info === undefined ? null : loggedLoad(workout, exercise, info);
  if (activity === undefined || load === null) return [];
  const { modality, at, seconds, meters, isHard } = activity;
  const demand = demandOfLoad(load);
  const minutes = Math.round(seconds / 60);
  const coversCardio = minutes >= SESSION_MINUTES && (demand.systemic + demand.legs) / 2 >= 0.25;
  return [
    {
      ...{ workoutId: workout.id, modality, at, seconds, meters, isHard, withLifting, demand },
      isTiring: isHard || load.sets >= LONG_SETS,
      coversCardio,
      isSession: !withLifting || minutes >= SESSION_MINUTES,
      countsAsCardio: !withLifting || coversCardio || minutes >= MIN_AFTER_LIFTING,
    },
  ];
}

/** The latest workout still going, whichever day it was started on. */
function openOf(input: TodayInput): TodayTraining['open'] {
  const { workouts, infoOf, now, calendar } = input;
  const going = workouts.filter(
    ({ completedAt, startedAt }) =>
      completedAt === null && now.getTime() - Date.parse(startedAt) < OPEN_MS,
  );
  const open = going.reduce<LogWorkout | null>(
    (last, each) =>
      last === null || Date.parse(each.startedAt) > Date.parse(last.startedAt) ? each : last,
    null,
  );
  if (open === null) return null;
  const hasCardio = open.exercises.some(
    (exercise) => activityOf(open, exercise, infoOf) !== undefined,
  );
  const lifts = hasLifted(liftingOn(localDay(open.startedAt, calendar), [open], input));
  return { id: open.id, isCardio: hasCardio && !lifts };
}

/** Today's training from the log; a workout counts for the lifter's day it was started on. */
export function todayTraining(input: TodayInput): TodayTraining {
  const { workouts, infoOf, now, calendar } = input;
  const today = localDay(now, calendar);
  const finished = workouts.filter(
    ({ completedAt, startedAt }) => completedAt !== null && localDay(startedAt, calendar) === today,
  );
  const lifted = new Set(liftingOn(today, finished, input)?.workoutIds);
  const trained = finished
    .filter(({ id }) => lifted.has(id))
    .flatMap(({ exercises }) => exercises)
    .filter(({ sets }) => sets.some(({ type }) => type !== 'warmup'));
  return {
    liftedIds: finished.filter(({ id }) => lifted.has(id)).map(({ id }) => id),
    cardio: finished.flatMap((workout) =>
      workout.exercises.flatMap((exercise) =>
        doneCardio(workout, exercise, infoOf, lifted.has(workout.id)),
      ),
    ),
    trainedMuscles: new Set(
      trained.flatMap(({ exerciseId }) => infoOf(exerciseId)?.primaryMuscles ?? []),
    ),
    open: openOf(input),
  };
}
