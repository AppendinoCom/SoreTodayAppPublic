import type { MeasureSeries } from '../api/types';
import { formatNumber } from '../lib/format';
import type { WeightUnit } from '../prefs/appPrefs';
import { t } from '../text/text';

/** How the app names, orders and writes the body measurements. */

export type MeasureKind = MeasureSeries['kind'];

const NAMES: readonly { kind: MeasureKind; name: string }[] = [
  { kind: 'body_fat', name: t('Body fat') },
  { kind: 'neck', name: t('Neck') },
  { kind: 'shoulders', name: t('Shoulders') },
  { kind: 'chest', name: t('Chest') },
  { kind: 'waist', name: t('Waist') },
  { kind: 'hips', name: t('Hips') },
  { kind: 'biceps_left', name: t('Left biceps') },
  { kind: 'biceps_right', name: t('Right biceps') },
  { kind: 'forearm_left', name: t('Left forearm') },
  { kind: 'forearm_right', name: t('Right forearm') },
  { kind: 'thigh_left', name: t('Left thigh') },
  { kind: 'thigh_right', name: t('Right thigh') },
  { kind: 'calf_left', name: t('Left calf') },
  { kind: 'calf_right', name: t('Right calf') },
];

/** Both sides of a limb together. */
const LIMBS: Readonly<Record<string, string>> = {
  biceps: t('Biceps'),
  forearm: t('Forearm'),
  thigh: t('Thigh'),
  calf: t('Calf'),
};

export const MEASURE_KINDS: readonly MeasureKind[] = NAMES.map(({ kind }) => kind);

export const measureName = (kind: string): string =>
  NAMES.find((entry) => entry.kind === kind)?.name ?? kind;

const CM_PER_INCH = 2.54;
const isLength = (kind: MeasureKind) => kind !== 'body_fat';

/** Lengths follow the weight unit, as in the app: centimetres with kilograms, inches with pounds. */
export const measureUnit = (kind: MeasureKind, unit: WeightUnit): string =>
  !isLength(kind) ? '%' : unit === 'kg' ? 'cm' : 'in';

/** A stored value in the unit it is shown in. */
export const shownMeasure = (kind: MeasureKind, value: number, unit: WeightUnit): number =>
  isLength(kind) && unit === 'lb' ? value / CM_PER_INCH : value;

/** A typed value as it is stored: centimetres or percent. */
export const storedMeasure = (kind: MeasureKind, typed: number, unit: WeightUnit): number =>
  isLength(kind) && unit === 'lb' ? Math.round(typed * CM_PER_INCH * 100) / 100 : typed;

export const measureText = (kind: MeasureKind, value: number, unit: WeightUnit): string =>
  `${formatNumber(shownMeasure(kind, value, unit))} ${measureUnit(kind, unit)}`;

/** "+0.5 cm", "−1 %", "±0 in". */
export function measureChange(kind: MeasureKind, change: number, unit: WeightUnit): string {
  const shown = Math.round(shownMeasure(kind, change, unit) * 10) / 10;
  const sign = shown > 0 ? '+' : shown < 0 ? '\u2212' : '±';
  return `${sign}${formatNumber(Math.abs(shown))} ${measureUnit(kind, unit)}`;
}

/** Whether a typed value can be one: over zero, and a share of the body under all of it. */
export const isSensible = (kind: MeasureKind, typed: string): boolean =>
  typed.trim() !== '' && Number(typed) > 0 && Number(typed) < (isLength(kind) ? 1000 : 100);

export interface MeasureGroup {
  key: string;
  title: string;
  series: MeasureSeries[];
}

/** The charts side by side: each measurement one, the two sides of a limb together. */
export function measureGroups(series: readonly MeasureSeries[]): MeasureGroup[] {
  const groups = new Map<string, MeasureGroup>();
  for (const { kind } of NAMES) {
    const own = series.find((entry) => entry.kind === kind);
    if (!own) continue;
    const key = kind.replace(/_(left|right)$/, '');
    const title = LIMBS[key] ?? measureName(kind);
    const known = groups.get(key);
    if (known) known.series.push(own);
    else groups.set(key, { key, title, series: [own] });
  }
  return [...groups.values()];
}

export interface MeasuredDay {
  day: string;
  /** One for each series; null where it was not measured. */
  values: (number | null)[];
}

/** The days any of the series was measured, since `from`, oldest first. */
export function measuredDays(series: readonly MeasureSeries[], from: string): MeasuredDay[] {
  const days = [
    ...new Set(series.flatMap((entry) => entry.points.map((point) => point.day))),
  ].filter((day) => day >= from);
  return days.sort().map((day) => ({
    day,
    values: series.map((entry) => entry.points.find((point) => point.day === day)?.value ?? null),
  }));
}

export const measurePath = (kind: MeasureKind) => `/body?view=measurements&measure=${kind}`;
