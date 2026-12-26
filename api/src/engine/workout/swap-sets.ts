import { plannedSetsOf } from '../plan/planned-sets.js';
import type { JsonRecord } from '../plan/program-day.js';
import { isWarmup, slotIdOf } from './sheet-types.js';

/** What the workout holds of an exercise, as far as a swap needs it. */
export interface SwapExercise {
  exerciseId: string;
  slotId: string | null;
  removedSets: Readonly<Record<string, readonly number[]>> | null;
  sets: readonly { type: string; index: number }[];
}

const setKey = (type: string, index: number): string => `${type}/${String(index)}`;

/** The sets of a slot already logged with `to` itself, and those it need not do. */
function setsOfSlot(slotId: string, exercises: readonly SwapExercise[], to: string) {
  const own = new Set<string>();
  const done = new Set<string>();
  for (const { exerciseId, sets, removedSets } of exercises.filter((e) => e.slotId === slotId)) {
    for (const { type, index } of sets) (exerciseId === to ? own : done).add(setKey(type, index));
    for (const [type, indexes] of Object.entries(removedSets ?? {}))
      for (const index of indexes) done.add(setKey(type, index));
  }
  return { own, done };
}

/**
 * The sets of `slot` that `to` does not have to do when it takes the slot over in the middle of a
 * workout (the app's `setsDoneBeforeSwap`): those logged with another exercise of the slot, and
 * those the lifter had taken out. In the form of an exercise's removed sets.
 *
 * None when no set that counts would be left: who swaps a finished exercise wants to do it once
 * more another way. None for cardio either, whose phases belong together.
 */
export function setsDoneBeforeSwap(
  slot: JsonRecord,
  exercises: readonly SwapExercise[],
  to: string,
): Record<string, number[]> {
  if (slot['input'] === 'distance') return {};
  const { own, done } = setsOfSlot(slotIdOf(slot), exercises, to);
  const counts = new Map<string, number>();
  const removed: Record<string, number[]> = {};
  let isAnyLeft = false;
  for (const { type } of plannedSetsOf(slot)) {
    const index = counts.get(type) ?? 0;
    counts.set(type, index + 1);
    const key = setKey(type, index);
    if (own.has(key)) continue;
    if (done.has(key)) (removed[type] ??= []).push(index);
    else if (!isWarmup({ type })) isAnyLeft = true;
  }
  return isAnyLeft ? removed : {};
}
