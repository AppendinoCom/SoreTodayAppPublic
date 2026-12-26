import { cloneJson } from '../lib/json';
import type { PlannedSet, RoutineDocument, SlotDocument } from './model';
import { addSlot, groupWithNext, removeSlot, routineSlots } from './routine';
import { removeWorkingSet, setRestOfAll, slotSets, withSets, withSuperset } from './sets';

/**
 * Supersets as the app edits them (`superset_edit.dart`): a superset is a run of neighbouring
 * exercises of one group, done round by round. Every change names an exercise of it and works on
 * the day as one week has it, so it holds in each of the weeks it reaches.
 */

type DayChange = (day: RoutineDocument) => RoutineDocument;

/** What the editor lists as one row: an exercise on its own, or a superset with its exercises. */
export interface SlotBlock {
  /** Where its first exercise stands in the day. */
  start: number;
  slots: SlotDocument[];
}

/** The most rounds of a superset and warm-up sets of an exercise the editor offers. */
export const MOST_ROUNDS = 12;
export const MOST_WARMUPS = 8;

export function slotBlocks(day: RoutineDocument): SlotBlock[] {
  const blocks: SlotBlock[] = [];
  routineSlots(day).forEach((slot, start) => {
    const last = blocks.at(-1);
    if (slot.superset !== undefined && last?.slots[0]?.superset === slot.superset)
      last.slots.push(slot);
    else blocks.push({ start, slots: [slot] });
  });
  return blocks;
}

const holds = (block: SlotBlock, slotId: string): boolean =>
  block.slots.some((slot) => slot.id === slotId);

const daysSlots = (day: RoutineDocument, blocks: readonly SlotBlock[]): RoutineDocument => ({
  ...day,
  slots: blocks.flatMap(({ slots }) => slots),
});

/** The exercises of the superset a slot is in; empty for one on its own. */
export function supersetOf(day: RoutineDocument, slotId: string): SlotDocument[] {
  const block = slotBlocks(day).find((entry) => holds(entry, slotId));
  return block !== undefined && block.slots.length > 1 ? block.slots : [];
}

/** Puts `change` of the superset's exercises in their place; a day without it stays as it is. */
const inSuperset =
  (slotId: string, change: (members: SlotDocument[]) => SlotDocument[]): DayChange =>
  (day) => {
    if (supersetOf(day, slotId).length === 0) return day;
    return daysSlots(
      day,
      slotBlocks(day).map((block) =>
        holds(block, slotId) ? { ...block, slots: change(block.slots) } : block,
      ),
    );
  };

const alone = (slot: SlotDocument): SlotDocument => withSuperset(slot, null);

/** Moves the row an exercise is on over the next ones: a superset whole, and never into one. */
export const moveBlockBy =
  (slotId: string, by: number): DayChange =>
  (day) => {
    const blocks = slotBlocks(day);
    const from = blocks.findIndex((block) => holds(block, slotId));
    const to = from + by;
    if (from < 0 || to < 0 || to >= blocks.length) return day;
    blocks.splice(to, 0, ...blocks.splice(from, 1));
    return daysSlots(day, blocks);
  };

/** Moves an exercise over the others of its superset. */
export const moveInSuperset = (slotId: string, by: number): DayChange =>
  inSuperset(slotId, (members) => {
    const from = members.findIndex((slot) => slot.id === slotId);
    const to = from + by;
    if (to < 0 || to >= members.length) return members;
    const next = [...members];
    next.splice(to, 0, ...next.splice(from, 1));
    return next;
  });

/** One place up or down: within its superset, or over a whole row for an exercise on its own. */
export const moveByOne =
  (slotId: string, by: 1 | -1): DayChange =>
  (day) =>
    (supersetOf(day, slotId).length > 0 ? moveInSuperset : moveBlockBy)(slotId, by)(day);

export function canMoveByOne(day: RoutineDocument, slotId: string, by: 1 | -1): boolean {
  const members = supersetOf(day, slotId);
  if (members.length > 0) return members.at(by === 1 ? -1 : 0)?.id !== slotId;
  const end = slotBlocks(day).at(by === 1 ? -1 : 0);
  return end !== undefined && !holds(end, slotId);
}

/** The exercise the row of `slotId` could be joined with: the first of the row after it. */
export function firstAfter(day: RoutineDocument, slotId: string): SlotDocument | undefined {
  const blocks = slotBlocks(day);
  const at = blocks.findIndex((block) => holds(block, slotId));
  return at < 0 ? undefined : blocks[at + 1]?.slots[0];
}

/** Where a superset dropped at `at` goes: the nearer edge of the row it was dropped in. */
export function placeBetweenBlocks(day: RoutineDocument, at: number): number {
  const into = slotBlocks(day).find(({ start, slots }) => at > start && at < start + slots.length);
  if (!into) return at;
  const { start, slots } = into;
  return at - start < slots.length / 2 ? start : start + slots.length;
}

/**
 * Puts a whole superset before the first of `followers` the week has: the exercises after the drop
 * in the week on screen. A week without any of them gets it last.
 */
export const placeSuperset =
  (slotId: string, followers: readonly string[]): DayChange =>
  (day) => {
    const moved = slotBlocks(day).find((block) => holds(block, slotId));
    if (!moved) return day;
    const others = slotBlocks(day).filter((block) => !holds(block, slotId));
    const next = followers.find((id) => others.some((block) => holds(block, id)));
    const at = next === undefined ? others.length : others.findIndex((block) => holds(block, next));
    others.splice(at, 0, moved);
    return daysSlots(day, others);
  };

/** Every exercise of the superset back on its own, in place. */
export const unlinkSuperset = (slotId: string): DayChange =>
  inSuperset(slotId, (members) => members.map(alone));

/** Takes the superset out of the day, all of it. */
export const removeSuperset =
  (slotId: string): DayChange =>
  (day) =>
    supersetOf(day, slotId).length > 0
      ? inSuperset(slotId, () => [])(day)
      : removeSlot(day, slotId);

/** Puts an exercise on its own right below its superset; one left alone is no superset any more. */
export const takeOutOfSuperset = (slotId: string): DayChange =>
  inSuperset(slotId, (members) => {
    const out = members.filter((slot) => slot.id === slotId);
    const rest = members.filter((slot) => slot.id !== slotId);
    return [...(rest.length === 1 ? rest.map(alone) : rest), ...out.map(alone)];
  });

/** How many rounds a superset has: the most working sets of any of its exercises. */
export const roundCount = (members: readonly SlotDocument[]): number =>
  Math.max(0, ...members.map((slot) => slotSets(slot).working.length));

/** The rest after a round as the workout takes it: the longest of the superset's and its sets'. */
export function roundRest(members: readonly SlotDocument[]): number | null {
  const rests = members.flatMap((slot) => [
    slot.supersetRest ?? 0,
    ...slotSets(slot).working.map((set) => set.rest ?? 0),
  ]);
  const longest = Math.max(0, ...rests);
  return longest > 0 ? longest : null;
}

const withRounds =
  (rounds: number) =>
  (slot: SlotDocument): SlotDocument => {
    const { working } = slotSets(slot);
    const wanted = Math.max(1, rounds);
    const like: PlannedSet = working.at(-1) ?? { type: 'working' };
    const more = Array.from({ length: Math.max(0, wanted - working.length) }, () =>
      cloneJson(like),
    );
    return withSets(slot, { working: [...working.slice(0, wanted), ...more] });
  };

const withRoundRest =
  (seconds: number | null) =>
  (slot: SlotDocument): SlotDocument =>
    withSuperset(setRestOfAll(slot, seconds), slot.superset ?? null, seconds);

/** As many working sets for every exercise: extra ones go, missing ones repeat its last. */
export const setRoundCount = (slotId: string, rounds: number): DayChange =>
  inSuperset(slotId, (members) => members.map(withRounds(rounds)));

/** Takes one round out of every exercise that has it; the last one left stays. */
export const removeRound = (slotId: string, index: number): DayChange =>
  inSuperset(slotId, (members) => {
    if (roundCount(members) <= 1) return members;
    return members.map((slot) => {
      const sets = slotSets(slot).working.length;
      return sets > index && sets > 1 ? removeWorkingSet(slot, index) : slot;
    });
  });

/**
 * One rest after each round, on the superset and on every working set, so the workout rests as long
 * whichever exercise ends the round.
 */
export const setRoundRest = (slotId: string, seconds: number | null): DayChange =>
  inSuperset(slotId, (members) => members.map(withRoundRest(seconds)));

/** Adds an exercise last in a superset, with as many rounds and the same rest. */
export const addToSuperset =
  (memberId: string, slot: SlotDocument): DayChange =>
  (day) => {
    const group = supersetOf(day, memberId)[0]?.superset;
    if (group === undefined) return addSlot(day, slot);
    return inSuperset(memberId, (members) => {
      const joined = withRounds(roundCount(members))(withSuperset(slot, group));
      return [...members, withRoundRest(roundRest(members))(joined)];
    })(day);
  };

/** Joins a slot with the one after it, in the weeks where that is still `nextId`. */
export const joinWithNext =
  (slotId: string, nextId: string): DayChange =>
  (day) => {
    const slots = routineSlots(day);
    const at = slots.findIndex((slot) => slot.id === slotId);
    return at >= 0 && slots[at + 1]?.id === nextId ? groupWithNext(day, slotId) : day;
  };
