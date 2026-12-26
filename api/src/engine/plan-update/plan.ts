import { percentLabel, percentOf } from '../loads/percent-target.js';
import { plannedSetsOf, type PlannedSet } from '../plan/planned-sets.js';
import {
  isRecord,
  records,
  resolveProgramDay,
  resolveRunDay,
  type JsonRecord,
  type SlotChangeRef,
} from '../plan/program-day.js';
import { repRangeOf } from '../plan/rep-target.js';
import { sameJson } from '../plan/slot-sets.js';
import { weekKindOf } from '../plan/week-kind.js';

/**
 * A program in one form, whoever wrote it: what the app's model leaves when it reads a document
 * and writes it back. Two versions of a plan are only comparable that way.
 */

export type PlanSlot = JsonRecord & { id: string; exercise: string };

export type PlanDay = JsonRecord & { id: string; name: string; slots: PlanSlot[] };

export type PlanWeek = JsonRecord & {
  dayNames: Record<string, string>;
  order: Record<string, string[]>;
  patches: Record<string, JsonRecord>;
};

export type Plan = JsonRecord & {
  id: string;
  name: string;
  techniques: JsonRecord[];
  exercises: JsonRecord[];
  days: PlanDay[];
  weeks: PlanWeek[];
  schedule: JsonRecord[];
};

const isPresent = (value: unknown): boolean => value !== null && value !== undefined;

/** The fields that say something. */
export const said = (json: JsonRecord): JsonRecord =>
  Object.fromEntries(Object.entries(json).filter(([, value]) => isPresent(value)));

const omit = (json: JsonRecord, ...keys: string[]): JsonRecord =>
  Object.fromEntries(Object.entries(json).filter(([key]) => !keys.includes(key)));

/** `08-10` as `8-10`; words stay as they are. */
function repsText(raw: unknown): string {
  const range = repRangeOf(raw);
  if (range === null) return String(raw).trim();
  return range.min === range.max ? String(range.min) : `${range.min}-${range.max}`;
}

function setOf(set: PlannedSet): PlannedSet {
  const { reps, percent, ...rest } = set;
  const target = percentOf(percent);
  return {
    ...said(rest),
    type: set.type,
    ...(isPresent(reps) && { reps: repsText(reps) }),
    ...(target !== null && { percent: percentLabel(target) }),
  };
}

/** A set as the app writes it: a working set does not say its kind. */
export const writtenSet = ({ type, ...set }: PlannedSet): JsonRecord =>
  type === 'working' ? set : { type, ...set };

/** Runs of identical sets are written once with a repeat count. */
function writtenRuns(sets: readonly JsonRecord[]): JsonRecord[] {
  const runs: { set: JsonRecord; count: number }[] = [];
  for (const set of sets) {
    const last = runs.at(-1);
    if (last !== undefined && sameJson(last.set, set)) last.count += 1;
    else runs.push({ set, count: 1 });
  }
  return runs.map(({ set, count }) => (count > 1 ? { x: count, ...set } : set));
}

/**
 * Warm-ups, working sets and what extends the last of them in a list each; one list where they
 * are mixed in another order.
 */
function writtenSets(sets: readonly PlannedSet[]): JsonRecord {
  const from = (index: number) => (index < 0 ? sets.length : index);
  const warmups = from(sets.findIndex(({ type }) => type !== 'warmup'));
  const working = from(sets.findIndex(({ type }, at) => at >= warmups && type !== 'working'));
  const extensions = sets.slice(working);
  if (extensions.some(({ type }) => type === 'warmup' || type === 'working'))
    return { sets: writtenRuns(sets.map(writtenSet)) };
  const lists = {
    warmups: writtenRuns(sets.slice(0, warmups).map((set) => omit(set, 'type'))),
    sets: writtenRuns(sets.slice(warmups, working).map(writtenSet)),
    extensions: writtenRuns(extensions.map(writtenSet)),
  };
  return Object.fromEntries(Object.entries(lists).filter(([, list]) => list.length > 0));
}

export const SET_LISTS: ReadonlySet<string> = new Set(['warmups', 'sets', 'extensions']);

export function slotOf(json: JsonRecord): PlanSlot {
  const slot = said(omit(json, ...SET_LISTS));
  if (slot['input'] === 'numeric') delete slot['input'];
  return {
    ...slot,
    ...writtenSets(plannedSetsOf(json).map(setOf)),
    id: String(json['id']),
    exercise: String(json['exercise']),
  };
}

function dayOf(json: JsonRecord): PlanDay {
  const day = said(json);
  if (day['progression'] === 'none') delete day['progression'];
  if (typeof day['note'] !== 'string' || day['note'].trim() === '') delete day['note'];
  return {
    ...day,
    id: String(json['id']),
    name: String(json['name']),
    slots: records(json['slots']).map(slotOf),
  };
}

const recordOf = <T>(value: unknown): Record<string, T> =>
  (isRecord(value) ? value : {}) as Record<string, T>;

const weekOf = (json: JsonRecord): PlanWeek => ({
  ...said(json),
  dayNames: recordOf<string>(json['dayNames']),
  order: recordOf<string[]>(json['order']),
  patches: recordOf<JsonRecord>(json['patches']),
});

export const planOf = (document: JsonRecord): Plan => ({
  ...said(omit(document, 'schema')),
  id: String(document['id']),
  name: String(document['name']),
  techniques: records(document['techniques']).map(said),
  exercises: records(document['exercises']),
  days: records(document['days']).map(dayOf),
  weeks: records(document['weeks']).map(weekOf),
  schedule: records(document['schedule']).map(said),
});

const isEmpty = (value: unknown): boolean =>
  Array.isArray(value)
    ? value.length === 0
    : isRecord(value)
      ? Object.keys(value).length === 0
      : !isPresent(value);

/** The parts that have something in them. */
const filled = (json: JsonRecord, keys: readonly string[]): JsonRecord =>
  Object.fromEntries(
    Object.entries(json).filter(([key, value]) => !keys.includes(key) || !isEmpty(value)),
  );

function weekDocument(week: PlanWeek): JsonRecord {
  const written = filled(week, ['label', 'note', 'kind', 'dayNames', 'order', 'patches']);
  // A plain week says so only where its label would say otherwise.
  const saysPlain = week['kind'] === 'normal' && weekKindOf(omit(week, 'kind')) === 'normal';
  return saysPlain ? omit(written, 'kind') : written;
}

/** A day as it is stored, which is also the shape of a routine. */
export const dayDocument = (day: PlanDay): JsonRecord & { id: string; name: string } => ({
  ...filled(day, ['slots']),
  id: day.id,
  name: day.name,
});

/** The plan as it is stored: without its exercises, which are rows of their own. */
export const documentOf = (plan: Plan): JsonRecord & { id: string; name: string } => ({
  schema: 3,
  ...filled(omit(plan, 'exercises'), Object.keys(plan)),
  id: plan.id,
  name: plan.name,
  days: plan.days.map(dayDocument),
  ...(plan.weeks.length > 0 && { weeks: plan.weeks.map(weekDocument) }),
});

/** A program without weeks is one week repeated. */
export const weeksIn = (plan: Plan): number[] =>
  Array.from({ length: Math.max(1, plan.weeks.length) }, (_, index) => index + 1);

export const dayIn = (plan: Plan, dayId: string): PlanDay | undefined =>
  plan.days.find((day) => day.id === dayId);

export interface TrainedDay {
  name: string;
  slots: PlanSlot[];
}

/** The day as the plan has it in a week. */
export function plannedDay(plan: Plan, week: number, dayId: string): TrainedDay | null {
  const day = resolveProgramDay(plan, week, dayId);
  return day && { name: day.name, slots: day.slots.map(slotOf) };
}

/** A program as the lifter trains it: its plan with their swaps on it, in one cycle of the run. */
export interface RunPlan<S extends SlotChangeRef = SlotChangeRef> {
  plan: Plan;
  swaps: readonly S[];
  cycle: number;
}

/** The day as it is trained in a week; null when the program has no such day. */
export function trainedDay(run: RunPlan, week: number, dayId: string): TrainedDay | null {
  const at = { cycle: run.cycle, weekNumber: week, dayId };
  const day = resolveRunDay(run.plan, run.swaps, at);
  return day && { name: day.name, slots: day.slots.map(slotOf) };
}
