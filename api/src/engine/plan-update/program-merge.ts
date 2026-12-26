import type { JsonRecord } from '../plan/program-day.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import { sameJson } from '../plan/slot-sets.js';
import {
  dayStates,
  fieldsOf,
  removeDay,
  rewriteDay,
  type DayState,
  type SlotFields,
} from './day-weeks.js';
import {
  dayIn,
  said,
  SET_LISTS,
  slotOf,
  writtenSet,
  type Plan,
  type PlanDay,
  type PlanWeek,
} from './plan.js';

/**
 * What the lifter chose to take of an update, exercise by exercise. Left as it is, an update
 * brings everything the new version changes and takes nothing of the lifter's away.
 */
export interface UpdateSelection {
  /**
   * The slots that stay as the lifter has them: nothing the new version changes about them comes,
   * one it adds stays out and one it takes out stays.
   */
  left: ReadonlySet<string>;
  /** The slots of the lifter's own that go. One that is not named here stays. */
  removed: ReadonlySet<string>;
}

export const TAKE_ALL: UpdateSelection = { left: new Set(), removed: new Set() };

/** The lifter's copy, the version it was brought in as and the new one. */
interface Versions {
  mine: Plan;
  base: Plan;
  theirs: Plan;
}

interface Merge extends Versions {
  /** The slots the program itself had and has no more. */
  dropped: ReadonlySet<string>;
  selection: UpdateSelection;
}

/** The lifter's value where they changed it, the new one where not. */
const pick = <T>(mine: T, base: T, theirs: T): T => (sameJson(mine, base) ? theirs : mine);

const idsOf = (items: readonly { id: string }[]): string[] => items.map(({ id }) => id);

/** What two versions have to share to be laid over each other: their weeks and their days. */
const sameFrame = (a: Plan, b: Plan): boolean =>
  a.weeks.length === b.weeks.length &&
  sameJson([...new Set(idsOf(a.days))].sort(), [...new Set(idsOf(b.days))].sort());

/**
 * Brings the changes from `base` to `theirs` into `mine`, the lifter's edited copy of `base` (the
 * app's `mergeProgram`). Whatever the lifter changed stays as they have it, down to one value of
 * one set in one week; everything they left alone reads as `theirs`.
 *
 * Exercises merge one by one. One in another's place stays and takes the new sets, one the lifter
 * took out stays out, and one that is new in `theirs` comes in. An exercise `theirs` does not have
 * at all stays, too, even when `base` had it: a program that came from a file may hold exercises
 * the lifter had added there. Only the dropped ones go.
 *
 * Null when the two cannot be laid over each other, so somebody has to choose: one of them runs
 * over another number of weeks, or the new version is built of other days.
 */
export function mergeProgram(merge: Merge): Plan | null {
  const { mine, base, theirs } = merge;
  if (mine.weeks.length !== base.weeks.length || !sameFrame(base, theirs)) return null;
  let plan = theirs;
  for (const { id } of base.days) if (dayIn(mine, id) === undefined) plan = removeDay(plan, id);
  for (const day of mine.days) {
    if (dayIn(base, day.id) === undefined) {
      plan = { ...plan, days: [...plan.days, day] };
      plan = rewriteDay(plan, day.id, dayStates(mine, day.id));
    } else if (isEdited(merge, day.id) || isChosen(merge, day.id)) {
      plan = mergedDay(plan, day, merge);
    }
  }
  return withTexts(plan, merge);
}

function isEdited({ mine, base }: Versions, dayId: string): boolean {
  const read = (plan: Plan) => [
    { ...dayIn(plan, dayId)!, slots: [] },
    [...dayStates(plan, dayId).values()].map(({ name, order, slots }) => [
      name,
      order,
      Object.fromEntries(slots),
    ]),
  ];
  return !sameJson(read(mine), read(base));
}

const slotIdsIn = (plan: Plan, dayId: string): string[] => idsOf(dayIn(plan, dayId)!.slots);

/** The slots of a day that are the program's, now or in an earlier version, in any week. */
const knownSlots = ({ theirs, dropped }: Merge, dayId: string): ReadonlySet<string> =>
  new Set([...slotIdsIn(theirs, dayId), ...dropped]);

/**
 * Whether the day has exercises that are not the program's, or some the lifter leaves as they are.
 */
function isChosen(merge: Merge, dayId: string): boolean {
  const known = knownSlots(merge, dayId);
  return (
    [...known].some((id) => merge.selection.left.has(id)) ||
    slotIdsIn(merge.base, dayId).some((id) => !known.has(id))
  );
}

function mergedDay(plan: Plan, day: PlanDay, merge: Merge): Plan {
  const [own, old, fresh] = [merge.mine, merge.base, merge.theirs].map((each) =>
    dayStates(each, day.id),
  ) as [Map<number, DayState>, Map<number, DayState>, Map<number, DayState>];
  const known = knownSlots(merge, day.id);
  const weeks = new Map(
    [...own].map(([week, state]) => [
      week,
      mergedWeek(
        { own: state, old: old.get(week)!, fresh: fresh.get(week)! },
        known,
        merge.selection,
      ),
    ]),
  );
  const merged = rewriteDay(plan, day.id, weeks);
  const before = dayIn(merge.base, day.id)!;
  const withRules = (each: PlanDay): PlanDay => ({
    ...(said({
      ...each,
      ...Object.fromEntries(
        ['progression', 'effort', 'note'].map((key) => [
          key,
          pick(day[key], before[key], each[key]),
        ]),
      ),
    }) as PlanDay),
  });
  return {
    ...merged,
    days: merged.days.map((each) => (each.id === day.id ? withRules(each) : each)),
  };
}

interface WeekStates {
  own: DayState;
  old: DayState;
  fresh: DayState;
}

function mergedWeek(
  states: WeekStates,
  known: ReadonlySet<string>,
  selection: UpdateSelection,
): DayState {
  const { own, old, fresh } = states;
  const { left, removed } = selection;
  const stays = (id: string): boolean => {
    if (!known.has(id)) return !removed.has(id);
    // What the lifter put into this week is theirs; what they did not is here as long as the new
    // version plans it.
    return left.has(id) || !old.slots.has(id) || fresh.slots.has(id);
  };
  const slots = new Map<string, SlotFields>();
  for (const id of own.order) {
    if (!stays(id)) continue;
    const [mine, before, after] = [own, old, fresh].map((state) => state.slots.get(id));
    const isMerged = before !== undefined && after !== undefined && !left.has(id);
    slots.set(id, isMerged ? mergedSlot(mine!, before, after) : mine!);
  }
  // One the old version had here was taken out by the lifter.
  for (const id of fresh.order)
    if (!own.slots.has(id) && !old.slots.has(id) && !left.has(id))
      slots.set(id, fresh.slots.get(id)!);
  return {
    name: pick(own.name, old.name, fresh.name),
    order: mergedOrder(states, slots, left),
    slots,
  };
}

/**
 * The order of the week's merged slots: the lifter's where they moved an exercise, the new
 * version's where not. What only the other one has comes after the exercise it stood behind there.
 */
function mergedOrder(
  { own, old, fresh }: WeekStates,
  slots: ReadonlyMap<string, SlotFields>,
  left: ReadonlySet<string>,
): string[] {
  const isReordered = !sameJson(
    own.order.filter((id) => old.slots.has(id)),
    old.order.filter((id) => own.slots.has(id)),
  );
  return isReordered
    ? woven(own.order, fresh.order, slots)
    : woven(
        fresh.order.filter((id) => !left.has(id)),
        own.order,
        slots,
      );
}

/**
 * The slots in the order of `lead`, each one only `rest` has behind the slot it follows there. It
 * never comes between two exercises of one superset.
 */
function woven(
  lead: readonly string[],
  rest: readonly string[],
  slots: ReadonlyMap<string, SlotFields>,
): string[] {
  const order = lead.filter((id) => slots.has(id));
  const groupOf = (id: string | undefined): unknown =>
    id === undefined ? undefined : slots.get(id)?.['superset'];
  let previous: string | undefined;
  for (const id of rest.filter((each) => slots.has(each))) {
    if (!order.includes(id)) {
      let at = previous === undefined ? 0 : order.indexOf(previous) + 1;
      const isInside = () => {
        const next = groupOf(order[at]);
        return (
          at > 0 && next !== undefined && next !== groupOf(id) && next === groupOf(order[at - 1])
        );
      };
      while (isInside()) at += 1;
      order.splice(at, 0, id);
    }
    previous = id;
  }
  return order;
}

/** What a slot says about its exercise; another exercise in its place has nothing to do with it. */
const EXERCISE_KEYS: ReadonlySet<string> = new Set(['note', 'subs', 'percentOf']);

function mergedSlot(own: SlotFields, old: SlotFields, fresh: SlotFields): SlotFields {
  const isSwapped = own['exercise'] !== old['exercise'];
  const keys = [...new Set([...Object.keys(own), ...Object.keys(fresh)])];
  const fields = keys
    .filter((key) => !SET_LISTS.has(key))
    .map((key) => {
      const isOwn = isSwapped && EXERCISE_KEYS.has(key);
      return [key, isOwn ? own[key] : pick(own[key], old[key], fresh[key])] as const;
    });
  const sets = mergedSets(setsOf(own), setsOf(old), setsOf(fresh));
  return fieldsOf(slotOf({ ...said(Object.fromEntries(fields)), sets, id: '' }));
}

const setsOf = (fields: SlotFields): JsonRecord[] => plannedSetsOf(fields).map(writtenSet);

/**
 * Set by set and value by value while all three have the same sets; once the lifter added or took
 * one out, the sets are theirs.
 */
function mergedSets(own: JsonRecord[], old: JsonRecord[], fresh: JsonRecord[]): JsonRecord[] {
  if (sameJson(own, old)) return fresh;
  const kinds = (sets: JsonRecord[]) => sets.map((set) => set['type'] ?? null);
  if (!sameJson(kinds(own), kinds(old)) || !sameJson(kinds(old), kinds(fresh))) return own;
  return own.map((set, index) => {
    const [before, after] = [old[index]!, fresh[index]!];
    const keys = [...new Set([...Object.keys(set), ...Object.keys(after)])];
    return said(
      Object.fromEntries(keys.map((key) => [key, pick(set[key], before[key], after[key])])),
    );
  });
}

function withTexts(plan: Plan, { mine, base, theirs }: Versions): Plan {
  const order = idsOf(mine.days);
  const expected = [
    ...idsOf(base.days).filter((id) => order.includes(id)),
    ...order.filter((id) => dayIn(base, id) === undefined),
  ];
  const texts = ['shortDescription', 'description', 'effort'].map((key) => [
    key,
    pick(mine[key], base[key], theirs[key]),
  ]);
  return said({
    ...plan,
    ...Object.fromEntries(texts),
    id: mine.id,
    name: pick(mine.name, base.name, theirs.name),
    version: theirs['version'],
    techniques: mergedTechniques({ mine, base, theirs }),
    exercises: theirs.exercises,
    days: sameJson(order, expected) ? plan.days : order.map((id) => dayIn(plan, id)!),
    weeks: plan.weeks.map((week, index) =>
      mergedWeekTexts(week, mine.weeks[index]!, base.weeks[index]!),
    ),
    schedule: sameJson(mine.schedule, base.schedule) ? plan.schedule : mine.schedule,
  }) as Plan;
}

const mergedWeekTexts = (week: PlanWeek, own: PlanWeek, old: PlanWeek): PlanWeek =>
  said({
    ...week,
    ...Object.fromEntries(
      ['label', 'note', 'kind'].map((key) => [key, pick(own[key], old[key], week[key])]),
    ),
  }) as PlanWeek;

/**
 * Every technique of the new version and the lifter's own ones; a slot may name either.
 */
function mergedTechniques({ mine, base, theirs }: Versions): JsonRecord[] {
  const byId = (plan: Plan) => new Map(plan.techniques.map((each) => [each['id'], each]));
  const [own, old, fresh] = [byId(mine), byId(base), byId(theirs)];
  return [
    ...theirs.techniques.map((technique) => {
      const kept = own.get(technique['id']);
      return kept !== undefined && !sameJson(kept, old.get(technique['id'])) ? kept : technique;
    }),
    ...mine.techniques.filter(({ id }) => !fresh.has(id)),
  ];
}
