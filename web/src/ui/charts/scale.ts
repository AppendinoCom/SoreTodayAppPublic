import { locale } from '../../text/text';

/** The arithmetic of the charts' axes. */

export interface Ticks {
  low: number;
  high: number;
  values: number[];
}

/** The nearest step of 1, 2, 2.5 or 5 times a power of ten that is not under `raw`. */
function niceStep(raw: number): number {
  const power = 10 ** Math.floor(Math.log10(raw));
  const times = raw / power;
  const step = [1, 2, 2.5, 5, 10].find((candidate) => times <= candidate + 1e-9) ?? 10;
  return step * power;
}

const clean = (value: number) => Number(value.toPrecision(12));

/** The lowest and the highest value, stretched evenly to `minSpan`. */
function extentOf(values: readonly number[], fromZero: boolean, minSpan: number): [number, number] {
  const zero = fromZero ? [0] : [];
  const highest = Math.max(...(values.length > 0 ? values : [1]), ...zero);
  const lowest = Math.min(...(values.length > 0 ? values : [0]), ...zero);
  const missing = Math.max(minSpan - (highest - lowest), 0) / 2;
  return [lowest - missing, highest + missing];
}

/**
 * Round ticks that hold `values`: from zero for bars, around the values for a line. `whole` keeps
 * the steps of a count at whole numbers; `minSpan` keeps a small change from filling the axis.
 */
export function niceTicks(
  values: readonly number[],
  { fromZero = false, whole = false, count = 4, minSpan = 0 } = {},
): Ticks {
  const [least, most] = extentOf(values, fromZero, minSpan);
  const span = most - least || Math.abs(most) * 0.1 || 1;
  const nice = niceStep(span / count);
  const step = whole ? Math.max(1, Math.floor(nice)) : nice;
  let low = Math.floor(least / step + 1e-9) * step;
  let high = Math.ceil(most / step - 1e-9) * step;
  if (high === low) {
    high += step;
    if (!fromZero) low -= step;
  }
  const ticks: number[] = [];
  for (let value = low; value <= high + step / 1e6; value += step) ticks.push(clean(value));
  return { low: clean(low), high: clean(high), values: ticks };
}

const CLOCK_STEPS = [1, 2, 5, 10, 15, 30, 60, 120, 300, 600, 900, 1800, 3600, 7200, 14_400];

/** Ticks for times in seconds: at whole 5, 15 or 30 seconds and minutes, as a clock counts. */
export function clockTicks(values: readonly number[], count = 4): Ticks {
  const most = Math.max(...values);
  const least = Math.min(...values);
  const wanted = (most - least) / count;
  const step = CLOCK_STEPS.find((candidate) => candidate >= wanted) ?? 14_400;
  const low = Math.floor(least / step) * step;
  const high = Math.max(Math.ceil(most / step) * step, low + step);
  return {
    low,
    high,
    values: Array.from({ length: Math.round((high - low) / step) + 1 }, (_, i) => low + i * step),
  };
}

/** "18,500" in full, "20k" from ten thousand: what an axis has room for. */
export function axisNumber(value: number): string {
  if (Math.abs(value) < 10_000)
    return new Intl.NumberFormat(locale(), { maximumFractionDigits: 2 }).format(value);
  return `${new Intl.NumberFormat(locale(), { maximumFractionDigits: 1 }).format(value / 1000)}k`;
}

/** Characters of the 11 px axis type in pixels, a little wide on purpose. */
export const textWidth = (text: string) => text.length * 6.4;

export interface XTick {
  at: number;
  label: string;
}

/**
 * The labels under a chart that fit without touching: the last one always, then every n-th back
 * from it, so that the running week keeps its name.
 */
export function fittingTicks(ticks: readonly XTick[], width: number): XTick[] {
  const widest = Math.max(0, ...ticks.map((tick) => textWidth(tick.label))) + 14;
  for (let every = 1; every <= ticks.length; every++) {
    const kept = ticks.filter((_, index) => (ticks.length - 1 - index) % every === 0);
    const isFree = kept.every((tick, index) => {
      const next = kept[index + 1];
      return next === undefined || (next.at - tick.at) * width >= widest;
    });
    if (isFree) return kept;
  }
  return ticks.slice(-1);
}

/** Where moments lie between the first and the last, 0 to 1; a single one in the middle. */
export function timePositions(times: readonly number[]): number[] {
  const first = times[0] ?? 0;
  const span = (times[times.length - 1] ?? 0) - first;
  return times.map((time) => (span === 0 ? 0.5 : (time - first) / span));
}

/** Where the middles of `count` equal columns lie, 0 to 1. */
export const bandPositions = (count: number): number[] =>
  Array.from({ length: count }, (_, index) => (index + 0.5) / count);

/** The index of the position nearest to `at`. */
export function nearestIndex(positions: readonly number[], at: number): number {
  let best = 0;
  positions.forEach((position, index) => {
    if (Math.abs(position - at) < Math.abs((positions[best] ?? 0) - at)) best = index;
  });
  return best;
}

/** The point the arrows, Home and End lead to; `undefined` for a key that is not the chart's. */
export function stepPoint(key: string, now: number | null, count: number): number | undefined {
  if (count === 0) return undefined;
  const last = count - 1;
  if (key === 'Home') return 0;
  if (key === 'End') return last;
  if (key === 'ArrowLeft') return Math.max(0, (now ?? count) - 1);
  if (key === 'ArrowRight') return Math.min(last, (now ?? -1) + 1);
  return undefined;
}
