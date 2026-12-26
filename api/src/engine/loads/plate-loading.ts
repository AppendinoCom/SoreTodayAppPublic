import type { BarKind } from '../workout/exercise-load.js';

/**
 * A bar and the plate sizes that go on it: every weight that can be loaded, found exactly and not
 * greedily (the app's `PlateLoading`; fixtures/plate-loading.json). Kilograms.
 */

/** The bars and plates a lifter or a gym has. */
export interface PlatesConfig {
  bar: number;
  dumbbell: number;
  otherBar: number;
  plates: readonly number[];
}

export const DEFAULT_PLATES: PlatesConfig = {
  bar: 20,
  dumbbell: 2.5,
  otherBar: 15,
  plates: [25, 20, 15, 10, 5, 2.5, 1.25],
};

/** Two weights this close (10 g) are the same: a pound value does not land on the gram. */
const TOLERANCE = 10;
const STEP = TOLERANCE / 1000;
/** The heaviest single side that is looked at, far above any bar. */
const MAX_SIDE = 1_000_000;

const gramsOf = (kilograms: number): number => Math.round(kilograms * 1000);
const gcd = (a: number, b: number): number => (b === 0 ? a : gcd(b, a % b));

/** Which weights of one side the plates make, counted in their greatest common size. */
class SideTable {
  /** All sizes are multiples of this many grams, which keeps the table short. */
  private readonly unit: number;
  private readonly made = [true];

  constructor(private readonly sizes: readonly number[]) {
    this.unit = sizes.reduce(gcd, 0);
  }

  private makes(index: number): boolean {
    for (let at = this.made.length; at <= index; at += 1)
      this.made.push(this.sizes.some((size) => this.made[at - size / this.unit] === true));
    return this.made[index]!;
  }

  /** The heaviest side of at most `grams`. */
  down(grams: number): number {
    if (this.sizes.length === 0) return 0;
    let index = Math.floor(grams / this.unit);
    while (!this.makes(index)) index -= 1;
    return index * this.unit;
  }

  /** The lightest side of at least `grams`; one is always found within a smallest plate. */
  up(grams: number): number | null {
    const smallest = this.sizes.at(-1);
    if (smallest === undefined || grams > MAX_SIDE) return null;
    const first = Math.ceil(grams / this.unit);
    for (let index = first; index <= first + smallest / this.unit; index += 1)
      if (this.makes(index)) return index * this.unit;
    return null;
  }
}

export class PlateLoading {
  private readonly bar: number;
  /** How many places the plates are split between evenly. */
  private readonly sides: number;
  private readonly side: SideTable;

  constructor(input: { bar: number; plates: readonly number[]; sides: number }) {
    this.bar = input.bar;
    this.sides = input.sides;
    const sizes = new Set(input.plates.map(gramsOf).filter((grams) => grams > 0));
    this.side = new SideTable([...sizes].sort((a, b) => b - a));
  }

  private total(side: number): number {
    return (gramsOf(this.bar) + side * this.sides) / 1000;
  }

  /** The heaviest loadable weight not above `weight`; null below the bar. */
  atOrBelow(weight: number): number | null {
    const spare = gramsOf(weight) + TOLERANCE - gramsOf(this.bar);
    if (spare < 0) return null;
    return this.total(this.side.down(Math.min(Math.floor(spare / this.sides), MAX_SIDE)));
  }

  /** The lightest loadable weight not below `weight`; null without plates to get there. */
  atOrAbove(weight: number): number | null {
    const missing = gramsOf(weight) - TOLERANCE - gramsOf(this.bar);
    if (missing <= 0) return this.bar;
    const side = this.side.up(Math.ceil(missing / this.sides));
    return side === null ? null : this.total(side);
  }

  /** The next loadable weight under `weight`. */
  below(weight: number): number | null {
    return this.atOrBelow(weight - 2 * STEP);
  }

  /** The next loadable weight over `weight`. */
  above(weight: number): number | null {
    return this.atOrAbove(weight + 2 * STEP);
  }

  /** The loadable weight closest to `weight`, the heavier of two equally close; never under the bar. */
  nearest(weight: number): number {
    const lower = this.atOrBelow(weight);
    const upper = this.atOrAbove(weight);
    if (lower === null) return upper ?? this.bar;
    if (upper === null) return lower;
    return upper - weight <= weight - lower ? upper : lower;
  }
}

/** The empty weight of a bar: the lifter's own for the first three, the usual one for the rest. */
const barWeight = (bar: BarKind, config: PlatesConfig): number =>
  ({
    barbell: config.bar,
    dumbbell: config.dumbbell,
    otherBar: config.otherBar,
    ezBar: 10,
    smithMachine: 20,
    trapBar: 25,
    none: 0,
  })[bar];

export const loadingOf = (bar: BarKind, config: PlatesConfig): PlateLoading =>
  new PlateLoading({
    bar: barWeight(bar, config),
    plates: config.plates,
    sides: bar === 'none' ? 1 : 2,
  });
