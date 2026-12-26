import { plannedSetsOf, type PlannedSet } from './planned-sets.js';
import type { JsonRecord } from './program-day.js';

/** Writing the sets of a slot back into its document, as the app does (`Slot.toJson`). */

const EXTENSION_TEMPLATES: Readonly<Record<string, JsonRecord>> = {
  drop: { weightChange: '-25%' },
  hold: { holdSeconds: 30 },
};

const isWarmup = (set: PlannedSet) => set.type === 'warmup';
const isWorking = (set: PlannedSet) => set.type === 'working';

/** Whether two JSON values say the same, whatever the order of their fields. */
export function sameJson(a: unknown, b: unknown): boolean {
  if (a === b) return true;
  if (typeof a !== 'object' || typeof b !== 'object' || a === null || b === null) return false;
  if (Array.isArray(a) !== Array.isArray(b)) return false;
  const [left, right] = [a as JsonRecord, b as JsonRecord];
  const keys = Object.keys(left);
  return (
    keys.length === Object.keys(right).length &&
    keys.every((key) => sameJson(left[key], right[key]))
  );
}

/** Runs of identical sets are written once with a repeat count `x`; `working` is not named. */
function encode(sets: readonly PlannedSet[], unnamed: string): JsonRecord[] {
  const runs: { set: JsonRecord; count: number }[] = [];
  for (const { type, ...rest } of sets) {
    const set = type === unnamed ? rest : { type, ...rest };
    const last = runs.at(-1);
    if (last !== undefined && sameJson(last.set, set)) last.count += 1;
    else runs.push({ set, count: 1 });
  }
  return runs.map(({ set, count }) => (count > 1 ? { x: count, ...set } : set));
}

const SET_LISTS: ReadonlySet<string> = new Set(['warmups', 'sets', 'extensions']);

/** The slot with other sets: warm-ups first, then working sets, then the extensions. */
export function withSets(slot: JsonRecord, sets: readonly PlannedSet[]): JsonRecord {
  const rest = Object.fromEntries(Object.entries(slot).filter(([key]) => !SET_LISTS.has(key)));
  const warmups = encode(sets.filter(isWarmup), 'warmup');
  const working = encode(sets.filter(isWorking), 'working');
  const extensions = encode(
    sets.filter((set) => !isWarmup(set) && !isWorking(set)),
    'working',
  );
  return {
    ...rest,
    ...(warmups.length > 0 && { warmups }),
    ...(working.length > 0 && { sets: working }),
    ...(extensions.length > 0 && { extensions }),
  };
}

/** One more set of a kind, like the last of it; a first one starts from what that kind needs. */
export function withAddedSet(slot: JsonRecord, type: string): JsonRecord {
  const sets = plannedSetsOf(slot);
  const last = sets.findLast((set) => set.type === type);
  return withSets(slot, [...sets, last ?? { ...EXTENSION_TEMPLATES[type], type }]);
}

/** The slot without the last set of a kind. */
export function withoutLastSet(slot: JsonRecord, type: string): JsonRecord {
  const sets = plannedSetsOf(slot);
  const last = sets.findLastIndex((set) => set.type === type);
  return last < 0
    ? slot
    : withSets(
        slot,
        sets.filter((_, index) => index !== last),
      );
}
