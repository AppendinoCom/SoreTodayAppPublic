import { cloneJson } from '../lib/json';
import type { Loose, ProgramDocument, RoutineDocument, SlotDocument } from './model';
import { applyDayEdit, resolveProgramDay, weekCountOf } from './programResolve';
import { addSlot, removeSlot, routineSlots, slotFields, updateSlot } from './routine';
import { placeSlot, weeksOfSlot } from './slotMoves';
import { withSuperset } from './sets';

/** One week of an exercise: what it does there, or null when the week leaves it out. */
export interface WeekOfSlot {
  week: number;
  slot: SlotDocument | null;
}

const slotOf = (day: RoutineDocument, slotId: string): SlotDocument | null =>
  routineSlots(day).find((slot) => slot.id === slotId) ?? null;

/**
 * An exercise through the whole program. The weeks belong together by the slot's id and its day;
 * two exercises of one name, or one that changed its place, never get mixed up.
 */
export function slotAcrossWeeks(
  program: ProgramDocument,
  dayId: string,
  slotId: string,
): WeekOfSlot[] {
  return Array.from({ length: Math.max(1, weekCountOf(program)) }, (_, index) => ({
    week: index + 1,
    slot: slotOf(resolveProgramDay(program, index + 1, dayId), slotId),
  }));
}

/** What an exercise prescribes: its sets, technique and rest, without what it is and where. */
const PRESCRIPTION = [
  'warmups',
  'sets',
  'extensions',
  'technique',
  'restNote',
  // The percentages of the sets come with whose maximum they count from.
  'percentOf',
] as const;

/** The exercise as a week has it, to be pasted into other weeks. */
export const copyOfSlot = (slot: SlotDocument): Loose =>
  cloneJson(slotFields(withSuperset(slot, null)));

function withPrescription(slot: SlotDocument, copy: Loose): SlotDocument {
  const next: SlotDocument = { ...slot };
  for (const field of PRESCRIPTION) {
    if (copy[field] === undefined) delete next[field];
    else next[field] = cloneJson(copy[field]) as never;
  }
  // A week may do another exercise: that one's own maximum goes without saying.
  if (next.percentOf === next.exercise) delete next.percentOf;
  return next;
}

/** The ids after the slot in the first week that has it, to place it alike where it is missing. */
function followersOf(program: ProgramDocument, dayId: string, slotId: string): string[] {
  const week = weeksOfSlot(program, dayId, slotId)[0];
  if (week === undefined) return [];
  const ids = routineSlots(resolveProgramDay(program, week, dayId)).map((slot) => slot.id);
  return ids.slice(ids.indexOf(slotId) + 1);
}

/**
 * Pastes a copy into `weeks`: a week that has the exercise takes over its sets, technique and rest;
 * one that lacks it gets the exercise in the same place as elsewhere.
 */
export function pasteIntoWeeks(
  program: ProgramDocument,
  dayId: string,
  slotId: string,
  copy: Loose,
  weeks: readonly number[],
): ProgramDocument {
  const followers = followersOf(program, dayId, slotId);
  return applyDayEdit(program, dayId, weeks, (day) => {
    const slot = slotOf(day, slotId);
    if (slot) return updateSlot(day, withPrescription(slot, copy));
    return placeSlot(slotId, followers)(addSlot(day, { ...cloneJson(copy), id: slotId }));
  });
}

/** The weeks without the exercise. */
export const emptyWeeks = (rows: readonly WeekOfSlot[]): number[] =>
  rows.filter((row) => row.slot === null).map((row) => row.week);

/** Every week does what `source` does; the weeks without the exercise get it too. */
export function replaceFromWeek(
  program: ProgramDocument,
  dayId: string,
  slotId: string,
  source: number,
): ProgramDocument {
  const rows = slotAcrossWeeks(program, dayId, slotId);
  const from = rows.find((row) => row.week === source)?.slot;
  if (!from) return program;
  const others = rows.map((row) => row.week).filter((week) => week !== source);
  return pasteIntoWeeks(program, dayId, slotId, copyOfSlot(from), others);
}

export const removeFromWeek = (
  program: ProgramDocument,
  dayId: string,
  slotId: string,
  week: number,
): ProgramDocument => applyDayEdit(program, dayId, [week], (day) => removeSlot(day, slotId));
