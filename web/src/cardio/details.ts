import { formatClock, formatNumber } from '../lib/format';
import type { DistanceUnit } from '../prefs/appPrefs';
import { fromMeters } from './amounts';
import type { CardioActivity, CardioDetails } from './types';
import { t } from '../text/text';

/** What a machine or a watch shows of a session, as the lifter types and reads it. */

export type NumberMetric = CardioActivity['metrics'][number];
export type DetailKey = Exclude<
  keyof CardioDetails,
  'stroke' | 'splits' | 'splitM' | 'zones' | 'hrMax'
>;

interface MetricField {
  key: DetailKey;
  label: string;
  /** How a value reads in a line: `Level 8`, `145 bpm`. */
  text: (shown: string, value: number) => string;
  min: number;
  max: number;
  /** Takes a decimal; the others are rounded, as in the app. */
  decimal?: boolean;
}

export const METRIC_FIELDS: Record<NumberMetric, MetricField> = {
  poolLength: {
    key: 'pool',
    label: t('Pool length (m)'),
    text: (length) => t('{length} m pool', { length }),
    min: 1,
    max: 200,
  },
  laps: {
    key: 'laps',
    label: t('Lengths'),
    text: (count, laps) =>
      t('{laps, plural, one{{count} lengths} other{{count} lengths}}', { count, laps }),
    min: 0,
    max: 10_000,
  },
  elevation: {
    ...{
      key: 'elev',
      label: t('Elevation gain (m)'),
      text: (meters) => t('{meters} m up', { meters }),
    },
    ...{ min: 0, max: 20_000 },
  },
  incline: {
    ...{
      key: 'incline',
      label: t('Incline %'),
      text: (percent) => t('{percent} % incline', { percent }),
    },
    ...{ min: -10, max: 40, decimal: true },
  },
  level: {
    key: 'level',
    label: t('Level'),
    text: (level) => t('Level {level}', { level }),
    min: 0,
    max: 100,
    decimal: true,
  },
  cadence: {
    key: 'cadence',
    label: t('Cadence'),
    text: (rate) => t('{rate} rpm', { rate }),
    min: 0,
    max: 400,
  },
  strokeRate: {
    key: 'cadence',
    label: t('Stroke rate'),
    text: (rate) => t('{rate} spm', { rate }),
    min: 0,
    max: 400,
  },
  effort: {
    key: 'effort',
    label: t('Effort (1–10)'),
    text: (effort) => t('Effort {effort}/10', { effort }),
    min: 1,
    max: 10,
  },
  heartRate: {
    key: 'hr',
    label: t('Avg heart rate'),
    text: (rate) => t('{rate} bpm', { rate }),
    min: 20,
    max: 250,
  },
  calories: {
    key: 'kcal',
    label: t('Calories'),
    text: (calories) => t('{calories} kcal', { calories }),
    min: 0,
    max: 10_000,
  },
};

export const STROKES = [
  { value: '', label: t('Not set') },
  { value: 'freestyle', label: t('Freestyle') },
  { value: 'breaststroke', label: t('Breaststroke') },
  { value: 'backstroke', label: t('Backstroke') },
  { value: 'butterfly', label: t('Butterfly') },
  { value: 'mixed', label: t('Mixed') },
] as const;

/** The details as typed, by the field they are stored in. */
export type DetailsForm = Partial<Record<DetailKey | 'stroke', string>>;

/** What of an activity its details depend on. */
export type DetailFields = Pick<CardioActivity, 'metrics' | 'has_stroke'>;

export function detailsForm(
  details: Readonly<Record<string, unknown>> | null | undefined,
): DetailsForm {
  const form: DetailsForm = {};
  for (const { key } of Object.values(METRIC_FIELDS))
    if (typeof details?.[key] === 'number') form[key] = String(details[key]);
  if (typeof details?.['stroke'] === 'string') form.stroke = details['stroke'];
  return form;
}

type Details = { [K in DetailKey | 'stroke']?: CardioDetails[K] };

/** The details of a form, or which field cannot be read. Empty fields are left out. */
export function detailsOf(
  form: DetailsForm,
  { metrics, has_stroke }: DetailFields,
): { details: Details } | { error: string } {
  const details: Details = {};
  for (const metric of metrics) {
    const { key, label, min, max, decimal } = METRIC_FIELDS[metric];
    const text = form[key]?.trim() ?? '';
    if (text === '') continue;
    const typed = Number(text.replace(',', '.'));
    const value = decimal ? typed : Math.round(typed);
    if (!(value >= min && value <= max))
      return { error: t('{field} is between {min} and {max}.', { field: label, min, max }) };
    details[key] = value;
  }
  if (has_stroke && form.stroke) details.stroke = form.stroke as NonNullable<Details['stroke']>;
  return { details };
}

/** A correction of the details a set has: what was emptied is taken off it. */
export function detailsChange(details: Details, fields: DetailFields, had: DetailsForm) {
  const change: { [K in keyof Details]: Details[K] | null } = { ...details };
  const keys = [...fields.metrics.map((metric) => METRIC_FIELDS[metric].key), 'stroke' as const];
  for (const key of keys) if (had[key] && details[key] === undefined) change[key] = null;
  return change;
}

const number = (value: number): string => formatNumber(value, 1);

/** The details of a set in words, in the order the activity asks for them. */
export function detailsText(
  details: Readonly<Record<string, unknown>> | null | undefined,
  { metrics }: DetailFields,
): string[] {
  const words = metrics.flatMap((metric) => {
    const { key, text } = METRIC_FIELDS[metric];
    const value = details?.[key];
    return typeof value === 'number' ? [text(number(value), value)] : [];
  });
  const stroke = STROKES.find(({ value }) => value !== '' && value === details?.['stroke']);
  return stroke ? [...words, stroke.label] : words;
}

/** A pace as the activity is measured: `5:12 /km`, `1:58 /500 m`, `27.4 km/h`; null without one. */
export function paceText(
  secondsPerKm: number,
  style: CardioActivity['pace_style'],
  unit: DistanceUnit,
): string | null {
  if (style === 'none' || !(secondsPerKm > 0)) return null;
  if (style === 'per500m') return `${formatClock(Math.round(secondsPerKm / 2))} /500 m`;
  if (style === 'per100m') return `${formatClock(Math.round(secondsPerKm / 10))} /100 m`;
  const inUnit = fromMeters(1_000_000, unit) / 1000;
  if (style === 'speed') return `${number((inUnit * 3600) / secondsPerKm)} ${unit}/h`;
  return `${formatClock(Math.round(secondsPerKm / inUnit))} /${unit}`;
}

export const distanceText = (meters: number, unit: DistanceUnit): string =>
  `${formatNumber(fromMeters(meters, unit), 2)} ${unit}`;

/** What was done: `5.2 km · 25:00 · 4:48 /km`. */
export function doneText(
  { seconds, meters }: { seconds: number | null; meters: number | null },
  style: CardioActivity['pace_style'],
  unit: DistanceUnit,
): string[] {
  const pace = seconds && meters ? paceText((seconds / meters) * 1000, style, unit) : null;
  return [
    meters ? distanceText(meters, unit) : null,
    seconds ? formatClock(seconds) : null,
    pace,
  ].filter((part) => part !== null);
}
