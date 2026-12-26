import { cloneJson } from '../lib/json';
import { newId, type ProgramDocument, type RoutineDocument, type SlotDocument } from './model';
import { applyDayEdit, resolveProgramDay, slotInWeek, weekCountOf } from './programResolve';
import { addSlot, freeGroupName, moveSlot, removeSlot, routineSlots, slotFields } from './routine';
import { withSuperset } from './sets';

type DayChange = (day: RoutineDocument) => RoutineDocument;

const placeOf = (day: RoutineDocument, slotId: string): number =>
  routineSlots(day).findIndex((slot) => slot.id === slotId);

/** Where the first of `ids` stands in the day; its end when it has none of them. */
function placeBefore(day: RoutineDocument, ids: readonly string[]): number {
  const places = ids.map((id) => placeOf(day, id)).filter((place) => place >= 0);
  return places[0] ?? routineSlots(day).length;
}

/**
 * Puts a slot before the first of `followers` the week has: the ones after the drop in the week on
 * screen. A week without any of them gets it last.
 */
export const placeSlot =
  (slotId: string, followers: readonly string[]): DayChange =>
  (day) => {
    const from = placeOf(day, slotId);
    if (from < 0) return day;
    const at = placeBefore(
      day,
      followers.filter((id) => id !== slotId),
    );
    return moveSlot(day, from, at > from ? at - 1 : at);
  };

/** A copy of a slot under `copyId` right after it; a copy never joins the superset. */
export const duplicateSlot =
  (slotId: string, copyId: string): DayChange =>
  (day) => {
    const from = placeOf(day, slotId);
    const slot = routineSlots(day)[from];
    if (slot === undefined) return day;
    const slots = [...routineSlots(day)];
    let at = from + 1;
    while (slot.superset !== undefined && slots[at]?.superset === slot.superset) at += 1;
    slots.splice(at, 0, { ...withSuperset(cloneJson(slot), null), id: copyId });
    return { ...day, slots };
  };

/** The weeks of the program (1 for one without weeks) in which the day has the slot. */
export function weeksOfSlot(program: ProgramDocument, dayId: string, slotId: string): number[] {
  const slot = program.days
    .find((day) => day.id === dayId)
    ?.slots?.find((entry) => entry.id === slotId);
  if (slot === undefined) return [];
  const count = Math.max(1, weekCountOf(program));
  return Array.from({ length: count }, (_, index) => index + 1).filter((week) =>
    slotInWeek(slot, week),
  );
}

interface DayMove {
  from: string;
  to: string;
  weeks: readonly number[];
}

/**
 * Moves an exercise to another day in `weeks`, as each of them has it. It keeps its id only when it
 * leaves the old day for good: an id names one slot in the whole program, and the log refers to it.
 * Returns the id it has there.
 */
export function moveSlotToDay(
  program: ProgramDocument,
  { slotId, ...move }: DayMove & { slotId: string },
): { program: ProgramDocument; slotId: string } {
  const { program: moved, ids } = moveSlotsToDay(program, { ...move, slotIds: [slotId] });
  return { program: moved, slotId: ids.get(slotId) ?? slotId };
}

/**
 * Moves exercises to another day together, a whole superset for one: those that are in one in a
 * week stay in one there, those that leave theirs behind go on their own. `ids` are the new ones,
 * as for {@link moveSlotToDay}; it is empty where nothing could be moved.
 */
export function moveSlotsToDay(
  program: ProgramDocument,
  { from, slotIds, to, weeks }: DayMove & { slotIds: readonly string[] },
): { program: ProgramDocument; ids: ReadonlyMap<string, string> } {
  const ids = new Map<string, string>();
  if (from === to || !program.days.some((day) => day.id === to)) return { program, ids };
  for (const slotId of slotIds) {
    const present = weeksOfSlot(program, from, slotId);
    const isMoved = (week: number) => weeks.includes(week);
    if (present.some(isMoved)) ids.set(slotId, present.every(isMoved) ? slotId : newId());
  }
  const taken = new Map(
    weeks.map((week) => {
      const slots = routineSlots(resolveProgramDay(program, week, from));
      return [week, slots.filter((slot) => ids.has(slot.id))];
    }),
  );
  const reached = [...taken].flatMap(([week, slots]) => (slots.length > 0 ? [week] : []));
  const without = applyDayEdit(program, from, reached, (day) =>
    [...ids.keys()].reduce(removeSlot, day),
  );
  const placed = applyDayEdit(without, to, reached, (day, week) =>
    regrouped(taken.get(week) ?? [], day).reduce(
      (rest, slot) => addSlot(rest, { ...cloneJson(slotFields(slot)), id: ids.get(slot.id)! }),
      day,
    ),
  );
  return { program: placed, ids };
}

/** The slots with the supersets they still make up under names `day` has not taken. */
function regrouped(slots: readonly SlotDocument[], day: RoutineDocument): SlotDocument[] {
  const names = new Map<string, string>();
  let namesTaken = day;
  return slots.map((slot) => {
    const group = slot.superset;
    if (group === undefined) return slot;
    if (slots.filter((each) => each.superset === group).length < 2) return withSuperset(slot, null);
    const name = names.get(group) ?? freeGroupName(namesTaken);
    names.set(group, name);
    const renamed = withSuperset(slot, name);
    namesTaken = addSlot(namesTaken, renamed);
    return renamed;
  });
}
