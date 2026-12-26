import { withPinnedDefaults } from '../catalog/pinned-defaults.js';
import { isRecord, type JsonRecord, type SlotChangeRef } from '../plan/program-day.js';
import { dayStates, rewriteDay, type SlotFields } from './day-weeks.js';
import { substitutionsOfToday, type FormerIds, type UpdateExercise } from './former-exercises.js';
import { slotOf, type Plan } from './plan.js';

/**
 * The slots of a program that are named after a former id of their exercise, by their id today.
 * The two halves of one exercise are one slot now, so a slot that trains next to the other one in
 * some week keeps its id.
 */
export function formerSlotsOf(plan: Plan, exercises: FormerIds): FormerIds {
  const slots = new Map<string, string>();
  for (const day of plan.days) {
    const ids = new Set(day.slots.map(({ id }) => id));
    for (const [former, now] of exercises) {
      const [old, today] = [`${day.id}.${former}`, `${day.id}.${now}`];
      if (!ids.has(old)) continue;
      const states = [...dayStates(plan, day.id).values()];
      if (states.every((state) => !state.slots.has(old) || !state.slots.has(today)))
        slots.set(old, today);
    }
  }
  return slots;
}

/** The fields with the ids of today; the same object where no former id is among them. */
function fieldsOfToday(fields: SlotFields, exercises: FormerIds): SlotFields {
  const isFormer = (id: unknown) => typeof id === 'string' && exercises.has(id);
  const { exercise, percentOf, subs } = fields;
  const names = [exercise, percentOf, ...(Array.isArray(subs) ? (subs as unknown[]) : [])];
  if (!names.some(isFormer)) return fields;
  const today = (id: unknown) => (isFormer(id) ? exercises.get(id as string) : id);
  return {
    ...fields,
    ...('exercise' in fields && { exercise: today(exercise) }),
    ...('percentOf' in fields && { percentOf: today(percentOf) }),
    ...(Array.isArray(subs) && { subs: substitutionsOfToday(subs, exercises, exercise) }),
  };
}

/**
 * The program as it would be written today: its exercises under the ids of today, the slots
 * `formerSlotsOf` finds joined. What it plans in any week stays the same.
 */
export function withIdsOfToday(plan: Plan, exercises: FormerIds): Plan {
  if (exercises.size === 0) return plan;
  const slots = formerSlotsOf(plan, exercises);
  const today = (id: string) => slots.get(id) ?? id;
  let result = plan;
  for (const { id: dayId } of plan.days) {
    const states = dayStates(plan, dayId);
    let isRenamed = false;
    for (const [week, state] of states) {
      const fields = state.order.map((id) => {
        const before = state.slots.get(id)!;
        const after = fieldsOfToday(before, exercises);
        isRenamed ||= slots.has(id) || after !== before;
        return [today(id), after] as const;
      });
      states.set(week, { ...state, order: state.order.map(today), slots: new Map(fields) });
    }
    if (isRenamed) result = rewriteDay(result, dayId, states);
  }
  return result;
}

type Known = ReadonlyMap<string, UpdateExercise>;

/** The plan with what the exercises say pinned where the lifter's say otherwise. */
export function pinned(plan: Plan, known: Known): Plan {
  const result = withPinnedDefaults(plan, known) as Plan;
  return { ...result, days: result.days.map((day) => ({ ...day, slots: day.slots.map(slotOf) })) };
}

/**
 * The program, still under its former ids, saying itself what it leaves to an exercise that is
 * another one's from now on. The exercise of today may carry another note or other substitutions,
 * and the plan was not updated.
 */
export function withFormerDefaults(plan: Plan, exercises: FormerIds, known: Known): Plan {
  const today = (exercise: UpdateExercise) => ({
    ...exercise,
    subs: substitutionsOfToday(exercise.subs, exercises, exercise.id),
  });
  const before: JsonRecord[] = [];
  const after = new Map<string, UpdateExercise>();
  for (const [former, now] of exercises) {
    const [old, fresh] = [known.get(former), known.get(now)];
    if (old === undefined || fresh === undefined) continue;
    before.push({ ...today(old) });
    after.set(former, today(fresh));
  }
  if (before.length === 0) return plan;
  return { ...pinned({ ...plan, exercises: before }, after), exercises: plan.exercises };
}

/** The exercises with every one of today the lifter has under a former id only. */
export function knownToday(known: Known, exercises: FormerIds): Known {
  const today = [...exercises].flatMap(([former, now]) => {
    const exercise = known.get(former);
    return exercise === undefined ? [] : [[now, { ...exercise, id: now }] as const];
  });
  return new Map([...today, ...known]);
}

/** A swap for the slot and the exercises of today. */
export const changeOfToday = <S extends SlotChangeRef>(
  change: S,
  slots: FormerIds,
  exercises: FormerIds,
): S => ({
  ...change,
  slotId: slots.get(change.slotId) ?? change.slotId,
  patch: change.patch && fieldsOfToday(change.patch, exercises),
});

/**
 * The lifter's swaps on a program whose slots now say more themselves: a swap to another exercise
 * takes off what `after` says about the old one and `before` left to the exercise, and whose
 * maximum its percentages newly count from.
 */
export function withoutPinsOfSwapped<S extends SlotChangeRef>(
  changes: readonly S[],
  before: Plan,
  after: Plan,
): S[] {
  const slotsOf = (plan: Plan) =>
    new Map<string, JsonRecord>(
      plan.days.flatMap(({ slots }) => slots).map((slot) => [slot.id, slot]),
    );
  const [old, fresh] = [slotsOf(before), slotsOf(after)];
  return changes.map((change) => {
    const { patch, slotId } = change;
    if (!patch || patch['exercise'] === null || patch['exercise'] === undefined) return change;
    const taken = ['note', 'subs', 'percentOf'].filter(
      (key) =>
        !(key in patch) &&
        old.get(slotId)?.[key] === undefined &&
        fresh.get(slotId)?.[key] !== undefined,
    );
    return {
      ...change,
      patch: { ...patch, ...Object.fromEntries(taken.map((key) => [key, null])) },
    };
  });
}

/**
 * A stored document with the ids of today wherever it names an exercise, or a slot, by a former
 * one, as a value or as a key.
 */
export function documentOfToday(json: unknown, ids: FormerIds): unknown {
  if (typeof json === 'string') return ids.get(json) ?? json;
  if (Array.isArray(json)) return json.map((each) => documentOfToday(each, ids));
  if (!isRecord(json)) return json;
  return Object.fromEntries(
    Object.entries(json).map(([key, value]) => [
      ids.get(key) ?? key,
      key === 'subs' && Array.isArray(value)
        ? substitutionsOfToday(value, ids, json['exercise'])
        : documentOfToday(value, ids),
    ]),
  );
}
