import type { JsonRecord } from '../plan/program-day.js';
import { startedLighter, type ReadinessMark } from './readiness.js';
import type { SmartLift, SmartWorkout } from './smart.js';

/** The workout a proposal starts as (the app's `planToStart` and `smartStartOf`). */
export interface SmartStart {
  /** The plan the workout carries, as the app writes it. */
  plan: JsonRecord;
  /** The working sets taken out for Readiness, by slot. */
  removed: Record<string, number[]>;
  mark: ReadinessMark | null;
}

export interface StartNames {
  id: string;
  name: string;
  /** The note of an exercise whose weight is only a start; null for none. */
  noteOf: (lift: SmartLift) => string | null;
}

export function smartStart(workout: SmartWorkout, { id, name, noteOf }: StartNames): SmartStart {
  const { lifts, conditioning, prescription, readiness } = workout;
  const slots = lifts.map((lift) => {
    const note = noteOf(lift);
    return note === null ? lift.slot : { ...lift.slot, note };
  });
  const block = conditioning === null ? [] : [conditioning.slot];
  // A warm-up opens the workout; any other block ends it.
  const isFirst = conditioning?.placement === 'warmUp';
  const all = isFirst ? [...block, ...slots] : [...slots, ...block];
  const { slots: whole, removed, mark } = startedLighter(all, readiness);
  return { plan: { id, name, progression: prescription.rule, slots: whole }, removed, mark };
}
