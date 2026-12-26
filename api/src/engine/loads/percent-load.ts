import { estimateOneRepMax } from '../stats/one-rep-max.js';
import { detectBarKind, isBodyweight } from '../workout/exercise-load.js';
import { countedSessions, type EarlierSession } from '../workout/previous-values.js';
import type { TipSettings } from '../tips/tip-settings.js';
import { percentOf } from './percent-target.js';
import { loadingOf } from './plate-loading.js';
import { weightStepsFor, type GymHere, type LoadedExercise } from './gym-loads.js';
import { WeightGrid } from './weight-grid.js';

/** What a percentage of the lifter's one-rep max comes to (the app's `percentLoadOf`). */

/** How far back sessions count for the lifter's strength of today. */
export const RECENT_MAX_DAYS = 120;
const DAY = 86_400_000;

/**
 * The lifter's one-rep max of an exercise now, in kilograms: the best Epley estimate of the last
 * 120 days, of sets up to 12 reps, warm-ups left out. Nothing before the progress reference they
 * chose counts, nor a set nobody could have lifted. Null when no set can give one.
 */
export function recentMax(
  sessions: readonly EarlierSession[],
  resetAt: string | null,
  now: Date,
): number | null {
  const since = now.getTime() - RECENT_MAX_DAYS * DAY;
  const estimates = countedSessions(sessions, null, resetAt)
    .filter(({ at }) => Date.parse(at) > since)
    .flatMap(({ sets }) => sets.filter(({ type }) => type !== 'warmup'))
    .flatMap(({ weight, reps }) => estimateOneRepMax(weight, reps) ?? []);
  return estimates.length === 0 ? null : Math.max(...estimates);
}

/** What can be loaded for an exercise looked at outside a workout (the app's `plannedGrid`). */
export function plannedGrid(
  exercise: LoadedExercise,
  gym: GymHere | null,
  settings: TipSettings,
): WeightGrid {
  const bar = settings.showsPlates ? detectBarKind(exercise.name, exercise.equipment) : null;
  return new WeightGrid({
    unit: settings.unit,
    choice: settings.step,
    loading: bar === null ? null : loadingOf(bar, settings.plates),
    steps: gym === null ? null : weightStepsFor(exercise, gym, settings.plates),
  });
}

export interface PercentLoad {
  from: number;
  to: number;
}

/**
 * The weights a percentage asks for: the heaviest that can be loaded and are not over it. Null for
 * what is no percentage and for a bodyweight exercise, whose log holds the added weight alone.
 */
export function percentLoadOf(
  percent: unknown,
  max: number,
  exercise: LoadedExercise,
  grid: WeightGrid,
): PercentLoad | null {
  const target = percentOf(percent);
  if (target === null || isBodyweight(exercise.equipment)) return null;
  const at = (share: number) => grid.atMost((max * share) / 100);
  return { from: at(target.min), to: at(target.max) };
}
