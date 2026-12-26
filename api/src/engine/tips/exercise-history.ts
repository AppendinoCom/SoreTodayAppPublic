import {
  countedSessions,
  DELOAD_RIR,
  doneAt,
  type EarlierSession,
} from '../workout/previous-values.js';
import type { DoneSet } from '../workout/sheet-types.js';

/** What the tips know about the past of one exercise (the app's `ExerciseHistory`). */
export interface ExerciseHistory {
  /** The earlier sessions that still count, in any order, without the workout being done. */
  sessions: readonly EarlierSession[];
  /** When the exercise was last trained at all; null when never. */
  lastTrainedAt: number | null;
}

/** The past of an exercise in a slot, from all its earlier sessions. */
export function exerciseHistoryOf(
  sessions: readonly EarlierSession[],
  slotId: string | null,
  resetAt: string | null,
): ExerciseHistory {
  const inSlot = slotId === null ? [] : sessions.filter((session) => session.slotId === slotId);
  const own = inSlot.length === 0 ? sessions : inSlot;
  const moments = own.flatMap((session) => session.sets.map(doneAt));
  return {
    sessions: countedSessions(sessions, slotId, resetAt),
    lastTrainedAt: moments.length === 0 ? null : Math.max(...moments),
  };
}

/** No session to judge progress by: an intro or a deload week, or made lighter for Readiness. */
export const isEasy = (session: EarlierSession): boolean =>
  session.weekKind !== 'normal' || session.madeLighter === true;

const isDeloadSet = (set: DoneSet): boolean => set.rir !== null && set.rir >= DELOAD_RIR;

/** A real weight and no deload set. */
const isReference = (set: DoneSet): boolean => (set.weight ?? 0) > 0 && !isDeloadSet(set);

/** Done with no added weight, with reps, and no deload set. */
const isUnloadedReference = (set: DoneSet): boolean =>
  (set.weight ?? 0) <= 0 && (set.reps ?? 0) > 0 && !isDeloadSet(set);

function beats(set: DoneSet, best: DoneSet): boolean {
  const byWeight = (set.weight ?? 0) - (best.weight ?? 0);
  if (byWeight !== 0) return byWeight > 0;
  const byReps = (set.reps ?? 0) - (best.reps ?? 0);
  return byReps === 0 ? doneAt(set) > doneAt(best) : byReps > 0;
}

/**
 * Progress goes on from the last normal session; only while none counts yet does an intro week
 * stand in, and then a session made lighter. A deload never does.
 */
const STANDS_IN: readonly ((session: EarlierSession) => boolean)[] = [
  (session) => !isEasy(session),
  (session) => session.weekKind === 'intro',
  (session) => session.madeLighter === true && session.weekKind === 'normal',
];

function bestWhere(
  { sessions }: ExerciseHistory,
  place: { type: string; index: number },
  counts: (set: DoneSet) => boolean,
): DoneSet | null {
  for (const standsIn of STANDS_IN) {
    const sets = sessions
      .filter(standsIn)
      .flatMap((session) => session.sets)
      .filter((set) => set.type === place.type && set.index === place.index && counts(set));
    const [first, ...rest] = sets;
    if (first !== undefined)
      return rest.reduce((best, set) => (beats(set, best) ? set : best), first);
  }
  return null;
}

/** The best earlier performance of a working set: the heaviest, then most reps, then the latest. */
export const bestSet = (history: ExerciseHistory, index: number): DoneSet | null =>
  bestWhere(history, { type: 'working', index }, isReference);

/** The best earlier performance of a working set done with no added weight: the most reps. */
export const bestUnloadedSet = (history: ExerciseHistory, index: number): DoneSet | null =>
  bestWhere(history, { type: 'working', index }, isUnloadedReference);

/** A break in training: more than this many whole days since the lifter last trained. */
const BREAK_AFTER_DAYS = 10;
const DAY = 24 * 60 * 60 * 1000;

/** Whole days since the last training when they make a break; null otherwise. */
export function breakDaysSince(lastTrainedAt: number | null, now: number): number | null {
  if (lastTrainedAt === null) return null;
  const days = Math.trunc((now - lastTrainedAt) / DAY);
  return days > BREAK_AFTER_DAYS ? days : null;
}
