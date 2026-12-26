import type { LiveExercise, LiveSet, SetValues } from '../../api/types';
import { fromMeters, parseDistance, parseTime, toMeters } from '../../cardio/amounts';
import type { PlannedSet } from '../../editor/model';
import { formatClock } from '../../lib/format';
import { displayedWeight, fromDisplayedWeight } from '../../prefs/appPrefs';
import { asksForEffort, effortName, showEffort, storeEffort } from '../../prefs/effort';
import type { TypedSet } from '../outbox/typedSets';
import { isExtension, isWarmup, samePlace } from '../types';
import { hasPlannedLoad } from './setPercent';
import { plain, type SetUnits } from './setText';
import { t, tc } from '../../text/text';

/**
 * The fields of a set and what they stand for, by the app's rules (`set_row.dart`): an empty field
 * shows what a tick would log, a typed one wins over it.
 */

export type FieldKind = 'decimal' | 'whole' | 'text' | 'clock' | 'choice';

export interface SetField {
  id: keyof TypedSet;
  head: string;
  kind: FieldKind;
}

type Exercise = Pick<
  LiveExercise,
  'exercise_id' | 'input_mode' | 'bodyweight' | 'slot' | 'lines' | 'percent_load'
>;

/** Effort is asked for on every set but a warm-up, once the plan aims for it on any of them. */
export function asksEffort(exercise: Exercise, line: LiveSet, units: SetUnits): boolean {
  if (units.effort === null || isWarmup(line)) return false;
  const planned = exercise.lines.flatMap((each) =>
    each.type === 'working' && each.planned ? [each.planned as PlannedSet] : [],
  );
  return asksForEffort(planned);
}

/** The columns of an exercise, by how it is logged. */
export function fieldsOf(exercise: Exercise, units: SetUnits): SetField[] {
  const mode = exercise.input_mode;
  const effort: SetField[] =
    units.effort !== null && exercise.lines.some((line) => asksEffort(exercise, line, units))
      ? [{ id: 'effort', head: effortName(units.effort), kind: 'decimal' }]
      : [];
  if (mode === 'distance')
    return [
      { id: 'time', head: t('Time'), kind: 'clock' },
      { id: 'distance', head: units.distance, kind: 'decimal' },
      ...effort,
    ];
  if (mode === 'time') return [{ id: 'load', head: t('Sec'), kind: 'decimal' }, ...effort];
  const reps: SetField = { id: 'count', head: t('Reps'), kind: 'whole' };
  if (mode === 'text')
    return [{ id: 'load', head: tc('weight', 'Load'), kind: 'text' }, reps, ...effort];
  if (mode === 'choice')
    return [{ id: 'load', head: tc('weight', 'Load'), kind: 'choice' }, reps, ...effort];
  const head = exercise.bodyweight ? `+${units.weight}` : units.weight;
  return [{ id: 'load', head, kind: 'decimal' }, reps, ...effort];
}

const byText = (exercise: Exercise): boolean =>
  exercise.input_mode === 'text' || exercise.input_mode === 'choice';

const text = (value: number | null | undefined): string => (value == null ? '' : plain(value));

/**
 * The fields in three columns for a computer: load, count and effort stand under each other down
 * the whole workout, whatever an exercise is logged with.
 */
export function columnsOf(exercise: Exercise, units: SetUnits): (SetField | null)[] {
  const fields = fieldsOf(exercise, units);
  const work = fields.filter((field) => field.id !== 'effort');
  const effort = fields.find((field) => field.id === 'effort') ?? null;
  return [work[0] ?? null, work[1] ?? null, effort];
}

/** Values as the fields show them. */
export function shownValues(
  values: SetValues,
  line: Pick<LiveSet, 'type'>,
  exercise: Exercise,
  units: SetUnits,
): Required<TypedSet> {
  const { weight, weight_text, reps, seconds, meters, rir } = values;
  const inWeight = exercise.input_mode !== 'time' && weight !== null;
  return {
    load: weight_text ?? text(inWeight ? displayedWeight(weight, units.weight) : weight),
    count: text(line.type === 'hold' ? seconds : reps),
    time: seconds === null ? '' : formatClock(seconds),
    distance: meters === null ? '' : text(fromMeters(meters, units.distance)),
    effort: rir === null || units.effort === null ? '' : text(showEffort(rir, units.effort)),
  };
}

const CHANGE = /^([+-]?)\s*(\d+(?:[.,]\d+)?)\s*(%|kg|lbs?)?$/;

/** A load after a planned change such as `-25%`, `+10%`, `-5 lbs` or `-5`; unreadable, it stays. */
export function changedWeight(base: number, change: unknown): number {
  const match = typeof change === 'string' ? CHANGE.exec(change.trim()) : null;
  if (!match) return base;
  const amount = Number(match[2]!.replace(',', '.')) * (match[1] === '-' ? -1 : 1);
  if (match[3] === '%') return Math.max(0, base * (1 + amount / 100));
  return Math.max(
    0,
    base + (match[3]?.startsWith('lb') ? fromDisplayedWeight(amount, 'lb') : amount),
  );
}

/**
 * The load a set extension starts from: that of the set before it in this workout, with every
 * planned change since applied. Null for other sets, for one whose load the plan gives, and while
 * no set before it has a weight.
 */
export function carriedWeight(exercise: Exercise, line: LiveSet): number | null {
  if (!isExtension(line) || hasPlannedLoad(exercise, line)) return null;
  let weight: number | null = null;
  for (const other of exercise.lines) {
    if (isWarmup(other)) continue;
    const isTarget = samePlace(other, line);
    const logged = other.logged?.weight ?? null;
    if (!isTarget && logged !== null) weight = logged;
    else if (isExtension(other) && weight !== null)
      weight = changedWeight(weight, other.planned?.weightChange);
    if (isTarget) return weight;
  }
  return null;
}

/** The step suggestions go by: the lifter's own, else half the usual step of the unit. */
const STEPS = {
  kg: { usual: 1.25, fine: 0.5, whole: 1, coarse: 2.5 },
  lb: { usual: 2.5, fine: 1, whole: 2.5, coarse: 5 },
} as const;

/** A weight as typed, to the gram, as the app stores it. */
export const kilograms = (shown: number, unit: SetUnits['weight']): number =>
  Math.round(fromDisplayedWeight(shown, unit) * 1000) / 1000;

/** The carried load rounded to the lifter's step. */
function carriedLoad(exercise: Exercise, line: LiveSet, units: SetUnits): number | null {
  const carried = exercise.input_mode === 'numeric' ? carriedWeight(exercise, line) : null;
  if (carried === null) return null;
  const step = STEPS[units.weight][units.weightStep];
  return kilograms(Math.round(displayedWeight(carried, units.weight) / step) * step, units.weight);
}

const NOTHING: SetValues = {
  ...{ weight: null, weight_text: null, reps: null },
  ...{ seconds: null, meters: null, rir: null },
};

/**
 * What a tick logs where nothing is typed: what the tip of the set comes to, else a carried load
 * and the planned hold, else last time.
 */
export function suggestedValues(
  exercise: Exercise,
  line: LiveSet,
  units: SetUnits,
): SetValues | null {
  if (line.tip) return line.tip.values;
  const weight = carriedLoad(exercise, line, units);
  const hold = line.type === 'hold' ? line.planned?.holdSeconds : undefined;
  if (weight === null && typeof hold !== 'number') return line.suggested;
  return {
    ...NOTHING,
    ...line.suggested,
    ...(weight !== null && { weight, weight_text: null }),
    ...(typeof hold === 'number' && { seconds: hold }),
    rir: null,
  };
}

/**
 * What the empty fields of a set show: what a tick would log, and that bodyweight alone is a load.
 * The effort stays empty, a tick never logs one nobody typed.
 */
export function hintsOf(exercise: Exercise, line: LiveSet, units: SetUnits): TypedSet {
  const suggested = suggestedValues(exercise, line, units);
  const shown: TypedSet = suggested ? shownValues(suggested, line, exercise, units) : {};
  const isWeighed = exercise.input_mode === 'numeric' && exercise.bodyweight;
  const load = shown.load || (isWeighed ? t('BW') : '');
  // A hold is counted in seconds in the column of the reps.
  const count =
    shown.count && line.type === 'hold' ? t('{seconds} s', { seconds: shown.count }) : shown.count;
  return { ...shown, load, effort: '', ...(count && { count }) };
}

const numberOf = (typed: string): number | null => {
  const trimmed = typed.trim().replace(',', '.');
  const value = Number(trimmed);
  return trimmed === '' || !Number.isFinite(value) || value < 0 ? null : value;
};
const wholeOf = (typed: string): number | null => {
  const value = numberOf(typed);
  return value === null ? null : Math.round(value);
};

const isTyped = (typed: string | undefined): typed is string =>
  typed !== undefined && typed.trim() !== '';

/** Whether a set has anything to log; effort alone is no set. */
export const isEmptySet = (values: SetValues): boolean =>
  values.weight === null &&
  values.weight_text === null &&
  values.reps === null &&
  values.seconds === null &&
  values.meters === null;

interface EntrySource {
  exercise: Exercise;
  line: LiveSet;
  units: SetUnits;
  /** What stands in a field nobody typed into. */
  base: SetValues | null;
}

type Load = Pick<SetValues, 'weight' | 'weight_text'>;

function loadOf(typed: TypedSet, { exercise, base, units }: EntrySource): Load {
  if (!isTyped(typed.load))
    return typed.load === undefined
      ? { weight: base?.weight ?? null, weight_text: base?.weight_text ?? null }
      : { weight: null, weight_text: null };
  if (byText(exercise)) return { weight: null, weight_text: typed.load.trim() };
  const value = numberOf(typed.load);
  if (value === null || exercise.input_mode === 'time') return { weight: value, weight_text: null };
  // A weight left as it was read stays to the last decimal.
  const before = base?.weight ?? null;
  const isSame = before !== null && Number(plain(displayedWeight(before, units.weight))) === value;
  return { weight: isSame ? before : kilograms(value, units.weight), weight_text: null };
}

/** The effort as RIR; where it is not asked for, what was logged stays. */
function effortOf(typed: TypedSet, { exercise, line, units }: EntrySource): number | null {
  const before = line.logged?.rir ?? null;
  if (isWarmup(line)) return null;
  if (units.effort === null || !asksEffort(exercise, line, units)) return before;
  if (typed.effort === undefined) return before;
  const value = numberOf(typed.effort);
  return value === null ? null : Math.min(10, storeEffort(value, units.effort));
}

function valuesFrom(typed: TypedSet, source: EntrySource): SetValues {
  const { exercise, line, base, units } = source;
  const pick = (
    field: string | undefined,
    read: (value: string) => number | null,
    from: number | null | undefined,
  ) => (field === undefined ? (from ?? null) : read(field));
  if (exercise.input_mode === 'distance')
    return {
      ...{ weight: null, weight_text: null, reps: null },
      seconds: pick(typed.time, parseTime, base?.seconds),
      meters: pick(
        typed.distance,
        (value) => {
          const distance = parseDistance(value);
          return distance === null ? null : toMeters(distance, units.distance);
        },
        base?.meters,
      ),
      rir: effortOf(typed, source),
    };
  const isHold = line.type === 'hold';
  const count = pick(typed.count, wholeOf, isHold ? base?.seconds : base?.reps);
  const counted = exercise.input_mode !== 'time';
  return {
    ...loadOf(typed, source),
    reps: counted && !isHold ? count : null,
    seconds: isHold ? count : null,
    meters: null,
    rir: effortOf(typed, source),
  };
}

/** An emptied field means "as suggested" in a set not logged yet, and nothing in a logged one. */
const withoutBlanks = (typed: TypedSet): TypedSet =>
  Object.fromEntries(Object.entries(typed).filter(([, value]) => isTyped(value as string)));

/** What a tick logs: what was typed, the suggestion in the fields left empty; null for nothing. */
export function tickedValues(
  exercise: Exercise,
  line: LiveSet,
  typed: TypedSet | undefined,
  units: SetUnits,
): SetValues | null {
  const base = suggestedValues(exercise, line, units);
  const values = valuesFrom(withoutBlanks(typed ?? {}), { exercise, line, units, base });
  return isEmptySet(values) ? null : values;
}

/** Only what was typed; null when nothing that makes a set was. */
export function typedValues(
  exercise: Exercise,
  line: LiveSet,
  typed: TypedSet | undefined,
  units: SetUnits,
): SetValues | null {
  if (typed === undefined) return null;
  const values = valuesFrom(withoutBlanks(typed), { exercise, line, units, base: null });
  return isEmptySet(values) ? null : values;
}

/** A logged set after its fields were changed; null once they are all empty. */
export function editedValues(
  exercise: Exercise,
  line: LiveSet,
  typed: TypedSet,
  units: SetUnits,
): SetValues | null {
  const values = valuesFrom(typed, { exercise, line, units, base: line.logged });
  return isEmptySet(values) ? null : values;
}

const FIELDS = ['weight', 'weight_text', 'reps', 'seconds', 'meters', 'rir'] as const;
export const sameValues = (a: SetValues, b: SetValues): boolean =>
  FIELDS.every((field) => (a[field] ?? null) === (b[field] ?? null));

/** What a copy of a set starts from: its load, count, time and distance, never its effort. */
export function copiedText(
  exercise: Exercise,
  line: LiveSet,
  typed: TypedSet | undefined,
  units: SetUnits,
): TypedSet | null {
  const source = line.logged
    ? shownValues(line.logged, line, exercise, units)
    : withoutBlanks(typed ?? {});
  const kept = withoutBlanks({ ...source, effort: '' });
  return Object.keys(kept).length === 0 ? null : kept;
}
