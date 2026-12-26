import type { CardioActivity } from './log.js';
import { sameFamily, type ModalityId } from './modality.js';

/** Paces to train at, from the lifter's own results (the app's `cardio_paces.dart`). */

/** How far back results count. */
const LOOK_BACK_MS = 56 * 86_400_000;
/** Shorter efforts say little about a sustained pace; in the water everything is slower. */
const minimumMeters = (modality: ModalityId): number => (modality === 'swim' ? 300 : 1000);
/** A beginner's 5 km pace, seconds per kilometre, where a pace means something without results. */
const BEGINNER: Partial<Record<ModalityId, number>> = {
  ...{ run: 432, treadmill: 432, walk: 600, swim: 1350 },
};

/** The share of the 5 km pace each kind of work is done at, the faster end first. */
const PACES = {
  easy: [1.22, 1.38],
  long: [1.28, 1.42],
  tempo: [1.06, 1.12],
  interval: [0.94, 1],
  recovery: [1.4, 1.6],
} as const;
export type PaceKind = keyof typeof PACES;

/** The pace an effort predicts over 5 km (Riegel: time grows with distance to the power 1.06). */
const fiveKPace = (meters: number, seconds: number): number =>
  (seconds * (5000 / meters) ** 1.06) / 5;

export interface TrainingPaces {
  /** The pace held over a hard 5 km, seconds per kilometre. */
  hard: number;
  /** From the lifter's own results, not a beginner's. */
  isOwn: boolean;
}

/**
 * The hard 5 km pace on an activity, seconds per kilometre: the best its results of the last eight
 * weeks predict, else a beginner's; null for a machine without results, which goes by effort alone.
 */
export function trainingPaces(
  modality: ModalityId,
  history: readonly CardioActivity[],
  now: Date,
): TrainingPaces | null {
  const paces = history
    .filter((activity) => sameFamily(activity.modality, modality))
    .flatMap(({ efforts }) => efforts)
    .filter(
      ({ at, meters, seconds }) =>
        Date.parse(at) >= now.getTime() - LOOK_BACK_MS &&
        meters >= minimumMeters(modality) &&
        seconds > 0,
    )
    .map(({ meters, seconds }) => fiveKPace(meters, seconds));
  if (paces.length > 0) return { hard: Math.min(...paces), isOwn: true };
  const beginner = BEGINNER[modality];
  return beginner === undefined ? null : { hard: beginner, isOwn: false };
}

/** The hard 5 km pace alone. */
export const hardPace = (
  modality: ModalityId,
  history: readonly CardioActivity[],
  now: Date,
): number | null => trainingPaces(modality, history, now)?.hard ?? null;

/** The pace of one kind of work, whole seconds per kilometre as a plan keeps them. */
export function paceFor(kind: PaceKind, hard: number): [number, number] {
  const [from, to] = PACES[kind];
  return [Math.round(hard * from), Math.round(hard * to)];
}

/** The slower end of a kind of work before it is rounded: what repeats are counted by. */
export const slowestPace = (kind: PaceKind, hard: number): number => hard * PACES[kind][1];
