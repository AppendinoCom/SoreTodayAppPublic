import { cardioLoad } from './cardio-load.js';
import { sumBy, type InfoOf, type LogSet, type LogWorkout } from './log.js';
import { exerciseShares, FIGURE_MUSCLES, muscleShares } from './muscles.js';
import { isWorkSet } from './sets.js';

/**
 * How fresh every muscle is (the app's `recovery.dart`): each workout tires the muscles of its
 * exercises, and from then on they recover at a steady pace. Pinned by
 * `fixtures/muscle-recovery.json`.
 */

/** Hard sets in one go that leave a muscle with nothing. */
const SETS_TO_EXHAUST = 8;
/** Days after which nothing is left of what was done. */
const LOOK_BACK_DAYS = 14;
/** A set left this far or further from failure tires half as much. */
const EASY_SET_RIR = 4;
/** From this freshness on a muscle counts as ready to train. */
export const READY_FRESHNESS = 0.9;

const HOURS_LARGE = 96;
const HOURS_SMALL = 48;
const HOURS_REST = 72;
const LARGE = new Set(['Quads', 'Hamstrings', 'Glutes', 'Lower Back']);
const SMALL = new Set([
  'Biceps',
  'Triceps',
  'Forearms',
  'Calves',
  'Abs',
  'Obliques',
  'Serratus',
  'Neck',
]);

export interface MuscleRecovery {
  muscle: string;
  /** From 0 (just trained to exhaustion) to 1 (fully recovered). */
  freshness: number;
  isReady: boolean;
  /** When it last did work that counts in the last two weeks. */
  lastTrainedAt: string | null;
  /** When it is fully recovered; null when it already is. */
  readyAt: string | null;
}

/** Hours a muscle needs from exhausted to fully fresh. */
function recoveryHours(muscle: string): number {
  if (LARGE.has(muscle)) return HOURS_LARGE;
  return SMALL.has(muscle) ? HOURS_SMALL : HOURS_REST;
}

/** The share of a full recovery a muscle makes in `ms`, counted in whole minutes as the app does. */
const recovered = (muscle: string, ms: number): number =>
  Math.trunc(ms / 60_000) / 60 / recoveryHours(muscle);

const effortOf = (set: LogSet): number => (set.rir !== null && set.rir >= EASY_SET_RIR ? 0.5 : 1);

/** Hard sets per muscle of one workout; cardio counts by its time and how hard it went. */
function loadOf(workout: LogWorkout, infoOf: InfoOf): Map<string, number> {
  const load = new Map<string, number>();
  const add = (muscle: string, sets: number) => load.set(muscle, (load.get(muscle) ?? 0) + sets);
  for (const exercise of workout.exercises) {
    const info = infoOf(exercise.exerciseId);
    if (info === undefined) continue;
    const cardio = cardioLoad(workout, exercise, info);
    if (cardio !== null) {
      for (const [muscle, sets] of cardio) add(muscle, sets);
      continue;
    }
    const sets = sumBy(exercise.sets.filter(isWorkSet), effortOf);
    if (sets === 0) continue;
    for (const [muscle, share] of exerciseShares(info.primaryMuscles, info.secondaryMuscles))
      add(muscle, sets * share);
  }
  return load;
}

/** Hard sets per muscle that land at one moment: what a planned session will take out of them. */
export interface TimedLoad {
  /** Milliseconds. */
  at: number;
  muscles: ReadonlyMap<string, number>;
}

interface Tired {
  fatigue: number;
  /** Milliseconds. */
  at: number;
}

/** The loads in the order they landed, those after `now` or too long ago left out. */
function loadsBefore(
  workouts: readonly LogWorkout[],
  planned: readonly TimedLoad[],
  infoOf: InfoOf,
  now: number,
): TimedLoad[] {
  const counts = (at: number) => at <= now && at > now - LOOK_BACK_DAYS * 86_400_000;
  const done = workouts.filter(({ startedAt }) => counts(Date.parse(startedAt)));
  return [
    ...done.map((workout) => ({
      at: Date.parse(workout.startedAt),
      muscles: loadOf(workout, infoOf),
    })),
    ...planned.filter(({ at }) => counts(at)),
  ].sort((a, b) => a.at - b.at);
}

function fatigueAfter(loads: readonly TimedLoad[]): Map<string, Tired> {
  const tired = new Map<string, Tired>();
  for (const { at, muscles } of loads) {
    for (const [muscle, sets] of muscles) {
      const known = tired.get(muscle);
      const left =
        known === undefined ? 0 : Math.max(0, known.fatigue - recovered(muscle, at - known.at));
      tired.set(muscle, { fatigue: Math.min(1, left + sets / SETS_TO_EXHAUST), at });
    }
  }
  return tired;
}

/**
 * Every muscle of the figure at `now`, head to toe. `planned` adds load still to come, for a
 * forecast; without it this is the state of the log alone.
 */
export function muscleRecovery(
  workouts: readonly LogWorkout[],
  infoOf: InfoOf,
  now: Date,
  planned: readonly TimedLoad[] = [],
): MuscleRecovery[] {
  const tired = fatigueAfter(loadsBefore(workouts, planned, infoOf, now.getTime()));
  return FIGURE_MUSCLES.map((muscle) => {
    const known = tired.get(muscle);
    if (known === undefined)
      return { muscle, freshness: 1, isReady: true, lastTrainedAt: null, readyAt: null };
    const left = Math.max(0, known.fatigue - recovered(muscle, now.getTime() - known.at));
    const minutes = Math.ceil(left * recoveryHours(muscle) * 60);
    return {
      muscle,
      freshness: 1 - left,
      isReady: 1 - left >= READY_FRESHNESS,
      lastTrainedAt: new Date(known.at).toISOString(),
      readyAt: left <= 0 ? null : new Date(now.getTime() + minutes * 60_000).toISOString(),
    };
  });
}

/** How fresh a muscle is, 0 to 1, as {@link freshnessFrom} reads it. */
export type FreshnessOf = (muscle: string) => number;

/**
 * The freshness of any muscle by name (the app's `RecoveryState.freshnessOf`): the name of a whole
 * region gives the mean of its muscles by how much an exercise for the region works each; a name
 * the figure does not follow is fresh.
 */
export function freshnessFrom(muscles: readonly MuscleRecovery[]): FreshnessOf {
  const byMuscle = new Map(muscles.map(({ muscle, freshness }) => [muscle, freshness]));
  return (muscle) => {
    let sum = 0;
    let weight = 0;
    for (const [name, share] of Object.entries(muscleShares(muscle))) {
      sum += (byMuscle.get(name) ?? 1) * share;
      weight += share;
    }
    return weight === 0 ? 1 : sum / weight;
  };
}
