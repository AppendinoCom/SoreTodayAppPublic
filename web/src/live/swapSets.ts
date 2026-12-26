import type { SlotDocument } from '../editor/model';
import { setTypeOf, slotSets } from '../editor/sets';
import { isWarmup } from './types';

/** What the workout holds of an exercise, as far as a swap needs it. */
export interface SwapExercise {
  exerciseId: string;
  slotId: string | null;
  removedSets: Readonly<Record<string, readonly number[]>>;
  /** The sets logged of it. */
  sets: readonly { type: string; index: number }[];
}

const keyOf = (type: string, index: number): string => `${type}/${index}`;

/** The sets of a slot already logged with `to` itself, and those it need not do. */
function setsOfSlot(slotId: string, exercises: readonly SwapExercise[], to: string) {
  const own = new Set<string>();
  const done = new Set<string>();
  for (const { exerciseId, sets, removedSets } of exercises.filter((e) => e.slotId === slotId)) {
    for (const { type, index } of sets) (exerciseId === to ? own : done).add(keyOf(type, index));
    for (const [type, indexes] of Object.entries(removedSets))
      for (const index of indexes) done.add(keyOf(type, index));
  }
  return { own, done };
}

/**
 * The sets of `slot` that `to` does not have to do when it takes the slot over in the middle of a
 * workout, as the server will say it (its `setsDoneBeforeSwap`). None when no set that counts would
 * be left, and none for cardio, whose phases belong together.
 */
export function setsDoneBeforeSwap(
  slot: SlotDocument,
  exercises: readonly SwapExercise[],
  to: string,
): Record<string, number[]> {
  if (slot.input === 'distance') return {};
  const { own, done } = setsOfSlot(slot.id, exercises, to);
  const { warmups, working, intensity } = slotSets(slot);
  const counts = new Map<string, number>();
  const removed: Record<string, number[]> = {};
  let isAnyLeft = false;
  for (const type of [...warmups, ...working, ...intensity].map(setTypeOf)) {
    const index = counts.get(type) ?? 0;
    counts.set(type, index + 1);
    if (own.has(keyOf(type, index))) continue;
    if (done.has(keyOf(type, index))) (removed[type] ??= []).push(index);
    else if (!isWarmup({ type })) isAnyLeft = true;
  }
  return isAnyLeft ? removed : {};
}
