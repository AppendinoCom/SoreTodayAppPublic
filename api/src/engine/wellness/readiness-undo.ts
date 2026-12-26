import { plannedSetsOf, type PlannedSet } from '../plan/planned-sets.js';
import { applySlotPatch, type JsonRecord } from '../plan/program-day.js';
import { sameJson, withSets } from '../plan/slot-sets.js';
import { slotIdOf } from '../workout/sheet-types.js';

/**
 * What *Undo* takes back of a workout eased for the day's Readiness (the app's
 * `undoneReadiness`): the rep in reserve it added and the cardio it made easier. The working sets
 * it took out come back with `removedAfterUndo`.
 */

export type Patches = Readonly<Record<string, JsonRecord>>;

/** What the mark of a workout says was changed in it. */
export interface EasedMark {
  /** The slots given one more rep in reserve. */
  patched?: readonly string[] | undefined;
  /** The set lists the cardio slots had before, by slot id. */
  cardio?: Patches | undefined;
}

/** The set lists of a slot as a patch of it has them: one without sets of the kind is null. */
export function setGroups(slot: JsonRecord): JsonRecord {
  const { warmups, sets, extensions } = withSets(slot, plannedSetsOf(slot));
  return { warmups: warmups ?? null, sets: sets ?? null, extensions: extensions ?? null };
}

const hasRir = (set: PlannedSet): set is PlannedSet & { rir: number } =>
  set.type === 'working' && typeof set['rir'] === 'number';

/** One rep in reserve less on the working sets with a target, never under none. */
function withOneLessInReserve(slot: JsonRecord): JsonRecord {
  const sets = plannedSetsOf(slot);
  if (!sets.some(hasRir)) return slot;
  return withSets(
    slot,
    sets.map((set) => (hasRir(set) ? { ...set, rir: Math.max(0, set.rir - 1) } : set)),
  );
}

/** A slot's patch with these set lists; they leave it when the day has the same ones itself. */
function patchWith(slot: JsonRecord, patch: JsonRecord | undefined, groups: JsonRecord) {
  const own = { ...patch, ...groups };
  if (!sameJson(setGroups(applySlotPatch(slot, groups)), setGroups(slot))) return own;
  return Object.fromEntries(Object.entries(own).filter(([key]) => !(key in groups)));
}

/** The set lists a slot gets back; null for one the mark did not change. */
function groupsBack({ patched, cardio }: EasedMark, slot: JsonRecord): JsonRecord | null {
  const id = slotIdOf(slot);
  const before = cardio?.[id];
  if (before !== undefined) return before;
  return patched?.includes(id) === true ? setGroups(withOneLessInReserve(slot)) : null;
}

/** The slots of a free workout's own plan, as they were before. */
export const undoneSlots = (slots: readonly JsonRecord[], mark: EasedMark): JsonRecord[] =>
  slots.map((slot) => applySlotPatch(slot, groupsBack(mark, slot)));

/**
 * A program day's patches in one workout, as they were before; `slots` are the day's as the run
 * plans them, without the patches. What the lifter changed besides stays.
 */
export function undonePatches(
  slots: readonly JsonRecord[],
  patches: Patches,
  mark: EasedMark,
): Record<string, JsonRecord> {
  const out: Record<string, JsonRecord> = { ...patches };
  for (const slot of slots) {
    const id = slotIdOf(slot);
    const groups = groupsBack(mark, applySlotPatch(slot, patches[id]));
    // A rep in reserve only the patch has: without one there is nothing to take back.
    if (groups === null || (patches[id] === undefined && mark.cardio?.[id] === undefined)) continue;
    const patch = patchWith(slot, patches[id], groups);
    if (Object.keys(patch).length > 0) out[id] = patch;
    else delete out[id];
  }
  return out;
}

/** The working sets still taken out of a lift: what the lifter took out themself stays. */
export const removedAfterUndo = (removed: readonly number[], ours: readonly number[]): number[] =>
  removed.filter((index) => !ours.includes(index));
