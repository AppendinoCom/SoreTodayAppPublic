import type { Gym, LiveExercise } from '../../api/types';
import { DEFAULT_PLATES, type PlatesConfig } from '../../prefs/appPrefs';

/**
 * A bar and the plate sizes that go on it: every weight that can be loaded and the fewest plates
 * that make it, as the app counts it (`PlateLoading`; fixtures/plate-loading.json). Kilograms.
 */

export type BarKind = NonNullable<LiveExercise['bar']>;

export interface PlateCount {
  plate: number;
  count: number;
}

/** Two weights this close (10 g) are the same: a pound value does not land on the gram. */
const TOLERANCE = 10;
const STEP = TOLERANCE / 1000;
/** The heaviest single side that is looked at, far above any bar. */
const MAX_SIDE = 1_000_000;

const gramsOf = (kilograms: number): number => Math.round(kilograms * 1000);
const gcd = (a: number, b: number): number => (b === 0 ? a : gcd(b, a % b));

/** The fewest plates that make each weight of one side, counted in the greatest common size. */
class SideTable {
  /** All sizes are multiples of this many grams, which keeps the table short. */
  readonly unit: number;
  /** How many plates make so many units, -1 where none do. */
  private readonly fewest = [0];
  /** The plate put on last to get there. */
  private readonly last = [0];

  constructor(readonly sizes: readonly number[]) {
    this.unit = sizes.reduce(gcd, 0);
  }

  /** Every weight up to `to` tried with every size on a lighter one; the heavier size wins a tie. */
  private extend(to: number): void {
    for (let at = this.fewest.length; at <= to; at += 1) {
      let best = -1;
      let plate = 0;
      for (const size of this.sizes) {
        const before = this.fewest[at - size / this.unit];
        if (before === undefined || before < 0 || (best >= 0 && before + 1 >= best)) continue;
        best = before + 1;
        plate = size;
      }
      this.fewest.push(best);
      this.last.push(plate);
    }
  }

  private makes(index: number): boolean {
    this.extend(index);
    return this.fewest[index]! >= 0;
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

  /** The plates that make a side of `grams`, heaviest first; none when they do not. */
  plates(grams: number): PlateCount[] {
    if (this.sizes.length === 0) return [];
    let index = Math.round(grams / this.unit);
    if (Math.abs(index * this.unit - grams) > TOLERANCE || !this.makes(index)) return [];
    const counts = new Map<number, number>();
    for (; index > 0; index -= this.last[index]! / this.unit) {
      const plate = this.last[index]!;
      counts.set(plate, (counts.get(plate) ?? 0) + 1);
    }
    return this.sizes
      .filter((size) => counts.has(size))
      .map((size) => ({ plate: size / 1000, count: counts.get(size)! }));
  }
}

export class PlateLoading {
  readonly barWeight: number;
  /** How many places the plates are split between evenly. */
  readonly sides: number;
  private readonly side: SideTable;

  constructor(input: { bar: number; plates: readonly number[]; sides: number }) {
    this.barWeight = input.bar;
    this.sides = input.sides;
    const sizes = new Set(input.plates.map(gramsOf).filter((grams) => grams > 0));
    this.side = new SideTable([...sizes].sort((a, b) => b - a));
  }

  private total(side: number): number {
    return (gramsOf(this.barWeight) + side * this.sides) / 1000;
  }

  /** The heaviest loadable weight not above `weight`; null below the bar. */
  atOrBelow(weight: number): number | null {
    const spare = gramsOf(weight) + TOLERANCE - gramsOf(this.barWeight);
    if (spare < 0) return null;
    return this.total(this.side.down(Math.min(Math.floor(spare / this.sides), MAX_SIDE)));
  }

  /** The lightest loadable weight not below `weight`; null without plates to get there. */
  atOrAbove(weight: number): number | null {
    const missing = gramsOf(weight) - TOLERANCE - gramsOf(this.barWeight);
    if (missing <= 0) return this.barWeight;
    const side = this.side.up(Math.ceil(missing / this.sides));
    return side === null ? null : this.total(side);
  }

  /** The loadable weight closest to `weight`, the heavier of two equally close. */
  nearest(weight: number): number {
    const lower = this.atOrBelow(weight);
    const upper = this.atOrAbove(weight);
    if (lower === null) return upper ?? this.barWeight;
    if (upper === null) return lower;
    return upper - weight <= weight - lower ? upper : lower;
  }

  /** The plates of one side, heaviest first; none for a weight that cannot be loaded. */
  platesFor(loaded: number): PlateCount[] {
    const spare = gramsOf(loaded) - gramsOf(this.barWeight);
    return spare <= 0 ? [] : this.side.plates(Math.round(spare / this.sides));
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

/** How to load a target weight, and the loadable weights around one no plates make. */
export interface PlateBreakdown {
  target: number;
  bar: number;
  sides: number;
  perSide: PlateCount[];
  /** What the bar weighs with `perSide` on: never above the target, never less than the bar. */
  loaded: number;
  below: number | null;
  above: number | null;
  exact: boolean;
}

export function breakDown(target: number, loading: PlateLoading): PlateBreakdown {
  const loaded = loading.atOrBelow(target) ?? loading.barWeight;
  return {
    ...{ target, loaded, bar: loading.barWeight, sides: loading.sides },
    perSide: loading.platesFor(loaded),
    below: loading.atOrBelow(target - 2 * STEP),
    above: loading.atOrAbove(target + 2 * STEP),
    exact: Math.abs(loaded - target) < 0.011,
  };
}

/**
 * The bars and plates of a gym that says its own, else those of the settings. What such a gym leaves
 * out is the usual one, as the app reads it and as the weight tips are rounded.
 */
export function platesAt(gym: Pick<Gym, 'weights'> | undefined, own: PlatesConfig): PlatesConfig {
  const there = gym?.weights?.plates;
  if (!there) return own;
  return {
    bar: there.bar ?? DEFAULT_PLATES.bar,
    dumbbell: there.dumbbell ?? DEFAULT_PLATES.dumbbell,
    otherBar: there.otherBar ?? DEFAULT_PLATES.otherBar,
    plates: there.plates?.length ? there.plates : DEFAULT_PLATES.plates,
  };
}

/** The dumbbells a gym has made up already: nobody loads plates on those. */
const READY_DUMBBELLS = ['dumbbell', 'adjustable-dumbbells'];

const LOADED_DUMBBELLS = 'dumbbell-handles';

/**
 * Whether plates go on the bar of an exercise at a gym. On dumbbells only where it has handles to
 * load and none made up; with no gym set they are taken as made up.
 */
export const takesPlates = (
  bar: BarKind | null,
  gym: { items: readonly string[] } | null | undefined,
): boolean => {
  if (bar !== 'dumbbell') return bar !== null;
  const items = gym?.items ?? [];
  return items.includes(LOADED_DUMBBELLS) && !items.some((item) => READY_DUMBBELLS.includes(item));
};
