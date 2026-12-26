import { type LifterCalendar } from '../calendar/lifter-calendar.js';
import { summarizeSession, type SessionSummary } from './exercise-history.js';
import {
  byMoment,
  dayOfWorkout,
  groupBy,
  sumBy,
  type InfoOf,
  type LogSet,
  type LogWorkout,
  type Programs,
} from './log.js';
import { primaryReach } from './muscles.js';
import { isWithin, type StatsPeriod } from './period.js';
import { isWorkSet } from './sets.js';
import {
  exerciseTrend,
  windowSets,
  type ProgressWindow,
  type WindowSets,
} from './strength-trend.js';

/** The exercises of the log side by side: how often, how heavy and which way each goes. */

/** What the sessions of an exercise are followed by. */
export type ExerciseMeasure = 'oneRepMax' | 'weight' | 'reps' | 'seconds' | 'meters';

/** The heaviest set, or without a weight the one with most reps or the longest. */
export interface TopSet {
  weight: number | null;
  reps: number | null;
  seconds: number | null;
  meters: number | null;
  startedAt: string;
  workoutId: string;
}

export interface ExerciseRow {
  exerciseId: string;
  name: string | null;
  /** The muscles it trains as primary ones, a region spread over its muscles. */
  muscles: string[];
  /** Logged by distance, or with a distance on a set. */
  isCardio: boolean;
  lastAt: string;
  sessionsEver: number;
  /** Everything below is of the period. */
  sessions: number;
  sessionsBefore: number | null;
  sets: number;
  volume: number;
  meters: number;
  seconds: number;
  top: TopSet | null;
  oneRepMax: number | null;
  /** Seconds per kilometre of the fastest session. */
  pace: number | null;
  /**
   * Change of the estimated max between the halves of the period, by the rule of the muscle
   * progress; null when the period cannot tell.
   */
  change: number | null;
  measure: ExerciseMeasure;
  /** The measure of each session of the period, oldest first. */
  series: { at: string; workoutId: string; value: number }[];
}

interface Session extends SessionSummary {
  day: string;
  sets: LogSet[];
}

function sessionsByExercise(
  workouts: readonly LogWorkout[],
  calendar: LifterCalendar,
): Map<string, Session[]> {
  const found = new Map<string, Session[]>();
  for (const workout of [...workouts].sort((a, b) => byMoment(a.startedAt, b.startedAt))) {
    for (const [exerciseId, own] of groupBy(workout.exercises, (e) => e.exerciseId)) {
      const sets = own.flatMap((exercise) => exercise.sets);
      if (!sets.some(isWorkSet)) continue;
      const session = {
        ...summarizeSession({ workoutId: workout.id, startedAt: workout.startedAt, sets }),
        day: dayOfWorkout(workout, calendar),
        sets,
      };
      found.set(exerciseId, [...(found.get(exerciseId) ?? []), session]);
    }
  }
  return found;
}

/** How two sets rank: by weight, then reps, then time, then distance. */
const rankOf = (set: LogSet): number[] => [
  set.weight ?? 0,
  set.reps ?? 0,
  set.seconds ?? 0,
  set.meters ?? 0,
];

function isBetter(set: LogSet, than: LogSet, byDistance: boolean): boolean {
  if (byDistance) return (set.meters ?? 0) > (than.meters ?? 0);
  const other = rankOf(than);
  const own = rankOf(set);
  const first = own.findIndex((value, i) => value !== other[i]);
  return first !== -1 && (own[first] as number) > (other[first] as number);
}

function topSetOf(sessions: readonly Session[], isCardio: boolean): TopSet | null {
  let top: { set: LogSet; session: Session } | null = null;
  for (const session of sessions)
    for (const set of session.sets.filter(isWorkSet))
      if (top === null || isBetter(set, top.set, isCardio)) top = { set, session };
  if (top === null) return null;
  const { weight, reps, seconds, meters } = top.set;
  const { startedAt, workoutId } = top.session;
  return { weight, reps, seconds, meters, startedAt, workoutId };
}

const mostReps = (session: Session): number | null => {
  const reps = session.sets.filter(isWorkSet).flatMap((set) => set.reps ?? []);
  return reps.length === 0 ? null : Math.max(...reps);
};

const VALUE_OF: Readonly<Record<ExerciseMeasure, (session: Session) => number | null>> = {
  oneRepMax: (session) => session.bestOneRepMax,
  // Sets too long to tell a max from are followed by their weight.
  weight: (session) => session.topWeight,
  reps: mostReps,
  seconds: (session) => session.seconds,
  meters: (session) => session.meters,
};

/** What an exercise is followed by: the first of these any session of it has. */
function measureOf(sessions: readonly Session[], isCardio: boolean): ExerciseMeasure {
  const order: ExerciseMeasure[] = isCardio
    ? ['meters', 'seconds']
    : ['oneRepMax', 'weight', 'reps', 'seconds'];
  return order.find((measure) => sessions.some((s) => VALUE_OF[measure](s) !== null)) ?? 'reps';
}

const bestOf = (values: readonly (number | null)[], pick: (...values: number[]) => number) => {
  const known = values.filter((value) => value !== null);
  return known.length === 0 ? null : pick(...known);
};

function rowOf(
  exerciseId: string,
  sessions: readonly Session[],
  { infoOf, period }: { infoOf: InfoOf; period: StatsPeriod },
  trendSets: WindowSets | undefined,
): ExerciseRow {
  const info = infoOf(exerciseId);
  const isCardio =
    info?.inputMode === 'distance' ||
    sessions.some((session) => session.sets.some((set) => set.meters !== null));
  const own = sessions.filter((session) => isWithin(session.day, period));
  const { before } = period;
  const measure = measureOf(sessions, isCardio);
  return {
    exerciseId,
    name: info?.name ?? null,
    muscles: [...primaryReach(info?.primaryMuscles ?? [])],
    isCardio,
    lastAt: sessions.at(-1)?.startedAt ?? '',
    sessionsEver: sessions.length,
    sessions: own.length,
    sessionsBefore: before === null ? null : sessions.filter((s) => isWithin(s.day, before)).length,
    sets: sumBy(own, (session) => session.workSets),
    volume: sumBy(own, (session) => session.volume),
    meters: sumBy(own, (session) => session.meters ?? 0),
    seconds: sumBy(own, (session) => session.seconds ?? 0),
    top: topSetOf(own, isCardio),
    oneRepMax: bestOf(
      own.map((session) => session.bestOneRepMax),
      Math.max,
    ),
    pace: bestOf(
      own.map((session) => session.pace),
      Math.min,
    ),
    change: isCardio
      ? null
      : (exerciseTrend(exerciseId, trendSets, { highReps: true })?.change ?? null),
    measure,
    series: own.flatMap((session) => {
      const value = VALUE_OF[measure](session);
      return value === null ? [] : [{ at: session.startedAt, workoutId: session.workoutId, value }];
    }),
  };
}

export interface ExerciseTableInput {
  workouts: readonly LogWorkout[];
  infoOf: InfoOf;
  programs: Programs;
  period: StatsPeriod;
  /** The halves of the period the change is told between. */
  window: ProgressWindow;
  calendar: LifterCalendar;
}

/** Every exercise ever logged, the one trained last first. */
export function exerciseTable(input: ExerciseTableInput): ExerciseRow[] {
  const trends = windowSets(input.workouts, input.window, input.programs);
  return [...sessionsByExercise(input.workouts, input.calendar)]
    .map(([id, sessions]) => rowOf(id, sessions, input, trends.get(id)))
    .sort((a, b) => byMoment(b.lastAt, a.lastAt) || (a.exerciseId < b.exerciseId ? -1 : 1));
}
