import { pickedStep, usualStep, type SuggestedWeightStep, type WeightUnit } from './lifter-unit.js';
import type { PlateLoading } from './plate-loading.js';
import type { WeightSteps } from './weight-steps.js';

/** Absorbs the noise of a pound value that went through kilograms. */
const SLACK = 1e-6;
/** Past the tolerance of the lists and plates, so the next weight is a new one. */
const GAP = 0.02;

export interface GridOf {
  unit: WeightUnit;
  /** The bar and plates of the exercise. */
  loading?: PlateLoading | null;
  /** The weights the gym has for the exercise. */
  steps?: WeightSteps | null;
  /** The step of suggestions the lifter picked. */
  choice?: SuggestedWeightStep;
}

/**
 * The weights a suggestion may name, in kilograms (the app's `WeightGrid`). The more specific rule
 * first: the weights the gym says it has; on plates the gym lists, a weight on the picked step when
 * they make it, else the nearest loadable one; multiples of the step the lifter picked; the weights
 * only assumed for the gym, else the lifter's own bar and plates; multiples of the unit's step.
 */
export class WeightGrid {
  /** The lifter's smallest jump: the step they picked, else the unit's usual one. */
  readonly step: number;
  private readonly isPicked: boolean;
  /** The gym's weights, where they decide alone. */
  private readonly listed: WeightSteps | null;
  /** With a picked step, what the plates the gym lists can make. */
  private readonly plates: WeightSteps | null;
  /** The bar and plates, without a picked step. */
  private readonly loading: PlateLoading | null;

  constructor({ unit, loading = null, steps = null, choice = 'usual' }: GridOf) {
    const picked = pickedStep(choice, unit);
    this.isPicked = picked !== null;
    this.step = picked ?? usualStep(unit);
    const isStatedPlates = steps !== null && steps.isStated && steps.kind === 'plates';
    const decides = steps !== null && steps.isStated && steps.kind !== 'plates';
    this.listed = !this.isPicked || decides ? steps : null;
    this.plates = this.isPicked && isStatedPlates ? steps : null;
    this.loading = this.isPicked ? null : loading;
  }

  /** The grid weight closest to `weight`; with a picked step at least one step when over zero. */
  nearest(weight: number): number {
    if (this.listed !== null) return this.listed.nearest(weight);
    const onStep = this.stepNearest(weight);
    if (this.plates !== null) return this.loadable(onStep) ?? this.plates.nearest(weight);
    return this.loading?.nearest(weight) ?? onStep;
  }

  /** Whether a weight the lifter chose may be suggested back as it is. */
  keeps(weight: number): boolean {
    return !this.isPicked || Math.abs(this.nearest(weight) - weight) < GAP;
  }

  /** The next grid weight over `weight`; `weight` itself when nothing heavier can be made. */
  above(weight: number): number {
    if (this.listed !== null) return this.listed.atOrAbove(weight + GAP) ?? weight;
    const next = this.tidy((Math.floor(weight / this.step + SLACK) + 1) * this.step);
    if (this.plates !== null)
      return this.loadable(next) ?? this.plates.atOrAbove(weight + GAP) ?? weight;
    if (this.loading !== null) return this.loading.above(weight) ?? weight;
    return next;
  }

  /** The next grid weight under `weight`; null when there is none. */
  below(weight: number): number | null {
    if (this.listed !== null) return this.listed.atOrBelow(weight - GAP);
    const count = Math.ceil(weight / this.step - SLACK) - 1;
    const next = count < 0 ? null : this.tidy(count * this.step);
    if (this.plates !== null) return this.loadable(next) ?? this.plates.atOrBelow(weight - GAP);
    if (this.loading !== null) return this.loading.below(weight);
    return next;
  }

  /**
   * The heaviest grid weight not over `weight`, for one worked out from the lifter's maximum:
   * better a rep too easy than a set missed. The lightest there is when nothing is that light.
   */
  atMost(weight: number): number {
    const near = this.nearest(weight);
    return near <= weight + SLACK ? near : (this.below(near) ?? near);
  }

  private stepNearest(weight: number): number {
    const count = Math.round(weight / this.step + SLACK);
    if (count <= 0) return this.isPicked && weight > 0 ? this.step : 0;
    return this.tidy(count * this.step);
  }

  /** `weight` when the gym's plates can make it. */
  private loadable(weight: number | null): number | null {
    if (weight === null || this.plates === null) return null;
    return Math.abs(this.plates.nearest(weight) - weight) < GAP ? weight : null;
  }

  /** Rids a multiple of the lifter's own step of float noise, to the gram. */
  private tidy(kilograms: number): number {
    return this.isPicked ? Math.round(kilograms * 1000) / 1000 : kilograms;
  }
}
