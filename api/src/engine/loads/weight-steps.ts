import type { PlateLoading } from './plate-loading.js';

/** The weights an exercise can really be loaded with in a gym (the app's `WeightSteps`). */
export interface WeightSteps {
  kind: 'list' | 'plates';
  /**
   * The gym itself said these are its weights. Weights only assumed (the usual dumbbells, a usual
   * stack, the lifter's own plates) give way to a step the lifter picked.
   */
  isStated: boolean;
  /** The heaviest weight there not above `weight`; null below the lightest. */
  atOrBelow(weight: number): number | null;
  /** The lightest weight there not below `weight`; null above the heaviest. */
  atOrAbove(weight: number): number | null;
  /** The weight there closest to `weight`, the heavier of two equally close. */
  nearest(weight: number): number;
}

const TOLERANCE = 0.01;

/** A fixed list of weights: dumbbells, kettlebells, a machine stack. */
export function listedWeights(weights: readonly number[], isStated: boolean): WeightSteps {
  const sorted = [...weights].sort((a, b) => a - b);
  const atOrBelow = (weight: number) =>
    sorted.findLast((each) => each <= weight + TOLERANCE) ?? null;
  const atOrAbove = (weight: number) => sorted.find((each) => each >= weight - TOLERANCE) ?? null;
  return {
    kind: 'list',
    isStated,
    atOrBelow,
    atOrAbove,
    nearest(weight) {
      const lower = atOrBelow(weight);
      const upper = atOrAbove(weight);
      if (lower === null) return upper ?? weight;
      if (upper === null) return lower;
      return upper - weight <= weight - lower ? upper : lower;
    },
  };
}

/** A bar or a plate-loaded machine and the plates of the gym. */
export const plateWeights = (loading: PlateLoading, isStated: boolean): WeightSteps => ({
  kind: 'plates',
  isStated,
  atOrBelow: (weight) => loading.atOrBelow(weight),
  atOrAbove: (weight) => loading.atOrAbove(weight),
  nearest: (weight) => loading.nearest(weight),
});
