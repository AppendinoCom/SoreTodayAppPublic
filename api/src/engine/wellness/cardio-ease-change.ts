import { blocksOfSegments, type IntervalBlock } from '../cardio/block.js';
import {
  sameSegment,
  segmentSeconds,
  zoneOfEffort,
  type CardioSegment,
} from '../cardio/segment.js';
import { segmentsOfSets } from '../cardio/slot.js';
import { plannedSetsOf } from '../plan/planned-sets.js';
import { applySlotPatch, type JsonRecord } from '../plan/program-day.js';
import { slotIdOf } from '../workout/sheet-types.js';
import type { Patches } from './readiness-undo.js';

/**
 * What easing for Readiness changed in a cardio session, for the line that says so (the app's
 * `cardioEaseChange`, `fixtures/cardio-ease-change.json`).
 */
export interface CardioEaseChange {
  /** The intervals that became one steady part; null when the main part had none. */
  intervals: { rounds: number; seconds: number } | null;
  /** The main part, before and now. */
  secondsBefore: number;
  secondsAfter: number;
  /** The zone it is held at now. */
  zone: number;
}

const mainOf = (segments: readonly CardioSegment[]): CardioSegment[] =>
  segments.filter(({ cardio: { kind } }) => kind !== 'warmup' && kind !== 'cooldown');

const intervalsOf = (segments: readonly CardioSegment[]): IntervalBlock | undefined =>
  blocksOfSegments(segments).find((block) => block.type === 'intervals');

const secondsOf = (segments: readonly CardioSegment[]): number =>
  segments.reduce((sum, segment) => sum + segmentSeconds(segment), 0);

const isSame = (a: readonly CardioSegment[], b: readonly CardioSegment[]): boolean =>
  a.length === b.length && a.every((segment, at) => sameSegment(segment, b[at] as CardioSegment));

export function cardioEaseChange(
  before: readonly CardioSegment[],
  after: readonly CardioSegment[],
): CardioEaseChange | null {
  if (isSame(before, after)) return null;
  const was = mainOf(before);
  const now = mainOf(after);
  if (now.length === 0) return null;
  const gone = intervalsOf(now) === undefined ? intervalsOf(was) : undefined;
  return {
    intervals: gone ? { rounds: gone.rounds, seconds: gone.work.seconds ?? 0 } : null,
    ...{ secondsBefore: secondsOf(was), secondsAfter: secondsOf(now) },
    zone: Math.max(...now.map(({ cardio }) => zoneOfEffort(cardio.effort))),
  };
}

/**
 * The change of the first slot the workout's mark has the earlier sets of; `cardio` are those, by
 * slot id. Null when there is none, or nothing to compare.
 */
export function cardioEaseChangeOf(
  cardio: Patches | undefined,
  slots: readonly JsonRecord[],
): CardioEaseChange | null {
  for (const slot of slots) {
    const groups = cardio?.[slotIdOf(slot)];
    if (groups === undefined) continue;
    const before = segmentsOfSets(plannedSetsOf(applySlotPatch(slot, groups)));
    const after = segmentsOfSets(plannedSetsOf(slot));
    const change = before && after && cardioEaseChange(before, after);
    if (change) return change;
  }
  return null;
}
