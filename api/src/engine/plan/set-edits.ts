/**
 * Set edits of a lasting slot change, as the app applies them (`app/lib/domain/plan/set_edits.dart`):
 * changes to a slot's sets that each week of a program lays over its own planned sets, instead of
 * replacing them with one week's list.
 */

import { plannedSetsOf } from './planned-sets.js';

type JsonRecord = Record<string, unknown>;

/** The slot-patch key holding set edits. */
export const setEditsKey = 'setEdits';

const isRecord = (value: unknown): value is JsonRecord =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

const same = (a: unknown, b: unknown): boolean => JSON.stringify(a) === JSON.stringify(b);

const positionsOf = (sets: JsonRecord[], kind: unknown): number[] =>
  sets.flatMap((set, index) => (set['type'] === kind ? [index] : []));

/**
 * The value a week's set takes: a RIR target moves by the change's step (never below 0), is turned
 * off everywhere, or set where the week has none; any other field takes the new value only where
 * the week planned what the day of the change did.
 */
function fieldValue(field: string, value: unknown, from: unknown, to: unknown): unknown {
  if (field !== 'rir') return same(value, from) ? to : value;
  if (to === null || to === undefined) return null;
  if (from === null || from === undefined || value === null || value === undefined)
    return value ?? to;
  if (typeof value !== 'number' || typeof from !== 'number' || typeof to !== 'number') return value;
  return Math.max(0, value + (to - from));
}

function setField(sets: JsonRecord[], edit: JsonRecord): JsonRecord[] {
  const positions = positionsOf(sets, edit['kind']);
  const index = edit['index'];
  const field = edit['field'];
  if (typeof index !== 'number' || index >= positions.length || typeof field !== 'string')
    return sets;
  const at = positions[index]!;
  const set = { ...sets[at]! };
  const value = fieldValue(field, set[field] ?? null, edit['from'] ?? null, edit['to'] ?? null);
  if (value === null) delete set[field];
  else set[field] = value;
  return sets.map((current, i) => (i === at ? set : current));
}

function add(sets: JsonRecord[], edit: JsonRecord): JsonRecord[] {
  const kind = edit['kind'];
  const positions = positionsOf(sets, kind);
  const given = edit['set'];
  let set: JsonRecord;
  if (positions.length > 0 && edit['copiesLast'] === true) set = { ...sets[positions.at(-1)!]! };
  else if (isRecord(given)) set = { ...given, type: kind };
  else return sets;
  const at =
    positions.length > 0
      ? positions.at(-1)! + 1
      : kind === 'warmup'
        ? 0
        : kind === 'working'
          ? positionsOf(sets, 'warmup').length
          : sets.length;
  return [...sets.slice(0, at), set, ...sets.slice(at)];
}

function remove(sets: JsonRecord[], kind: unknown): JsonRecord[] {
  const last = positionsOf(sets, kind).at(-1);
  return last === undefined ? sets : sets.filter((_, i) => i !== last);
}

/** The slot with `edits` laid over its own sets, written as one typed list under `sets`. */
export function applySetEdits(slot: JsonRecord, edits: unknown[]): JsonRecord {
  let sets: JsonRecord[] = plannedSetsOf(slot);
  for (const edit of edits.filter(isRecord)) {
    if (edit['op'] === 'set') sets = setField(sets, edit);
    else if (edit['op'] === 'add') sets = add(sets, edit);
    else if (edit['op'] === 'remove') sets = remove(sets, edit['kind']);
  }
  const result: JsonRecord = { ...slot, sets };
  delete result['warmups'];
  delete result['extensions'];
  return result;
}
