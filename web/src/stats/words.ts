import type { MuscleRow, RecordKind } from '../api/types';
import { muscleWord } from '../catalog/shownWords';
import { formatClock, formatNumber } from '../lib/format';
import type { DistanceUnit, EffortScale, WeightUnit } from '../prefs/appPrefs';
import { formatWeightOf } from '../prefs/appPrefs';
import type { StatusTone } from '../ui/Status';
import { countOfReps } from '../text/counts';
import { language, t, tc } from '../text/text';

/** How the numbers of the statistics read, as the app writes them. */

export interface Units {
  weight: WeightUnit;
  distance: DistanceUnit;
  /** The scale effort is told on; RIR when left out. */
  effort?: EffortScale;
}

const METERS_PER_MILE = 1609.344;
const metersPer = (unit: DistanceUnit) => (unit === 'mi' ? METERS_PER_MILE : 1000);

/** "5.42 km"; under a kilometre in metres, as the app writes the parts of a session. */
export function distanceText(meters: number, unit: DistanceUnit, digits = 2): string {
  if (unit === 'km' && meters < 1000) return `${Math.round(meters)} m`;
  return `${formatNumber(meters / metersPer(unit), digits)} ${unit}`;
}

export type PaceStyle = 'perDistance' | 'per500m' | 'per100m' | 'speed' | 'none';

/** A pace of `secondsPerKm` as the activity tells it: per kilometre, per 500 m, or as a speed. */
export function paceText(
  secondsPerKm: number,
  unit: DistanceUnit,
  style: PaceStyle = 'perDistance',
): string {
  if (style === 'per500m') return `${formatClock(secondsPerKm / 2)} /500 m`;
  if (style === 'per100m') return `${formatClock(secondsPerKm / 10)} /100 m`;
  if (style === 'speed')
    return `${formatNumber((3600 / secondsPerKm) * (1000 / metersPer(unit)), 1)} ${unit}/h`;
  return `${formatClock((secondsPerKm * metersPer(unit)) / 1000)} /${unit}`;
}

/** The same pace as a plain number for an axis, and what the axis counts. */
export function paceAxis(style: PaceStyle, unit: DistanceUnit) {
  const isSpeed = style === 'speed';
  const share = { per500m: 0.5, per100m: 0.1 }[style as 'per500m' | 'per100m'];
  return {
    isSpeed,
    /** On the axis, from seconds per kilometre. */
    value: (secondsPerKm: number) =>
      isSpeed
        ? (3600 / secondsPerKm) * (1000 / metersPer(unit))
        : secondsPerKm * (share ?? metersPer(unit) / 1000),
    unit: isSpeed
      ? `${unit}/h`
      : share === undefined
        ? `/${unit}`
        : style === 'per500m'
          ? '/500 m'
          : '/100 m',
  };
}

/** "14 h 05 min": sums of time. */
export function hoursText(seconds: number): string {
  const minutes = Math.round(seconds / 60);
  if (minutes < 60) return t('{minutes} min', { minutes });
  const rest = minutes % 60;
  const hours = formatNumber(Math.floor(minutes / 60), 0);
  return rest === 0
    ? t('{hours} h', { hours })
    : t('{hours} h {minutes} min', { hours, minutes: String(rest).padStart(2, '0') });
}

const signed = (value: number, text: string) =>
  value === 0 ? text : `${value > 0 ? '+' : '\u2212'}${text}`;

/** "+4%", "−3%", "±0%": a share as the app writes a change. */
export function percentChange(change: number): string {
  const percent = Math.round(change * 100);
  return `${percent > 0 ? '+' : percent < 0 ? '\u2212' : '±'}${Math.abs(percent)}%`;
}

/** "+3" or "−1.5": an amount against the one before. */
export function amountChange(change: number, digits = 1): string {
  const factor = 10 ** digits;
  const rounded = Math.round(change * factor) / factor;
  return signed(rounded, formatNumber(Math.abs(rounded), digits));
}

/** How much more `now` is than `before`, as a share; null when there was nothing to compare. */
export const shareChange = (now: number, before: number | null | undefined): number | null =>
  before === null || before === undefined || before === 0 ? null : now / before - 1;

export const RECORD_KINDS: readonly { kind: RecordKind; label: string }[] = [
  { kind: 'weight', label: t('Heaviest') },
  { kind: 'oneRepMax', label: t('Est. 1RM') },
  { kind: 'reps', label: t('Most reps') },
  { kind: 'volume', label: t('Best volume') },
  { kind: 'distance', label: t('Farthest') },
  { kind: 'duration', label: t('Longest time') },
  { kind: 'pace', label: t('Best pace') },
];

export const recordLabel = (kind: RecordKind): string =>
  RECORD_KINDS.find((entry) => entry.kind === kind)?.label ?? kind;

/** The kind inside a sentence: "heaviest", "est. 1RM". */
export const recordPhrase = (kind: RecordKind): string => {
  const label = recordLabel(kind);
  // Not all of it: "1RM" keeps its capitals. German nouns keep theirs too.
  if (language() === 'de') return label;
  return label.charAt(0).toLowerCase() + label.slice(1);
};

/** The value of a record in the lifter's units. */
export function recordValue(kind: RecordKind, value: number, units: Units): string {
  switch (kind) {
    case 'weight':
    case 'oneRepMax':
      return formatWeightOf(value, units.weight);
    case 'volume':
      return formatWeightOf(value, units.weight, 0);
    case 'reps':
      return countOfReps(Math.round(value));
    case 'distance':
      return distanceText(value, units.distance);
    case 'duration':
      return formatClock(value);
    case 'pace':
      return paceText(value, units.distance);
  }
}

/** The vocabulary writes "Mid Back"; the app shows "Mid back". Never compared: only shown. */
export const muscleName = (muscle: string): string => muscleWord(muscle);

export const REGION_NAMES: Record<MuscleRow['region'], string> = {
  chest: t('Chest'),
  back: tc('body', 'Back'),
  shoulders: t('Shoulders'),
  arms: t('Arms'),
  core: t('Core'),
  legs: t('Legs'),
};

type MuscleStatus = NonNullable<MuscleRow['progress']>['status'];

export const MUSCLE_STATUS: Record<MuscleStatus, { label: string; tone: StatusTone }> = {
  progressing: { label: t('Progressing'), tone: 'ok' },
  holding: { label: t('Holding'), tone: 'bl' },
  stagnating: { label: t('Stagnating'), tone: 'warn' },
  declining: { label: t('Declining'), tone: 'bad' },
  notEnoughData: { label: t('Not enough data'), tone: 'quiet' },
};

/** "today", "yesterday", "12 days ago". */
export function daysAgo(days: number | null): string {
  if (days === null) return t('Never');
  if (days <= 0) return t('Today');
  return days === 1
    ? t('Yesterday')
    : t('{count, plural, one{{count} day ago} other{{count} days ago}}', { count: days });
}

/** How long until fresh, in days and hours, rounded up to the hour as the phone does: "Fresh in 1 d 4 h". */
function freshIn(milliseconds: number): string {
  const minutes = Math.floor(milliseconds / 60_000);
  if (minutes < 60) return t('Fresh in under 1 h');
  const hours = Math.ceil(minutes / 60);
  const days = Math.floor(hours / 24);
  const rest = hours % 24;
  if (days === 0) return t('Fresh in {hours} h', { hours: rest });
  return rest === 0
    ? t('Fresh in {days} d', { days })
    : t('Fresh in {days} d {hours} h', { days, hours: rest });
}

/** Whether a muscle is ready, and in how long it will be, from its recovery at `now`. */
export function recoveryText(
  recovery: MuscleRow['recovery'],
  now: Date = new Date(),
): { label: string; tone: StatusTone } {
  const left = recovery.ready_at === null ? 0 : Date.parse(recovery.ready_at) - now.getTime();
  if (left <= 0) return { label: t('Fresh'), tone: 'ok' };
  return { label: freshIn(left), tone: recovery.is_ready ? 'bl' : 'warn' };
}
