import { applySlotPatch, type JsonRecord, type SlotChangeRef } from '../plan/program-day.js';
import { setEditsKey } from '../plan/set-edits.js';
import { setEditsBetween } from '../plan/slot-patch.js';
import { sameJson } from '../plan/slot-sets.js';
import { plannedDay, SET_LISTS, weeksIn, type Plan, type PlanSlot } from './plan.js';

/** What a swap copied along with the sets of its week. */
const COPIED_KEYS: ReadonlySet<string> = new Set(['technique', 'restNote', 'input']);

/** The slot of a swap in every week of the plans, the week it was made in first. */
function plannedSlots(plans: readonly Plan[], { slotId, weekNumber }: SlotChangeRef): PlanSlot[] {
  const slotIn = (plan: Plan, week: number): PlanSlot[] => {
    const day = plan.days.find(({ slots }) => slots.some(({ id }) => id === slotId));
    if (day === undefined || week > weeksIn(plan).length) return [];
    return (plannedDay(plan, week, day.id)?.slots ?? [])
      .filter(({ id }) => id === slotId)
      .slice(0, 1);
  };
  return [
    ...plans.flatMap((plan) => slotIn(plan, weekNumber)),
    ...plans.flatMap((plan) => weeksIn(plan).flatMap((week) => slotIn(plan, week))),
  ];
}

function following<S extends SlotChangeRef>(
  swap: S,
  patch: JsonRecord,
  planned: readonly PlanSlot[],
): S {
  const [first] = planned;
  if (first === undefined) return swap;
  const editsOn = (slot: PlanSlot) => setEditsBetween(slot, applySlotPatch(slot, patch));
  const from = planned.find((slot) => editsOn(slot).length === 0) ?? first;
  const edits = editsOn(from);
  const kept = Object.entries(patch).filter(
    ([key, value]) =>
      !SET_LISTS.has(key) &&
      key !== setEditsKey &&
      !(COPIED_KEYS.has(key) && sameJson(value ?? undefined, from[key])),
  );
  return {
    ...swap,
    patch: { ...Object.fromEntries(kept), ...(edits.length > 0 && { [setEditsKey]: edits }) },
  };
}

/**
 * The lifter's swaps without the sets they only copied from the plan (the app's
 * `withoutCopiedSets`).
 *
 * A swap of the old app holds the whole list of sets of the week it was made in, for every week
 * after it. Nothing a newer version corrects in the slot would get past such a list. So a list the
 * plan has itself in some week goes, and the swapped exercise follows the plan's sets; one the
 * lifter changed is kept as the change it is, which each week lays over its own sets.
 *
 * `plans` are the versions the swaps were made on, the lifter's own first. Swaps of the slots in
 * `left` stay as they are.
 */
export const withoutCopiedSets = <S extends SlotChangeRef>(
  swaps: readonly S[],
  plans: readonly Plan[],
  left: ReadonlySet<string>,
): S[] =>
  swaps.map((swap) => {
    const { patch, slotId } = swap;
    const isCopy =
      patch && !left.has(slotId) && Object.keys(patch).some((key) => SET_LISTS.has(key));
    return isCopy ? following(swap, patch, plannedSlots(plans, swap)) : swap;
  });
