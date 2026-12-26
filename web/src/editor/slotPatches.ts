import { cloneJson, jsonEqual } from '../lib/json';
import type { Loose, PlannedSet, SlotDocument } from './model';
import { routineSlots, updateSlot } from './routine';
import { patchSet, slotSets, withSets, type SlotSets } from './sets';
import type { RoutineDocument } from './model';

/** A change of one exercise. It is made on what each week has, so it carries only what it says. */
export type SlotChange = (slot: SlotDocument) => SlotDocument;
/** Makes a change under the name Undo shows. */
export type OnSlotChange = (change: SlotChange, what: string, key?: string) => void;

export const changeSlot =
  (slotId: string, change: SlotChange) =>
  (day: RoutineDocument): RoutineDocument => {
    const slot = routineSlots(day).find((entry) => entry.id === slotId);
    return slot ? updateSlot(day, change(slot)) : day;
  };

export type SetGroup = keyof SlotSets;

/** Changes fields of one set; a week without such a set stays as it is. */
export const patchSetAt =
  (group: SetGroup, index: number, patch: Loose): SlotChange =>
  (slot) => {
    const sets = slotSets(slot)[group];
    if (sets[index] === undefined) return slot;
    return withSets(slot, {
      [group]: sets.map((set, at) => (at === index ? patchSet(set, patch) : set)),
    });
  };

export const removeSetAt =
  (group: SetGroup, index: number): SlotChange =>
  (slot) =>
    withSets(slot, { [group]: slotSets(slot)[group].filter((_, at) => at !== index) });

/** One more set at the end, like the last one or like `blank`. */
export const addSet =
  (group: SetGroup, blank: PlannedSet): SlotChange =>
  (slot) => {
    const sets = slotSets(slot)[group];
    return withSets(slot, { [group]: [...sets, cloneJson(sets.at(-1) ?? blank)] });
  };

/** One field of the exercise; an empty value takes it off. */
export const setField =
  (field: string, value: unknown): SlotChange =>
  (slot) => {
    const next: SlotDocument = { ...slot };
    const empty = value === null || value === undefined || String(value).trim() === '';
    if (empty) delete next[field];
    else next[field] = value;
    return next;
  };

/**
 * What an editor did to `before` to get `after`, to be done in other weeks too: only the fields it
 * changed, so a week keeps what is its own.
 */
export const changedFields =
  (before: SlotDocument, after: SlotDocument): SlotChange =>
  (slot) => {
    const next: SlotDocument = { ...slot };
    for (const key of new Set([...Object.keys(before), ...Object.keys(after)])) {
      if (key === 'id' || key === 'weeks' || jsonEqual(before[key], after[key])) continue;
      if (after[key] === undefined) delete next[key];
      else next[key] = cloneJson(after[key]);
    }
    return next;
  };
