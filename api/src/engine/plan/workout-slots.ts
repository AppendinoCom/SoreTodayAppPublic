import type { JsonRecord } from './program-day.js';

/**
 * Which slots of a workout's plan have nothing logged yet (the app's `buildWorkoutSheets`): a row
 * of the workout belongs to a slot by the slot id it carries, never by its exercise.
 */
export function openSlots<T extends JsonRecord>(
  plan: readonly T[],
  taken: readonly (string | null)[],
): T[] {
  return plan.filter((slot) => !taken.includes(String(slot['id'])));
}

/** The first open slot of an exercise, or null when the plan has none left. */
export function openSlotFor(
  plan: readonly JsonRecord[],
  taken: readonly (string | null)[],
  exerciseId: string,
): string | null {
  const slot = openSlots(plan, taken).find((candidate) => candidate['exercise'] === exerciseId);
  return slot === undefined ? null : String(slot['id']);
}
