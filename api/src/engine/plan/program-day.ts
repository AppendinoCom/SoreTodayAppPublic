/**
 * The plan of a program day, as the app resolves it (`app/lib/domain/program_resolver.dart`):
 * the base day with a week's slot order, day name and slot patches, then the lifter's own slot
 * changes in force on that day. Documents are plain JSON; only the frame the rules need is read.
 */

import { applySetEdits, setEditsKey } from './set-edits.js';

export type JsonRecord = Record<string, unknown>;

export interface SlotChangeRef {
  slotId: string;
  cycle: number;
  weekNumber: number;
  dayId: string;
  patch: JsonRecord | null;
  /** ISO moment or null. */
  changedAt: string | null;
}

export interface ResolvedDay {
  id: string;
  name: string;
  progression?: unknown;
  /** The program's own effort tracking (`on`/`off`), when it sets one. */
  effort?: unknown;
  slots: JsonRecord[];
}

export const records = (value: unknown): JsonRecord[] =>
  Array.isArray(value) ? value.filter((item): item is JsonRecord => isRecord(item)) : [];

export function isRecord(value: unknown): value is JsonRecord {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

/** The days of a program document, in their order. */
export function programDays(program: JsonRecord): JsonRecord[] {
  return records(program['days']);
}

/** A program without weeks is one week repeated. */
export function weekCount(program: JsonRecord): number {
  return Math.max(1, records(program['weeks']).length);
}

/**
 * Applies a JSON merge patch of slot fields; `null` removes a field. Id and weeks stay. Set edits
 * under `setEdits` are then laid over the slot's own sets (see `applySetEdits`).
 */
export function applySlotPatch(slot: JsonRecord, patch: JsonRecord | null | undefined): JsonRecord {
  if (!patch || Object.keys(patch).length === 0) return slot;
  const result: JsonRecord = { ...slot };
  for (const [key, value] of Object.entries(patch)) {
    if (key === 'id' || key === 'weeks' || key === setEditsKey) continue;
    if (value === null) delete result[key];
    else result[key] = value;
  }
  const edits = patch[setEditsKey];
  return Array.isArray(edits) ? applySetEdits(result, edits) : result;
}

/** Whether a slot is trained in the week (from 1). */
export function isInWeek(slot: JsonRecord, week: number): boolean {
  const weeks = slot['weeks'];
  return !Array.isArray(weeks) || weeks.includes(week);
}

function ordered(slots: JsonRecord[], order: unknown): JsonRecord[] {
  if (!Array.isArray(order)) return slots;
  const rank = new Map(order.map((id, index) => [String(id), index]));
  return slots
    .map((slot, index) => ({ slot, index }))
    .sort(
      (a, b) =>
        (rank.get(String(a.slot['id'])) ?? order.length) -
          (rank.get(String(b.slot['id'])) ?? order.length) || a.index - b.index,
    )
    .map(({ slot }) => slot);
}

/** The day a program prescribes for `dayId` in week `weekNumber` (from 1), or null if no such day. */
export function resolveProgramDay(
  program: JsonRecord,
  weekNumber: number,
  dayId: string,
): ResolvedDay | null {
  const day = programDays(program).find((d) => d['id'] === dayId);
  if (day === undefined) return null;
  const weeks = records(program['weeks']);
  const week = weekNumber >= 1 && weekNumber <= weeks.length ? weeks[weekNumber - 1] : undefined;
  const pick = (field: string): JsonRecord =>
    isRecord(week?.[field]) ? (week[field] as JsonRecord) : {};
  const present = records(day['slots']).filter((slot) => isInWeek(slot, weekNumber));
  const patches = pick('patches');
  const name = pick('dayNames')[dayId];
  return {
    id: dayId,
    name: typeof name === 'string' ? name : String(day['name'] ?? ''),
    ...(day['progression'] !== undefined && { progression: day['progression'] }),
    ...(program['effort'] !== undefined && { effort: program['effort'] }),
    slots: ordered(present, pick('order')[dayId]).map((slot) =>
      applySlotPatch(
        slot,
        isRecord(patches[String(slot['id'])]) ? (patches[String(slot['id'])] as JsonRecord) : null,
      ),
    ),
  };
}

type Rank = [number, number, number];

const compareRanks = (a: Rank, b: Rank): number => a[0] - b[0] || a[1] - b[1] || a[2] - b[2];

interface RunDay {
  cycle: number;
  weekNumber: number;
  dayId: string;
}

/** The lifter's change in force for each slot on a day of the run: the latest one started by then. */
export function activeSlotChanges(
  program: JsonRecord,
  changes: readonly SlotChangeRef[],
  at: RunDay,
): Map<string, SlotChangeRef> {
  const dayIndex = new Map(programDays(program).map((d, index) => [String(d['id']), index]));
  const rank = (c: RunDay): Rank => [c.cycle, c.weekNumber, dayIndex.get(c.dayId) ?? 0];
  const now = rank(at);
  const active = new Map<string, SlotChangeRef>();
  for (const change of changes) {
    if (compareRanks(rank(change), now) > 0) continue;
    const current = active.get(change.slotId);
    if (current === undefined || !isBefore(change, current, rank))
      active.set(change.slotId, change);
  }
  return active;
}

/** The day of a run with the lifter's changes on top. */
export function resolveRunDay(
  program: JsonRecord,
  changes: readonly SlotChangeRef[],
  at: RunDay,
): ResolvedDay | null {
  const day = resolveProgramDay(program, at.weekNumber, at.dayId);
  if (day === null || changes.length === 0) return day;
  const active = activeSlotChanges(program, changes, at);
  return {
    ...day,
    slots: day.slots.map((slot) => applySlotPatch(slot, active.get(String(slot['id']))?.patch)),
  };
}

function isBefore(a: SlotChangeRef, b: SlotChangeRef, rank: (c: SlotChangeRef) => Rank): boolean {
  const byPosition = compareRanks(rank(a), rank(b));
  if (byPosition !== 0) return byPosition < 0;
  return a.changedAt !== null && b.changedAt !== null && a.changedAt < b.changedAt;
}
