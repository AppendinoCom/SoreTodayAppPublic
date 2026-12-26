import type { UserTransaction } from '../../../db/user-scope.js';
import type { JsonRecord, SlotChangeRef } from '../../../engine/plan/program-day.js';
import { isRecord } from '../../../engine/plan/program-day.js';
import { slotIdOf } from '../../../engine/workout/sheet-types.js';
import type { DecodedRow } from '../../../model/decode.js';

/** Where a change made while training can last beyond the workout (the app's `lastingReachOf`). */

/** A program as its run plans it: the document and the lifter's changes of its slots. */
export interface PlannedRun {
  document: JsonRecord;
  changes: SlotChangeRef[];
}

/** The plans a workout can come from. */
export interface PlanSources {
  /** The run of a program with its live document; null without one. */
  run(trx: UserTransaction, programId: string): Promise<PlannedRun | null>;
  routine(trx: UserTransaction, id: string): Promise<DecodedRow<'routines'> | null>;
}

export type LastingReach = 'routine' | 'program';

export const routineSlotsOf = (document: unknown): JsonRecord[] =>
  isRecord(document) && Array.isArray(document['slots']) ? document['slots'].filter(isRecord) : [];

/**
 * Tells for a slot of the workout whether a change of it can be kept: in the routine a free workout
 * started from, when it still has the slot, or in the program from this day on. Nowhere once the
 * workout is finished, and not while a coach manages the plan.
 */
export async function lastingReachOf(
  sources: PlanSources,
  trx: UserTransaction,
  workout: DecodedRow<'workouts'>,
  isManaged: boolean,
): Promise<(slot: JsonRecord | null) => LastingReach | null> {
  const { completed_at, program_id, routine_id } = workout.data;
  if (completed_at !== null || isManaged) return () => null;
  if (program_id !== null) return (slot) => (slot === null ? null : 'program');
  const stored = routine_id === null ? null : await sources.routine(trx, routine_id);
  const kept = new Set(routineSlotsOf(stored?.data.document).map(slotIdOf));
  return (slot) => (slot !== null && kept.has(slotIdOf(slot)) ? 'routine' : null);
}
