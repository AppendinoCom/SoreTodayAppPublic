/**
 * The fixed weights of a gym seen as a regular series, lightest to heaviest in even steps, plus
 * the odd ones that do not fit it (the app's `WeightSeries`; fixtures/gym-weight-edits.json). What
 * is stored stays the list: `detectSeries` reads a series out of it and `weightsOf` gives the very
 * same list back. Kilograms.
 */
export interface WeightSeries {
  lightest: number;
  heaviest: number;
  step: number;
  /** Weights outside the series, lightest first. */
  extras: readonly number[];
  /** Exact weights a value of the series is snapped to: the stored ones and the ones offered. */
  anchors: readonly number[];
}

/** Two weights this close are the same: pounds kept in kilograms round apart by a gram or so. */
const TOLERANCE = 0.0025;
/** The longest series that is written out, so a tiny step cannot run away. */
const MAX_LENGTH = 200;

export const toGram = (kilograms: number): number => Math.round(kilograms * 1000) / 1000;
export const lightestFirst = (weights: readonly number[]): number[] =>
  [...weights].sort((a, b) => a - b);

const closest = (list: readonly number[], kg: number): number | undefined =>
  list.find((weight) => Math.abs(weight - kg) < TOLERANCE);

/** The regular weights of the series, lightest first. */
export function regularWeights(series: WeightSeries): number[] {
  const { lightest, heaviest, step, anchors } = series;
  if (step <= 0 || heaviest < lightest) return [lightest];
  const values: number[] = [];
  for (let index = 0; index < MAX_LENGTH; index += 1) {
    const kg = lightest + index * step;
    if (kg > heaviest + TOLERANCE) break;
    values.push(closest(anchors, kg) ?? toGram(kg));
  }
  return values;
}

/** Every weight of the series, lightest first, each once. */
export function weightsOf(series: WeightSeries): number[] {
  const all = regularWeights(series);
  for (const kg of series.extras) if (closest(all, kg) === undefined) all.push(kg);
  return lightestFirst(all);
}

type SeriesChange = Partial<Pick<WeightSeries, 'lightest' | 'heaviest' | 'step' | 'extras'>>;

/**
 * The series with another end or step. A lightest above the heaviest takes it along and the other
 * way round, and the heaviest is always a weight of the series itself.
 */
export function changedSeries(series: WeightSeries, change: SeriesChange): WeightSeries {
  let { lightest, heaviest } = { ...series, ...change };
  if (heaviest < lightest) {
    if (change.lightest === undefined) lightest = heaviest;
    else heaviest = lightest;
  }
  const next = { ...series, ...change, lightest, heaviest };
  return { ...next, heaviest: regularWeights(next).at(-1)! };
}

/** The weights the series can end at, from the lightest up to `max`. */
export const heaviestChoices = (series: WeightSeries, max: number): number[] =>
  regularWeights(changedSeries(series, { heaviest: Math.max(max, series.lightest) }));

interface Run {
  start: number;
  step: number;
  length: number;
}

/** The longest evenly spaced run; a tie goes to the lighter start, then to the smaller step. */
function longestRun(sorted: readonly number[]): Run | null {
  const gaps = sorted.slice(1).map((kg, index) => kg - sorted[index]!);
  const steps = lightestFirst([...new Set(gaps.filter((gap) => gap > TOLERANCE))]);
  let best: Run | null = null;
  for (const start of sorted) {
    for (const step of steps) {
      let length = 1;
      while (closest(sorted, start + length * step) !== undefined) length += 1;
      if (length >= 3 && length > (best?.length ?? 0)) best = { start, step, length };
    }
  }
  return best;
}

/**
 * `weights` as the longest regular series in them, of at least three, plus the rest; null when no
 * three are evenly spaced. `choices` are anchors as well, for later edits.
 */
export function detectSeries(
  weights: readonly number[],
  choices: readonly number[] = [],
): WeightSeries | null {
  const sorted = lightestFirst(weights);
  const best = longestRun(sorted);
  if (best === null) return null;
  const run = Array.from({ length: best.length }, (_, index) =>
    closest(sorted, best.start + index * best.step)!,
  );
  return {
    lightest: best.start,
    heaviest: run.at(-1)!,
    step: best.step,
    extras: sorted.filter((kg) => !run.includes(kg)),
    anchors: [...sorted, ...choices],
  };
}
