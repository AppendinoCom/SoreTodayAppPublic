import { plannedSetsOf, type PlannedSet } from './planned-sets.js';
import type { JsonRecord } from './program-day.js';
import { setEditsKey } from './set-edits.js';
import { sameJson, withSets } from './slot-sets.js';

/**
 * What an edit of a slot changed, said as a patch that a routine, a workout or the later weeks of a
 * program take over (the app's `slot_patch.dart` and `setEditsBetween`).
 */

type SlotPatch = JsonRecord;

const SET_FIELDS: ReadonlySet<string> = new Set(['warmups', 'sets', 'extensions']);

/** The fields of a slot a patch may name, its sets in the form the app writes them. */
function fieldsOf(slot: JsonRecord): JsonRecord {
  const written = Object.entries(withSets(slot, plannedSetsOf(slot)));
  return Object.fromEntries(
    written.filter(
      ([key, value]) => key !== 'id' && key !== 'weeks' && value !== null && value !== undefined,
    ),
  );
}

/** The fields that turn `before` into `after`, null for one it no longer has; empty for no change. */
export function slotEditPatch(before: JsonRecord, after: JsonRecord): SlotPatch {
  const [from, to] = [fieldsOf(before), fieldsOf(after)];
  const keys = [...new Set([...Object.keys(from), ...Object.keys(to)])];
  return Object.fromEntries(
    keys.filter((key) => !sameJson(from[key], to[key])).map((key) => [key, to[key] ?? null]),
  );
}

/** `later` laid over `earlier`: a field either names is patched, the later one winning. */
export const mergeSlotPatches = (
  earlier: SlotPatch | null | undefined,
  later: SlotPatch,
): SlotPatch => ({ ...earlier, ...later });

/** A set as the app writes it: a working set does not say its kind. */
const written = ({ type, ...set }: PlannedSet): JsonRecord =>
  type === 'working' ? set : { type, ...set };

function fieldEdits(kind: string, index: number, before: PlannedSet, after: PlannedSet) {
  const fields = [...new Set([...Object.keys(before), ...Object.keys(after)])];
  return fields
    .filter((field) => field !== 'type' && !sameJson(before[field], after[field]))
    .map((field) => ({
      ...{ op: 'set', kind, index, field },
      ...{ from: before[field] ?? null, to: after[field] ?? null },
    }));
}

function editsOfKind(kind: string, before: PlannedSet[], after: PlannedSet[]): JsonRecord[] {
  const common = Math.min(before.length, after.length);
  return [
    ...after.slice(0, common).flatMap((set, index) => fieldEdits(kind, index, before[index]!, set)),
    ...after.slice(common).map((set, index) => {
      const previous = after[common + index - 1] ?? before.at(-1);
      const copiesLast = previous !== undefined && sameJson(previous, set);
      return { op: 'add', kind, set: written(set), copiesLast };
    }),
    ...before.slice(common).map(() => ({ op: 'remove', kind })),
  ];
}

/** The edits that turn the sets of `before` into those of `after`, for each week to lay over its own. */
export function setEditsBetween(before: JsonRecord, after: JsonRecord): JsonRecord[] {
  const [from, to] = [plannedSetsOf(before), plannedSetsOf(after)];
  const kinds = [...new Set([...from, ...to].map((set) => set.type))];
  return kinds.flatMap((kind) =>
    editsOfKind(
      kind,
      from.filter((set) => set.type === kind),
      to.filter((set) => set.type === kind),
    ),
  );
}

/** The patch that keeps a change for later weeks of a program: the sets are said as edits. */
export function lastingSlotPatch(before: JsonRecord, after: JsonRecord): SlotPatch {
  const fields = Object.entries(slotEditPatch(before, after)).filter(([k]) => !SET_FIELDS.has(k));
  const edits = setEditsBetween(before, after);
  return { ...Object.fromEntries(fields), ...(edits.length > 0 && { [setEditsKey]: edits }) };
}

/** `later` over `earlier`, both lasting: the set edits of both apply, the earlier ones first. */
export function composeSlotPatches(
  earlier: SlotPatch | null | undefined,
  later: SlotPatch,
): SlotPatch {
  const edits = [earlier?.[setEditsKey], later[setEditsKey]].flatMap((list): unknown[] =>
    Array.isArray(list) ? list : [],
  );
  return { ...earlier, ...later, ...(edits.length > 0 && { [setEditsKey]: edits }) };
}

/**
 * Another exercise in `slot`: it does not take over the note written for the one it replaces, and
 * the percentages planned count from its own maximum.
 */
export const swapExercisePatch = (exerciseId: string, slot: JsonRecord | null): SlotPatch => ({
  ...{ exercise: exerciseId, note: null },
  ...(typeof slot?.['percentOf'] === 'string' && { percentOf: null }),
});
