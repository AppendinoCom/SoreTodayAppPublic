import type { LiveExercise, LiveSet, SetValues } from '../../api/types';
import { fromMeters } from '../../cardio/amounts';
import type { PlannedSet } from '../../editor/model';
import { formatClock, formatNumber } from '../../lib/format';
import type { DistanceUnit, SuggestedWeightStep, WeightUnit } from '../../prefs/appPrefs';
import { displayedWeight } from '../../prefs/appPrefs';
import { effortText, type EffortShown } from '../../prefs/effort';
import { samePlace } from '../types';
import { planText } from '../../text/planTexts';
import { t } from '../../text/text';

/** How the sets of a workout in progress read, in the app's words (`workout_text.dart`). */

/** The units the lifter reads and types in. */
export interface SetUnits {
  weight: WeightUnit;
  distance: DistanceUnit;
  effort: EffortShown;
  weightStep: SuggestedWeightStep;
}

const TAG: Record<string, (number: number, only: boolean) => string> = {
  warmup: (number) => `W${number}`,
  working: (number) => String(number),
  drop: (number) => `D${number}`,
  partial: (number, only) => (only ? 'LP' : `LP${number}`),
  hold: (number, only) => (only ? 'SH' : `SH${number}`),
  myoRep: (number) => `M${number}`,
};

/** Which of its kind the set is, as it stands now: one taken out leaves no gap in the numbers. */
const numberOf = (line: LiveSet, lines: readonly LiveSet[]) =>
  lines.filter((other) => other.type === line.type).findIndex((other) => samePlace(other, line)) +
  1;

/** The short name of a set on its row: `W1`, `1`, `D1`, `LP`, `+1`. */
export function setTag(line: LiveSet, lines: readonly LiveSet[]): string {
  const only = lines.filter((other) => other.type === line.type).length < 2;
  const number = numberOf(line, lines);
  return TAG[line.type]?.(number, only) ?? `+${number}`;
}

const NAME: Record<string, string> = {
  warmup: t('Warm-up set'),
  working: t('Set'),
  drop: t('Drop set'),
  partial: t('Partials'),
  hold: t('Hold'),
  myoRep: t('Myo-rep set'),
};

/** What a screen reader calls the set. */
export const setName = (line: LiveSet, lines: readonly LiveSet[]): string =>
  `${NAME[line.type] ?? t('Extra set')} ${numberOf(line, lines)}`;

/** A number as a field shows it: no grouping, at most two decimals. */
export const plain = (value: number): string => String(Math.round(value * 100) / 100);

/** The same number where it is only read, as the language of the page writes it. */
const shownNumber = (value: number): string => formatNumber(value, 2);

const secondsText = (seconds: string | number): string => t('{seconds} s', { seconds });

/** Imported plans say `N/A` where a set has no rep target, as on a timed hang. */
function repsLabel(reps: unknown): string | null {
  const text = typeof reps === 'string' || typeof reps === 'number' ? String(reps).trim() : '';
  return text === '' || text.toLowerCase() === 'n/a' ? null : planText(text);
}

const distanceText = (meters: number, unit: DistanceUnit): string =>
  `${shownNumber(fromMeters(meters, unit))} ${unit}`;

/** What the plan asks of a set: `6-8 · RIR 0`, `30 s`, `20:00 · 5 km`. */
export function targetText(line: Pick<LiveSet, 'planned'>, units: SetUnits): string {
  const set = line.planned as PlannedSet | null;
  if (set === null) return '';
  const reps = repsLabel(set.reps);
  return [
    reps,
    reps === null && set.holdSeconds ? secondsText(set.holdSeconds) : null,
    set.seconds ? formatClock(set.seconds) : null,
    set.meters ? distanceText(set.meters, units.distance) : null,
    typeof set.rir === 'number' && units.effort ? effortText(set.rir, units.effort) : null,
    set.intensity ?? null,
  ]
    .filter(Boolean)
    .join(' · ');
}

const ROM: Record<string, string> = {
  'partial-stretched': t('partials in the stretch'),
  'partial-shortened': t('partials in the squeeze'),
  full: t('full range'),
};
const POSITION: Record<string, string> = {
  stretched: t('stretched'),
  shortened: t('contracted'),
  contracted: t('contracted'),
};
const words = (tag: string): string => tag.replaceAll(/[-_]/g, ' ');

/** The rest of what the plan says of a set: `-25% weight · 30 s hold, stretched · tempo 3110`. */
export function detailText(line: Pick<LiveSet, 'planned'>): string {
  const set = line.planned as PlannedSet | null;
  if (set === null) return '';
  const { holdPosition: position } = set;
  return [
    set.weightChange ? t('{change} weight', { change: set.weightChange }) : null,
    set.rom ? (ROM[set.rom] ?? words(set.rom)) : null,
    set.holdSeconds
      ? [
          // Where the hold is the target itself, how long it is stands above already.
          repsLabel(set.reps) !== null && t('{seconds} s hold', { seconds: set.holdSeconds }),
          position && (POSITION[position] ?? words(position)),
        ]
          .filter(Boolean)
          .join(', ')
      : null,
    set.tempo ? t('tempo {tempo}', { tempo: set.tempo }) : null,
    set.positionChange ?? null,
  ]
    .filter(Boolean)
    .join(' · ');
}

function loadText(values: SetValues, bodyweight: boolean, unit: WeightUnit): string | null {
  const { weight, weight_text, reps } = values;
  if (weight_text !== null) return weight_text;
  const shown = weight === null ? null : shownNumber(displayedWeight(weight, unit));
  if (bodyweight && reps !== null)
    return weight !== null && weight > 0 ? t('BW +{load}', { load: shown }) : t('BW');
  return shown;
}

/** What was done in a set: `82.5 × 8`, `red band × 12`, `45 s`, `25:30 · 5.2 km`, `BW +10 × 8`. */
export function doneText(
  values: SetValues,
  exercise: Pick<LiveExercise, 'input_mode' | 'bodyweight'>,
  units: SetUnits,
): string {
  const { weight, reps, seconds, meters } = values;
  if (exercise.input_mode === 'time')
    return weight === null ? '' : secondsText(shownNumber(weight));
  if (exercise.input_mode === 'distance')
    return [
      seconds === null ? null : formatClock(seconds),
      meters === null ? null : distanceText(meters, units.distance),
    ]
      .filter(Boolean)
      .join(' · ');
  const load = loadText(values, exercise.bodyweight, units.weight);
  const work = [load, reps].filter((part) => part !== null).join(' × ');
  return [work, seconds === null ? null : secondsText(seconds)].filter(Boolean).join(' · ');
}

/** A rest as the plan names it: `45 s`, `2 min`, `1:30`. */
export function restText(seconds: number): string {
  if (seconds < 60) return secondsText(seconds);
  return seconds % 60 === 0 ? t('{minutes} min', { minutes: seconds / 60 }) : formatClock(seconds);
}
