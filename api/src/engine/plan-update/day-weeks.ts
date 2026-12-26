import type { JsonRecord } from '../plan/program-day.js';
import { sameJson } from '../plan/slot-sets.js';
import {
  dayIn,
  plannedDay,
  slotOf,
  weeksIn,
  type Plan,
  type PlanDay,
  type PlanSlot,
  type PlanWeek,
} from './plan.js';

/** A slot's fields without what a week cannot change: its id and the weeks it exists in. */
export type SlotFields = JsonRecord;

export const fieldsOf = (slot: PlanSlot): SlotFields =>
  Object.fromEntries(Object.entries(slot).filter(([key]) => key !== 'id' && key !== 'weeks'));

/** One day as it reads in one week: its name and its slots in order. */
export interface DayState {
  name: string;
  order: string[];
  slots: Map<string, SlotFields>;
}

/** How a day reads in every week. */
export const dayStates = (plan: Plan, dayId: string): Map<number, DayState> =>
  new Map(
    weeksIn(plan).map((week) => {
      const { name, slots } = plannedDay(plan, week, dayId)!;
      const order = slots.map(({ id }) => id);
      return [
        week,
        { name, order, slots: new Map(slots.map((slot) => [slot.id, fieldsOf(slot)])) },
      ];
    }),
  );

/** The record without some of its keys. */
export const without = <T>(record: Record<string, T>, keys: ReadonlySet<string>) =>
  Object.fromEntries(Object.entries(record).filter(([key]) => !keys.has(key))) as Record<string, T>;

/**
 * The base fields of a slot: a field every week it exists in agrees on is written there; one that
 * differs between weeks keeps its old base value.
 */
function sharedFields(old: SlotFields | undefined, inWeeks: readonly SlotFields[]): SlotFields {
  const fields = { ...old };
  for (const key of new Set([fields, ...inWeeks].flatMap((each) => Object.keys(each)))) {
    const first = inWeeks[0]![key];
    if (old !== undefined && !inWeeks.every((week) => sameJson(week[key], first))) continue;
    if (first === undefined) delete fields[key];
    else fields[key] = first;
  }
  return fields;
}

/**
 * The base order of the day's slots. It follows a week's order when every week can be read from
 * that one order; otherwise the old order stays, new slots at its end, and the weeks that differ
 * carry their own.
 */
function sharedOrder(
  oldDay: PlanDay,
  present: readonly string[],
  states: readonly DayState[],
): string[] {
  const kept = [...new Set([...oldDay.slots.map(({ id }) => id), ...present])].filter((id) =>
    present.includes(id),
  );
  const fits = (order: readonly string[]) =>
    states.every((state) =>
      sameJson(
        state.order,
        order.filter((id) => state.slots.has(id)),
      ),
    );
  const candidates = states.map(({ order }) => [...new Set([...order, ...kept])]);
  return [kept, ...candidates].find(fits) ?? kept;
}

/** What a week has to change about the base slot to read as `wanted`; null for a field it lacks. */
const patchBetween = (base: SlotFields, wanted: SlotFields): JsonRecord =>
  Object.fromEntries(
    [...new Set([...Object.keys(base), ...Object.keys(wanted)])]
      .filter((key) => !sameJson(base[key], wanted[key]))
      .map((key) => [key, wanted[key] ?? null]),
  );

interface Rewritten {
  day: PlanDay;
  base: ReadonlyMap<string, PlanSlot>;
  /** Every slot the day had or has. */
  slotIds: ReadonlySet<string>;
}

function rewrittenWeek(
  week: PlanWeek,
  state: DayState,
  { day, base, slotIds }: Rewritten,
): PlanWeek {
  const natural = day.slots.map(({ id }) => id).filter((id) => state.slots.has(id));
  const own = new Set([day.id]);
  const patches = state.order
    .map((id) => [id, patchBetween(fieldsOf(base.get(id)!), state.slots.get(id)!)] as const)
    .filter(([, patch]) => Object.keys(patch).length > 0);
  return {
    ...week,
    dayNames: {
      ...without(week.dayNames, own),
      ...(state.name !== day.name && { [day.id]: state.name }),
    },
    order: {
      ...without(week.order, own),
      ...(!sameJson(natural, state.order) && { [day.id]: state.order }),
    },
    patches: { ...without(week.patches, slotIds), ...Object.fromEntries(patches) },
  };
}

/**
 * Writes how one day reads in every week back into the program: the base day holds what all weeks
 * agree on, each week only what differs in it. Reading the result back gives exactly these states;
 * other days are left as they are. A slot that is in no week any more is gone from the program.
 */
export function rewriteDay(plan: Plan, dayId: string, weeks: ReadonlyMap<number, DayState>): Plan {
  const oldDay = dayIn(plan, dayId)!;
  const numbers = [...weeks.keys()].sort((a, b) => a - b);
  const states = numbers.map((number) => weeks.get(number)!);
  const present = [...new Set(states.flatMap(({ order }) => order))];
  const old = new Map(oldDay.slots.map((slot) => [slot.id, fieldsOf(slot)]));
  const base = new Map(
    present.map((id) => {
      const inWeeks = states.flatMap(({ slots }): SlotFields[] =>
        slots.has(id) ? [slots.get(id)!] : [],
      );
      return [id, slotOf({ id, ...sharedFields(old.get(id), inWeeks) })];
    }),
  );
  const weeksOf = (id: string) => numbers.filter((number) => weeks.get(number)!.slots.has(id));
  const slots = sharedOrder(oldDay, present, states).map((id): PlanSlot => {
    const inWeeks = weeksOf(id);
    return { ...base.get(id)!, ...(inWeeks.length < numbers.length && { weeks: inWeeks }) };
  });
  const names = new Set(states.map(({ name }) => name));
  // The rule, the effort and the note of the day are the same in every week and stay.
  const day = { ...oldDay, name: names.size === 1 ? states[0]!.name : oldDay.name, slots };
  const rewritten = { day, base, slotIds: new Set([...old.keys(), ...present]) };
  return {
    ...plan,
    days: plan.days.map((each) => (each.id === dayId ? day : each)),
    weeks: plan.weeks.map((week, index) => rewrittenWeek(week, weeks.get(index + 1)!, rewritten)),
  };
}

/**
 * Takes a day out with everything the weeks say about it. A weekday the schedule gave to it
 * becomes a rest day.
 */
export function removeDay(plan: Plan, dayId: string): Plan {
  const day = dayIn(plan, dayId);
  if (day === undefined) return plan;
  const own = new Set([dayId]);
  const slotIds = new Set(day.slots.map(({ id }) => id));
  return {
    ...plan,
    days: plan.days.filter((each) => each.id !== dayId),
    weeks: plan.weeks.map((week) => ({
      ...week,
      dayNames: without(week.dayNames, own),
      order: without(week.order, own),
      patches: without(week.patches, slotIds),
    })),
    schedule: plan.schedule.map((entry) =>
      entry['day'] === dayId ? { weekday: entry['weekday'] } : entry,
    ),
  };
}
