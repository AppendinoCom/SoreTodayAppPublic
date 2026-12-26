import type { LoggedSet } from '../../api/types';
import { toLocalInput } from '../../lib/format';
import { displayedWeight, fromDisplayedWeight, type WeightUnit } from '../../prefs/appPrefs';
import { showEffort, storeEffort, type EffortShown } from '../../prefs/effort';

export interface SetFormState {
  type: string;
  loggedAt: string;
  /** In the lifter's unit. */
  weight: string;
  weightText: string;
  reps: string;
  seconds: string;
  meters: string;
  /** On the lifter's scale, RIR or RPE. */
  effort: string;
  rest: string;
}

/** How the lifter reads weights, and effort where it is asked for. */
export interface SetUnits {
  unit: WeightUnit;
  effort: EffortShown;
}

/** A new set; one added to a finished workout is dated within it, not today. */
export const emptySetForm = (completedAt: string | null = null): SetFormState => ({
  type: 'working',
  loggedAt: toLocalInput(completedAt ?? new Date().toISOString()),
  weight: '',
  weightText: '',
  reps: '',
  seconds: '',
  meters: '',
  effort: '',
  rest: '',
});

const text = (value: number | null | undefined) =>
  value === null || value === undefined ? '' : String(value);

export function formOfSet(set: LoggedSet, { unit, effort }: SetUnits): SetFormState {
  return {
    type: set.type,
    loggedAt: toLocalInput(set.logged_at),
    weight: set.weight === null ? '' : text(displayedWeight(set.weight, unit)),
    weightText: set.weight_text ?? '',
    reps: text(set.reps),
    seconds: text(set.seconds),
    meters: text(set.meters),
    effort: set.rir === null || effort === null ? '' : text(showEffort(set.rir, effort)),
    rest: text(set.rest_seconds_actual),
  };
}

export function numberOrNull(typed: string): number | null {
  const trimmed = typed.trim();
  return trimmed === '' ? null : Number(trimmed);
}

/** The weight in kilograms; one left as it was read stays to the last decimal. */
function weightOf(form: SetFormState, { unit }: SetUnits, before?: LoggedSet): number | null {
  const typed = numberOrNull(form.weight);
  if (typed === null) return null;
  const was = before?.weight ?? null;
  return was !== null && displayedWeight(was, unit) === typed
    ? was
    : fromDisplayedWeight(typed, unit);
}

/** The effort as RIR. A warm-up has none; where it is not asked for, what was logged stays. */
function rirOf(form: SetFormState, { effort }: SetUnits, before?: LoggedSet): number | null {
  if (form.type === 'warmup') return null;
  if (effort === null) return before?.rir ?? null;
  const typed = numberOrNull(form.effort);
  return typed === null ? null : storeEffort(typed, effort);
}

/** The set fields shared by POST (new set) and PATCH (the set `before`, changed). */
export function setFieldsOf(
  form: SetFormState,
  units: SetUnits,
  before?: LoggedSet,
): Record<string, unknown> {
  return {
    type: form.type,
    weight: weightOf(form, units, before),
    weight_text: form.weightText.trim() === '' ? null : form.weightText.trim(),
    reps: numberOrNull(form.reps),
    seconds: numberOrNull(form.seconds),
    meters: numberOrNull(form.meters),
    rir: rirOf(form, units, before),
    rest_seconds_actual: numberOrNull(form.rest),
  };
}
