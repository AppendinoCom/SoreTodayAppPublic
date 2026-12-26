import type { JsonRecord } from '../plan/program-day.js';
import { sheetKey, slotIdOf, type DoneSet, type SheetExercise } from './sheet-types.js';

/**
 * Where an exercise stands in the lifter's own order of a workout (the app's `sheetPlace`): the
 * plan slot it is done for, or, outside the plan, its key.
 */
export const sheetPlace = (sheet: SheetExercise): string =>
  sheet.slot === null ? sheetKey(sheet) : slotIdOf(sheet.slot);

const groupOf = (unit: readonly SheetExercise[]): unknown => unit[0]?.slot?.['superset'];

/** What moves together: a planned exercise with what was logged for its slot before a swap. */
function unitsOf<S extends DoneSet>(sheets: readonly SheetExercise<S>[]): SheetExercise<S>[][] {
  const units: SheetExercise<S>[][] = [];
  for (const sheet of sheets) {
    const last = units.at(-1);
    const owner = last?.[0]?.slot;
    const isLeftover = sheet.slot === null && sheet.slotId !== null;
    if (isLeftover && last !== undefined && owner && slotIdOf(owner) === sheet.slotId)
      last.push(sheet);
    else units.push([sheet]);
  }
  return units;
}

/** Every superset's members right after its first one. */
function gathered<S extends DoneSet>(units: SheetExercise<S>[][]): SheetExercise<S>[][] {
  const placed = new Set<SheetExercise<S>[]>();
  for (const unit of units) {
    if (placed.has(unit)) continue;
    const group = groupOf(unit);
    const members =
      group === undefined || group === null
        ? [unit]
        : units.filter((other) => groupOf(other) === group);
    for (const member of members) placed.add(member);
  }
  return [...placed];
}

/**
 * The exercises in the lifter's order of places (the app's `orderSheets`). What the order does not
 * name keeps its own order after what it names; the members of a superset stay together.
 */
export function orderSheets<S extends DoneSet>(
  sheets: SheetExercise<S>[],
  order: readonly string[] | null,
): SheetExercise<S>[] {
  if (order === null || order.length === 0) return sheets;
  const rank = new Map(order.map((place, index) => [place, index]));
  const placeOf = (unit: SheetExercise<S>[]) => rank.get(sheetPlace(unit[0]!));
  const units = unitsOf(sheets);
  const named = units
    .filter((unit) => placeOf(unit) !== undefined)
    .sort((a, b) => placeOf(a)! - placeOf(b)!);
  const others = units.filter((unit) => placeOf(unit) === undefined);
  return gathered([...named, ...others]).flat();
}

/** A plan with its slots in the order of places; a slot not among them stays after the others. */
export function withSlotOrder(slots: readonly JsonRecord[], places: readonly string[]) {
  const rank = new Map(places.map((place, index) => [place, index]));
  const placeOf = (slot: JsonRecord) => rank.get(slotIdOf(slot));
  return [
    ...slots
      .filter((slot) => placeOf(slot) !== undefined)
      .sort((a, b) => placeOf(a)! - placeOf(b)!),
    ...slots.filter((slot) => placeOf(slot) === undefined),
  ];
}
