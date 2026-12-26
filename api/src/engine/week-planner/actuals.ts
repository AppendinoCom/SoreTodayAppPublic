import { localDay, type LifterCalendar } from '../calendar/lifter-calendar.js';
import type { CardioActivity } from '../cardio/log.js';
import type { ModalityId } from '../cardio/modality.js';
import { addDays, weekStart } from '../plan/week-plan.js';
import { sumBy, type LogExercise, type LogWorkout } from '../stats/log.js';
import type { DoneDay } from './board.js';
import { MIN_BLOCK } from './distribute.js';
import { loadOfSets, type MusclesOf, type StrengthLoad } from './strength-load.js';

/** What was done on one day: the lifting and the cardio (the app's `week_actuals.dart`). */
export interface DayActual {
  day: string;
  workoutIds: string[];
  /** Those of them with lifting. */
  liftedIds: string[];
  /** Working sets of lifting logged. */
  workSets: number;
  /** What the lifting trained; null without lifting. */
  strength: StrengthLoad | null;
  /** Cardio of its own, a short block of a lifting workout left out. */
  cardioSessions: number;
  /** Every minute of cardio of the day, blocks of lifting included. */
  cardioMinutes: number;
  /** Minutes of cardio done inside lifting workouts. */
  afterLiftingMinutes: number;
  hardCardio: boolean;
  /** Seconds in heart-rate zones 1 to 5, where a watch recorded them. */
  zoneSeconds: number[] | null;
  modalities: ReadonlySet<ModalityId>;
}

/** A block of a lifting workout this long counts as a cardio session of its own too. */
const BLOCK_SESSION_SECONDS = 20 * 60;

export const hasLifted = (actual: DayActual | undefined): boolean =>
  actual !== undefined && actual.strength !== null;
export const hasDoneCardio = (actual: DayActual | undefined): boolean =>
  (actual?.cardioSessions ?? 0) > 0;
/** Enough cardio inside a lifting workout to be more than a warm-up. */
export const hasDoneBlock = (actual: DayActual | undefined): boolean =>
  (actual?.afterLiftingMinutes ?? 0) >= MIN_BLOCK;

export interface WeekLog {
  workouts: readonly LogWorkout[];
  cardio: readonly CardioActivity[];
  musclesOf: MusclesOf;
  /** Whether the exercise is logged by distance. */
  isByDistance: (exerciseId: string) => boolean;
  calendar: LifterCalendar;
}

const minutesOf = (activities: readonly CardioActivity[]): number =>
  Math.round(sumBy(activities, ({ seconds }) => seconds) / 60);

function zonesOf(activities: readonly CardioActivity[]): number[] | null {
  const recorded = activities.flatMap(({ zoneSeconds }) =>
    zoneSeconds === null ? [] : [zoneSeconds],
  );
  if (recorded.length === 0) return null;
  return [0, 1, 2, 3, 4].map((zone) => sumBy(recorded, (seconds) => seconds[zone] ?? 0));
}

function actualOf(day: string, log: WeekLog): DayActual {
  const isLifting = ({ exerciseId, sets }: LogExercise) =>
    !log.isByDistance(exerciseId) && sets.length > 0 && sets.every((set) => set.meters === null);
  const lifted = log.workouts.filter(
    (workout) =>
      localDay(workout.startedAt, log.calendar) === day && workout.exercises.some(isLifting),
  );
  const done = log.cardio.filter(({ at }) => localDay(at, log.calendar) === day);
  const liftedIds = new Set(lifted.map(({ id }) => id));
  const blocks = done.filter(({ workoutId }) => liftedIds.has(workoutId));
  const worked = lifted.flatMap(({ exercises }) =>
    exercises.filter(isLifting).map(({ exerciseId, sets }) => ({
      exerciseId,
      sets: sets.filter((set) => set.type !== 'warmup').length,
    })),
  );
  const workSets = sumBy(worked, ({ sets }) => sets);
  return {
    day,
    workoutIds: [...new Set([...liftedIds, ...done.map(({ workoutId }) => workoutId)])],
    liftedIds: [...liftedIds],
    workSets,
    strength: workSets === 0 ? null : loadOfSets(worked, log.musclesOf),
    cardioSessions: done.filter(
      ({ workoutId, seconds }) => !liftedIds.has(workoutId) || seconds >= BLOCK_SESSION_SECONDS,
    ).length,
    cardioMinutes: minutesOf(done),
    afterLiftingMinutes: minutesOf(blocks),
    hardCardio: done.some(({ isHard }) => isHard),
    zoneSeconds: zonesOf(done),
    modalities: new Set(done.map(({ modality }) => modality)),
  };
}

/** What was done on each day of the week of `day`, Monday first. */
export function weekActuals(day: string, log: WeekLog): DayActual[] {
  const monday = weekStart(day);
  return Array.from({ length: 7 }, (_, i) => actualOf(addDays(monday, i), log));
}

/** The days up to `today` with training in them, as the planner counts them. */
export const doneDays = (actuals: readonly DayActual[], today: string): DoneDay[] =>
  actuals
    .filter((actual) => actual.day <= today && (hasLifted(actual) || hasDoneCardio(actual)))
    .map(({ day, strength, cardioSessions, hardCardio }) => ({
      day,
      strength,
      cardioCount: cardioSessions,
      hardCardio,
    }));
