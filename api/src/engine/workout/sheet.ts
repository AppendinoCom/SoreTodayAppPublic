import { plannedSetsOf, type PlannedSet } from '../plan/planned-sets.js';
import type { JsonRecord } from '../plan/program-day.js';
import { KNOWN_SET_TYPES, setTypeOrder } from '../set-types.js';
import { orderSheets } from './sheet-order.js';
import {
  slotIdOf,
  type DoneExercise,
  type DoneSet,
  type SheetExercise,
  type SheetLine,
} from './sheet-types.js';

/** The kinds a workout may show: the known ones, then any a newer app logged. */
function kindsOf(sets: readonly DoneSet[], extra: Readonly<Record<string, number>>): string[] {
  const others = [...sets.map((set) => set.type), ...Object.keys(extra)].filter(
    (type) => !(KNOWN_SET_TYPES as readonly string[]).includes(type),
  );
  return [...KNOWN_SET_TYPES, ...new Set(others)];
}

/** Where the sets beyond the plan go: after the last of their kind, else after the kinds before. */
function placeAfter(lines: readonly SheetLine[], type: string): number {
  const ofKind = lines.findLastIndex((line) => line.type === type);
  if (ofKind >= 0) return ofKind + 1;
  return lines.findLastIndex((line) => setTypeOrder(line.type) <= setTypeOrder(type)) + 1;
}

interface LineSource<S extends DoneSet> {
  planned: readonly PlannedSet[];
  logged: readonly S[];
  extraSets: Readonly<Record<string, number>>;
  removedSets: Readonly<Record<string, readonly number[]>>;
}

/**
 * The planned sets in plan order, each kind followed by the sets beyond the plan: the ones added
 * and any logged past those. Sets taken out of the workout are left out.
 */
export function linesOf<S extends DoneSet>(source: LineSource<S>): SheetLine<S>[] {
  const { planned, logged, extraSets, removedSets } = source;
  const isRemoved = (type: string, index: number) => removedSets[type]?.includes(index) ?? false;
  const line = (type: string, index: number, plan: PlannedSet | null, extra: boolean) => ({
    ...{ type, index, planned: plan, extra },
    logged: logged.find((set) => set.type === type && set.index === index) ?? null,
  });
  const counts = new Map<string, number>();
  const lastPlanned = new Map<string, PlannedSet>();
  const lines: SheetLine<S>[] = [];
  for (const set of planned) {
    const index = counts.get(set.type) ?? 0;
    counts.set(set.type, index + 1);
    lastPlanned.set(set.type, set);
    if (!isRemoved(set.type, index)) lines.push(line(set.type, index, set, false));
  }
  for (const type of kindsOf(logged, extraSets)) {
    const base = counts.get(type) ?? 0;
    const beyond = logged.filter((set) => set.type === type).map((set) => set.index + 1);
    const count = Math.max(base + (extraSets[type] ?? 0), ...beyond);
    const added = Array.from({ length: Math.max(0, count - base) }, (_, i) => base + i)
      .filter((index) => !isRemoved(type, index))
      .map((index) => line(type, index, lastPlanned.get(type) ?? null, true));
    lines.splice(placeAfter(lines, type), 0, ...added);
  }
  return lines;
}

/** An exercise nothing was done in yet. */
const UNTOUCHED = {
  ...{ skipped: false, completedAt: null, extraSets: {}, removedSets: {} },
  sets: [],
} as const;

function sheetOf<S extends DoneSet>(
  exerciseId: string,
  {
    slot = null,
    slotId = null,
    done = UNTOUCHED,
  }: {
    slot?: JsonRecord | null;
    slotId?: string | null;
    done?: Omit<DoneExercise<S>, 'exerciseId' | 'slotId'> | undefined;
  },
): SheetExercise<S> {
  // Not to what is left of a slot's earlier exercise after a swap.
  const takesSets = slot !== null || slotId === null;
  const extraSets = (takesSets && done.extraSets) || {};
  const removedSets = done.removedSets ?? {};
  const { skipped, completedAt, sets } = done;
  return {
    exerciseId,
    slot,
    slotId: slot === null ? slotId : slotIdOf(slot),
    swapped: slot !== null && exerciseId !== slot['exercise'],
    ...{ skipped, completedAt, extraSets, removedSets },
    lines: linesOf({
      planned: slot === null ? [] : plannedSetsOf(slot),
      logged: sets,
      ...{ extraSets, removedSets },
    }),
  };
}

/**
 * A workout lined up against its plan (the app's `buildWorkoutSheets`): one entry per planned slot,
 * then whatever was trained outside the plan, unless the lifter put them in an order of their own.
 * The exercise of a slot is the last one the workout has for it, so a swap takes the slot's place;
 * what was logged before the swap follows it as an entry of its own.
 */
export function buildWorkoutSheets<S extends DoneSet>(
  slots: readonly JsonRecord[],
  exercises: readonly DoneExercise<S>[],
  order: readonly string[] | null = null,
): SheetExercise<S>[] {
  const slotIds = new Set(slots.map(slotIdOf));
  const planned = slots.flatMap((slot) => {
    const done = exercises.filter((exercise) => exercise.slotId === slotIdOf(slot));
    const current = done.at(-1);
    const earlier = done.slice(0, -1).filter((exercise) => exercise.sets.length > 0);
    return [
      sheetOf<S>(current?.exerciseId ?? String(slot['exercise'] ?? ''), { slot, done: current }),
      ...earlier.map((before) =>
        sheetOf<S>(before.exerciseId, { slotId: slotIdOf(slot), done: before }),
      ),
    ];
  });
  const outside = exercises
    .filter((exercise) => exercise.slotId === null || !slotIds.has(exercise.slotId))
    .map((exercise) =>
      sheetOf<S>(exercise.exerciseId, { slotId: exercise.slotId, done: exercise }),
    );
  return orderSheets([...planned, ...outside], order);
}
