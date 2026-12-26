import type { StatsPeriod, TrainingBucket, TrainingTotals } from '../api/types';
import { formatNumber, minutesLabel } from '../lib/format';
import { formatWeightOf, type WeightUnit } from '../prefs/appPrefs';
import type { BarPoint, BarSeriesInfo } from '../ui/charts/BarChart';
import { bucketPoints, type OpensOf } from './opens';
import { isComparable } from './period';
import { hoursText, percentChange, shareChange } from './words';
import { countOfRecords, countOfWorkouts } from '../text/counts';
import { t } from '../text/text';

/** The figures of the training over a period and their charts per week or month. */

export const METRICS = [
  'workouts',
  'seconds',
  'sets',
  'volume',
  'records',
  'adherence',
  'median_seconds',
] as const;
export type Metric = (typeof METRICS)[number];

interface MetricInfo {
  label: string;
  /** The value of a figure; null when there is none to show. */
  figure: (totals: TrainingTotals, unit: WeightUnit) => string | null;
  /** The parts of a bar, in the unit of the axis. */
  bars: (totals: TrainingTotals, unit: WeightUnit) => number[];
  format: (value: number, unit: WeightUnit) => string;
  axisUnit?: (unit: WeightUnit) => string;
  isCount?: boolean;
  series: readonly BarSeriesInfo[];
}

const one = (name: string): readonly BarSeriesInfo[] => [{ name, color: 'var(--ac)' }];
const missed = ({ planned, done, skipped }: TrainingTotals) =>
  Math.max(0, planned - done - skipped);

const HOUR = 3600;
/** The minutes of a sum of ten hours and more say nothing. */
const roughly = (seconds: number) =>
  seconds < 10 * HOUR ? seconds : Math.round(seconds / HOUR) * HOUR;

export const METRIC: Record<Metric, MetricInfo> = {
  workouts: {
    label: t('Workouts'),
    figure: (totals) => formatNumber(totals.workouts, 0),
    bars: (totals) => [totals.workouts],
    format: countOfWorkouts,
    isCount: true,
    series: one(t('Workouts')),
  },
  seconds: {
    label: t('Time'),
    figure: ({ seconds }) => hoursText(roughly(seconds)),
    bars: (totals) => [totals.seconds / 3600],
    format: (value) => hoursText(value * 3600),
    axisUnit: () => t('h'),
    series: one(t('Time')),
  },
  sets: {
    label: t('Sets'),
    figure: (totals) => formatNumber(totals.sets, 0),
    bars: (totals) => [totals.sets],
    format: (value) =>
      t('{count, plural, one{{count} work set} other{{count} work sets}}', { count: value }),
    isCount: true,
    series: one(t('Sets')),
  },
  volume: {
    label: t('Volume'),
    figure: (totals, unit) => formatWeightOf(totals.volume, unit, 0),
    bars: (totals, unit) => [shownWeight(totals.volume, unit)],
    format: (value, unit) => `${formatNumber(value, 0)} ${unit}`,
    axisUnit: (unit) => unit,
    series: one(t('Volume')),
  },
  records: {
    label: t('Records'),
    figure: (totals) => formatNumber(totals.records, 0),
    bars: (totals) => [totals.records],
    format: countOfRecords,
    isCount: true,
    series: one(t('Records')),
  },
  adherence: {
    label: t('Plan done'),
    figure: ({ planned, done }) =>
      planned === 0 ? null : `${Math.round((done / planned) * 100)}%`,
    bars: (totals) => [totals.done, totals.skipped, missed(totals)],
    format: (value) =>
      t('{count, plural, one{{count} session} other{{count} sessions}}', { count: value }),
    isCount: true,
    series: [
      { name: t('Done'), color: 'var(--ac)' },
      { name: t('Skipped'), color: 'var(--li)' },
      { name: t('Missed'), color: 'var(--am)' },
    ],
  },
  median_seconds: {
    label: t('Usual length'),
    figure: (totals) => minutesLabel(totals.median_seconds),
    bars: (totals) => [(totals.median_seconds ?? 0) / 60],
    format: (value) => minutesLabel(value * 60) ?? '',
    axisUnit: () => t('min'),
    series: one(t('Usual length')),
  },
};

const LB_PER_KG = 2.20462;

/** Kilograms in the unit the axis is in. */
export const shownWeight = (kilograms: number, unit: WeightUnit): number =>
  unit === 'kg' ? kilograms : kilograms * LB_PER_KG;

/** The number behind a metric, for its change against the period before. */
function amountOf(metric: Metric, totals: TrainingTotals): number | null {
  if (metric === 'adherence') return totals.planned === 0 ? null : totals.done / totals.planned;
  return totals[metric];
}

/**
 * Under a figure: how it changed against a whole period before, or plainly what it was when the
 * log covers only a part of that one.
 */
export function comparison(
  metric: Metric,
  now: TrainingTotals,
  before: TrainingTotals | null,
  period: StatsPeriod,
  unit: WeightUnit,
): { text: string; change: number | null } | null {
  if (before === null) return null;
  if (metric === 'adherence' && now.planned > 0)
    return {
      text: t('{done} of {planned} sessions', { done: now.done, planned: now.planned }),
      change: null,
    };
  const was = METRIC[metric].figure(before, unit);
  if (was === null) return null;
  const change = shareChange(amountOf(metric, now) ?? 0, amountOf(metric, before));
  if (!isComparable(period) || change === null)
    return { text: t('before {value}', { value: was }), change: null };
  return {
    text: t('{change} · before {value}', { change: percentChange(change), value: was }),
    change,
  };
}

/** The bars of a metric; the running week or month is the one that holds `today`. */
export function metricPoints(
  metric: Metric,
  series: readonly TrainingBucket[],
  unit: WeightUnit,
  today: string,
  opens?: OpensOf,
): BarPoint[] {
  return bucketPoints(
    series,
    today,
    (bucket) => METRIC[metric].bars(bucket, unit),
    (bucket, isMonth) => (bucket.workouts > 0 ? opens?.history(bucket, isMonth) : undefined),
  );
}
