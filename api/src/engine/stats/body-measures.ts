import { byDay } from './body-weight.js';
import { isWithin, type DaySpan } from './period.js';

/** Body measurements over time: each kind its own series. */

export interface MeasureEntry {
  id: string;
  day: string;
  kind: string;
  value: number;
}

export interface MeasurePoint {
  day: string;
  value: number;
}

export interface MeasureChange {
  change: number;
  since: string;
}

export interface MeasureSeries {
  kind: string;
  latest: MeasurePoint;
  /** Since the measurement before (the app's `latestChange`); null for the first one. */
  sincePrevious: MeasureChange | null;
  /** Since the very first one. */
  sinceStart: MeasureChange | null;
  /** Over the span: since the last one before it, else the first one in it. */
  overPeriod: MeasureChange | null;
  lowest: MeasurePoint;
  highest: MeasurePoint;
  /** Every measurement, oldest first. */
  points: (MeasurePoint & { id: string })[];
}

const pointOf = ({ day, value }: MeasureEntry): MeasurePoint => ({ day, value });

const changeSince = (latest: MeasureEntry, then: MeasureEntry | undefined): MeasureChange | null =>
  then === undefined || then.id === latest.id
    ? null
    : { change: latest.value - then.value, since: then.day };

/** The series of one kind; null without any measurement. */
export function measureSeries(
  entries: readonly MeasureEntry[],
  span: DaySpan,
): MeasureSeries | null {
  const own = byDay(entries);
  const latest = own.at(-1);
  if (latest === undefined) return null;
  const from = own.filter((entry) => entry.day < span.from).at(-1);
  const isRecent = isWithin(latest.day, span);
  const pick = (isBetter: (a: number, b: number) => boolean) =>
    pointOf(own.reduce((best, entry) => (isBetter(entry.value, best.value) ? entry : best)));
  return {
    kind: latest.kind,
    latest: pointOf(latest),
    sincePrevious: changeSince(latest, own.at(-2)),
    sinceStart: changeSince(latest, own[0]),
    overPeriod: isRecent
      ? changeSince(latest, from ?? own.find((entry) => isWithin(entry.day, span)))
      : null,
    lowest: pick((a, b) => a < b),
    highest: pick((a, b) => a > b),
    points: own.map(({ id, day, value }) => ({ id, day, value })),
  };
}

export interface CompositionPoint {
  day: string;
  kilograms: number;
  bodyFat: number;
  /** Weight times body fat, and the rest. */
  fatMass: number;
  leanMass: number;
}

/** Fat and lean mass on the days that have both a weight and a body fat (the app's rule). */
export function compositionPoints(
  weights: readonly { day: string; kilograms: number }[],
  bodyFat: readonly MeasurePoint[],
): CompositionPoint[] {
  const weightOn = new Map(weights.map(({ day, kilograms }) => [day, kilograms]));
  return byDay(bodyFat).flatMap(({ day, value }) => {
    const kilograms = weightOn.get(day);
    if (kilograms === undefined) return [];
    const fatMass = (kilograms * value) / 100;
    return [{ day, kilograms, bodyFat: value, fatMass, leanMass: kilograms - fatMass }];
  });
}
