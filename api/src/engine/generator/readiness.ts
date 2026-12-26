import type { JsonRecord } from '../plan/program-day.js';
import { plannedSetsOf, type PlannedSet } from '../plan/planned-sets.js';
import { withSets } from '../plan/slot-sets.js';
import type { ReadinessEase } from '../tips/tip.js';
import type { ConditioningBlock } from './conditioning.js';
import { MIN_SETS } from './prescription.js';
import { withWorkingCount, type Slot } from './slots.js';

/**
 * What the day's Readiness answer changes about a Smart workout (the app's `smart_readiness.dart`):
 * nothing, the weights held, or a lighter session. The answer is only read here; what gives it is
 * the app's.
 */
export interface ReadinessAdjustment {
  level: ReadinessEase;
  /** The morning's band and score, for the workout's mark. */
  band: string | null;
  score: number | null;
}

export const AS_PLANNED: ReadinessAdjustment = { level: 'none', band: null, score: null };

export interface SmartReadiness {
  adjustment: ReadinessAdjustment;
  /** The working sets each cut lift had before the cut, by slot id. */
  uncut: ReadonlyMap<string, number>;
  /** The slots given one more rep in reserve. */
  patched: readonly string[];
  /** The cardio block before it was made easy. */
  blockBefore: ConditioningBlock | null;
}

/** The share of the working sets a lighter day keeps, and the longest cardio block of one. */
const KEPT_SHARE = 0.8;
export const LIGHTER_BLOCK_MINUTES = 10;

export const workingSetsOf = (slot: JsonRecord): PlannedSet[] =>
  plannedSetsOf(slot).filter(({ type }) => type === 'working');

/** One lift as the cut sees it. */
export interface LiftSets {
  /** Its working sets without the plans ahead, and with them (`harder` left out). */
  own: number;
  ahead: number;
  isSmall: boolean;
}

/** The lift to take a set off: small ones first, the one with the most, of equals the later. */
function nextToCut(counts: readonly number[], lifts: readonly LiftSets[]): number | null {
  for (const isSmall of [true, false]) {
    let cut: number | null = null;
    counts.forEach((count, index) => {
      if (lifts[index]!.isSmall !== isSmall || count <= MIN_SETS) return;
      if (cut === null || count >= counts[cut]!) cut = index;
    });
    if (cut !== null) return cut;
  }
  return null;
}

/**
 * The working sets of each lift on a lighter day: a fifth of them all taken off one at a time. A
 * lift the plans ahead cut too gets the smaller of the two counts, not both cuts.
 */
export function lighterSetCounts(lifts: readonly LiftSets[]): number[] {
  const counts = lifts.map(({ own }) => own);
  const total = counts.reduce((sum, sets) => sum + sets, 0);
  for (let over = total - Math.round(total * KEPT_SHARE); over > 0; over--) {
    const index = nextToCut(counts, lifts);
    if (index === null) break;
    counts[index]! -= 1;
  }
  return lifts.map(({ ahead }, index) => Math.min(ahead, counts[index]!));
}

const hasRir = (set: PlannedSet): set is PlannedSet & { rir: number } =>
  set.type === 'working' && typeof set['rir'] === 'number';

/** One more rep in reserve on the working sets with a target; the same slot when none has one. */
export function withOneMoreInReserve<T extends JsonRecord>(slot: T): T {
  const sets = plannedSetsOf(slot);
  if (!sets.some(hasRir)) return slot;
  return withSets(
    slot,
    sets.map((set) => (hasRir(set) ? { ...set, rir: set.rir + 1 } : set)),
  ) as T;
}

export interface LiftToEase {
  slot: Slot;
  isSmall: boolean;
  /** Its working sets as generated, and as the plans ahead alone would leave them. */
  raw: number;
  aheadOnly: number;
}

/** The finished lifts made lighter: the time that frees is not filled again. */
export function lighterLifts(
  lifts: readonly LiftToEase[],
  adjustment: ReadinessAdjustment,
): { slots: Slot[]; readiness: SmartReadiness } {
  const counts = lighterSetCounts(
    lifts.map(({ slot, isSmall, raw, aheadOnly }) => {
      const ahead = Math.min(workingSetsOf(slot).length, aheadOnly);
      return { own: ahead + Math.max(0, raw - aheadOnly), ahead, isSmall };
    }),
  );
  const uncut = new Map<string, number>();
  const patched: string[] = [];
  const slots = lifts.map(({ slot }, index) => {
    const before = workingSetsOf(slot).length;
    const count = counts[index]!;
    const isCut = before > 0 && count < before;
    if (isCut) uncut.set(slot.id, before);
    const kept = isCut ? withWorkingCount(slot, count) : slot;
    const eased = withOneMoreInReserve(kept);
    if (eased !== kept) patched.push(slot.id);
    return eased;
  });
  return { slots, readiness: { adjustment, uncut, patched, blockBefore: null } };
}

/** The mark of a workout eased for Readiness, as the app stores it on the workout. */
export interface ReadinessMark {
  level: Exclude<ReadinessEase, 'none'>;
  band?: string;
  score?: number;
  /** The working sets taken out, by slot: their places among its working sets. */
  removed?: Record<string, number[]>;
  patched?: string[];
  /** The sets of an eased cardio block as they were. */
  cardio?: Record<string, JsonRecord>;
}

const SET_LISTS = ['warmups', 'sets', 'extensions'];

/**
 * The plan to start with the lifts back at their uncut sets, the cut ones listed as removed, and
 * the mark that says so: *Undo* in the app then brings them back, and nothing cuts it again.
 */
export function startedLighter(
  slots: readonly Slot[],
  { adjustment, uncut, patched, blockBefore }: SmartReadiness,
): { slots: Slot[]; removed: Record<string, number[]>; mark: ReadinessMark | null } {
  const { level, band, score } = adjustment;
  if (level === 'none') return { slots: [...slots], removed: {}, mark: null };
  const removed: Record<string, number[]> = {};
  const whole = slots.map((slot) => {
    const kept = workingSetsOf(slot).length;
    const before = uncut.get(slot.id) ?? kept;
    if (before <= kept) return slot;
    removed[slot.id] = Array.from({ length: before - kept }, (_, index) => kept + index);
    return withWorkingCount(slot, before);
  });
  const ids = new Set(slots.map(({ id }) => id));
  const stillIn = patched.filter((id) => ids.has(id));
  const block = blockBefore !== null && ids.has(blockBefore.slot.id) ? blockBefore.slot : null;
  const cardio =
    block === null
      ? {}
      : { [block.id]: Object.fromEntries(SET_LISTS.map((key) => [key, block[key] ?? null])) };
  const mark: ReadinessMark = {
    level,
    ...(band !== null && { band }),
    ...(score !== null && { score }),
    ...(Object.keys(removed).length > 0 && { removed }),
    ...(stillIn.length > 0 && { patched: stillIn }),
    ...(block !== null && { cardio }),
  };
  return { slots: whole, removed, mark };
}
