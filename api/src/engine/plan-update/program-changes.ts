import type { JsonRecord } from '../plan/program-day.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import { sameJson } from '../plan/slot-sets.js';
import type { UpdateExercise } from './former-exercises.js';
import {
  trainedDay,
  weeksIn,
  writtenSet,
  type PlanSlot,
  type RunPlan,
  type TrainedDay,
} from './plan.js';

/**
 * What of a planned exercise reads differently, in the order it is told. `reps`, `effort` and
 * `percent` are of every working set; `technique` is the technique after the last set, or the sets
 * it is made of; `other` the place in the day, the superset and how a set is logged.
 */
export const PLAN_CHANGE_FIELDS = [
  'added',
  'removed',
  'exercise',
  'reps',
  'effort',
  'percent',
  'warmups',
  'rest',
  'technique',
  'substitutions',
  'note',
  'other',
] as const;
export type PlanChangeField = (typeof PLAN_CHANGE_FIELDS)[number];

type Value = string | number | null;

/** One thing that reads differently after a program changed, with every week it is so in. */
export interface PlanChange {
  field: PlanChangeField;
  dayName: string;
  slotId: string;
  /**
   * The exercise by name, as trained before the change, in the last week the slot is in: a swap
   * holds from its week on. An added one as planned now.
   */
  exercise: string;
  /** The weeks from 1, in order; 1 alone in a program without weeks. */
  weeks: number[];
  /**
   * What it said and says now: one value per working set for reps and percent (a label) and effort
   * (a RIR), null for a set without a target; the number of the warm-ups; the names of the
   * substitutions; one text for anything else, none where there is nothing to say.
   */
  from: Value[];
  to: Value[];
}

type Known = ReadonlyMap<string, UpdateExercise>;

/** The exercises as the lifter has them before the update and after it. */
export interface KnownExercises {
  before: Known;
  after: Known;
}

/**
 * Everything of the planned exercises that reads differently in `after` than in `before`, in the
 * order of the plan and with the lifter's swaps on both (the app's `planChanges`). Weeks only one
 * of them has are not compared. An exercise goes by its new name; one that is only renamed is no
 * other exercise.
 */
export function planChanges(before: RunPlan, after: RunPlan, known: KnownExercises): PlanChange[] {
  const comparison = createComparison(known);
  const count = Math.min(weeksIn(before.plan).length, weeksIn(after.plan).length);
  const dayIds = new Set([...after.plan.days, ...before.plan.days].map(({ id }) => id));
  for (const dayId of dayIds)
    for (let week = 1; week <= count; week++)
      comparison.compareDay(week, trainedDay(before, week, dayId), trainedDay(after, week, dayId));
  return comparison.changes();
}

const workingOf = (slot: PlanSlot): JsonRecord[] =>
  plannedSetsOf(slot).filter(({ type }) => type === 'working');

/** One value per working set. */
const ofSets = (slot: PlanSlot, key: string): Value[] =>
  workingOf(slot).map((set) => (set[key] ?? null) as Value);

/**
 * Nothing where no set has a value: a slot without percentages says the same about them however
 * many sets it has.
 */
const said = (values: Value[]): Value[] => (values.every((value) => value === null) ? [] : values);

const warmupsOf = (slot: PlanSlot): JsonRecord[] =>
  plannedSetsOf(slot).filter(({ type }) => type === 'warmup');

const restOf = (slot: PlanSlot): unknown[] => {
  const rests = ofSets(slot, 'rest');
  // One rest for all sets is the same however many sets there are.
  const isOne = new Set(rests).size === 1;
  return [slot['restNote'], slot['supersetRest'], ...(isOne ? rests.slice(0, 1) : rests)];
};

const techniqueOf = (slot: PlanSlot): unknown[] => [
  slot['technique'],
  ...plannedSetsOf(slot)
    .filter(({ type }) => type !== 'warmup' && type !== 'working')
    .map(writtenSet),
];

/** What of a working set the other fields tell. */
const TOLD: ReadonlySet<string> = new Set(['type', 'reps', 'rir', 'percent', 'rest']);

/** The rest of what a slot says, without what the other fields tell. */
const otherOf = (slot: PlanSlot): unknown[] => [
  ...['input', 'superset', 'progression', 'choices', 'percentOf'].map((key) => slot[key]),
  ...workingOf(slot)
    .map((set) => Object.entries(set).filter(([key]) => !TOLD.has(key)))
    .filter((more) => more.length > 0)
    .map((more) => Object.fromEntries(more)),
];

const listOf = (value: unknown): Value[] =>
  Array.isArray(value) ? (value as Value[]) : value === undefined ? [] : [value as Value];

type Told = Pick<PlanChange, 'field' | 'from' | 'to'>;

/** What the exercises say, before the update and after it. */
interface Words {
  nameOf(id: string): string;
  /** The names of what can stand in for the exercise of the slot. */
  substitutes(slot: PlanSlot, time: keyof KnownExercises): string[];
  note(slot: PlanSlot, time: keyof KnownExercises): string;
}

function wordsOf(known: KnownExercises): Words {
  const nameOf = (id: string): string =>
    (known.after.get(id) ?? known.before.get(id))?.name.trim() ?? id;
  return {
    nameOf,
    substitutes: (slot, time) => {
      const own = slot['subs'] as string[] | undefined;
      return (own ?? known[time].get(slot.exercise)?.subs ?? []).map(nameOf);
    },
    note: (slot, time) => String(slot['note'] ?? known[time].get(slot.exercise)?.note ?? '').trim(),
  };
}

const NOTHING = { from: [], to: [] };

/** Everything the slot says otherwise. */
function slotDifferences(old: PlanSlot, fresh: PlanSlot, words: Words): Told[] {
  const found: Told[] = [];
  const compare = (
    field: PlanChangeField,
    from: unknown,
    to: unknown,
    told: Omit<Told, 'field'> = { from: listOf(from), to: listOf(to) },
  ): void => {
    if (!sameJson(from, to)) found.push({ field, ...told });
  };
  const ofBoth = (field: PlanChangeField, key: string) =>
    compare(field, said(ofSets(old, key)), said(ofSets(fresh, key)));
  const [wereWarmups, warmups] = [warmupsOf(old), warmupsOf(fresh)];
  const rests = { from: listOf(old['restNote']), to: listOf(fresh['restNote']) };
  compare('exercise', words.nameOf(old.exercise), words.nameOf(fresh.exercise));
  ofBoth('reps', 'reps');
  ofBoth('effort', 'rir');
  ofBoth('percent', 'percent');
  compare('substitutions', words.substitutes(old, 'before'), words.substitutes(fresh, 'after'));
  compare('note', words.note(old, 'before'), words.note(fresh, 'after'));
  compare('warmups', wereWarmups, warmups, { from: [wereWarmups.length], to: [warmups.length] });
  compare('rest', restOf(old), restOf(fresh), rests);
  compare('technique', techniqueOf(old), techniqueOf(fresh), NOTHING);
  compare('other', otherOf(old), otherOf(fresh), NOTHING);
  return found;
}

/** Everything a day of one week has otherwise, slot by slot in the order of the new day. */
function dayDifferences(
  old: ReadonlyMap<string, PlanSlot>,
  fresh: ReadonlyMap<string, PlanSlot>,
  words: Words,
): (Told & { slotId: string })[] {
  const removed = [...old.keys()].filter((id) => !fresh.has(id));
  const stayed = [...old.keys()].filter((id) => fresh.has(id));
  const now = [...fresh.keys()].filter((id) => old.has(id));
  return [
    ...[...fresh].flatMap(([slotId, slot]) => {
      const was = old.get(slotId);
      if (was === undefined) return [{ slotId, field: 'added' as const, ...NOTHING }];
      return slotDifferences(was, slot, words).map((told) => ({ slotId, ...told }));
    }),
    ...removed.map((slotId) => ({ slotId, field: 'removed' as const, ...NOTHING })),
    ...now
      .filter((slotId, index) => stayed[index] !== slotId)
      .map((slotId) => ({ slotId, field: 'other' as const, ...NOTHING })),
  ];
}

const slotsById = (day: TrainedDay | null): Map<string, PlanSlot> =>
  new Map((day?.slots ?? []).map((slot) => [slot.id, slot]));

function createComparison(known: KnownExercises) {
  const words = wordsOf(known);
  const found: PlanChange[] = [];
  /** What each slot trains in the last week compared so far. */
  const exerciseOf = new Map<string, string>();
  /** Adds the change, or its week to the same change of another week. */
  const add = (change: Omit<PlanChange, 'exercise' | 'weeks'>, week: number): void => {
    const textOf = ({ field, slotId, from, to }: typeof change) => [field, slotId, from, to];
    const same = found.find((each) => sameJson(textOf(each), textOf(change)));
    if (same === undefined) found.push({ ...change, exercise: '', weeks: [week] });
    else if (!same.weeks.includes(week)) same.weeks.push(week);
  };
  return {
    compareDay: (week: number, before: TrainedDay | null, after: TrainedDay | null): void => {
      const [old, fresh] = [slotsById(before), slotsById(after)];
      for (const slot of [...fresh.values(), ...old.values()])
        exerciseOf.set(slot.id, words.nameOf(slot.exercise));
      const dayName = (after ?? before)!.name;
      for (const told of dayDifferences(old, fresh, words)) add({ ...told, dayName }, week);
    },
    /** By exercise in the order they were met, each field by itself. */
    changes: (): PlanChange[] => {
      const slots = [...new Set(found.map(({ slotId }) => slotId))];
      const rank = ({ slotId, field }: PlanChange) =>
        slots.indexOf(slotId) * PLAN_CHANGE_FIELDS.length + PLAN_CHANGE_FIELDS.indexOf(field);
      return found
        .map((change) => ({ ...change, exercise: exerciseOf.get(change.slotId)! }))
        .sort((a, b) => rank(a) - rank(b));
    },
  };
}
