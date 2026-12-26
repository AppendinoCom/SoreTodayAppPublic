import type { WeekKind } from '../plan/week-kind.js';
import { plausibleAmong } from './plausible-sets.js';
import type { DoneSet } from './sheet-types.js';

/** An earlier workout of one exercise. */
export interface EarlierSession<S extends DoneSet = DoneSet> {
  /** When the workout was started. */
  at: string;
  slotId: string | null;
  weekKind: WeekKind;
  /** Made lighter for the day's Readiness: like an easy week, neither progress nor a miss. */
  madeLighter?: boolean;
  sets: readonly S[];
}

/** From this logged RIR on a set is a deload set and no reference. */
export const DELOAD_RIR = 3;

const time = (moment: string): number => Date.parse(moment);

/** When a set was done, or last changed. */
export const doneAt = (set: DoneSet): number =>
  Math.max(time(set.loggedAt), set.modifiedAt === null ? 0 : time(set.modifiedAt));

/** With a reset, the training it was made on (the last before it) and everything after it. */
function sinceReset<T extends { at: string }>(sessions: readonly T[], resetAt: string | null): T[] {
  if (resetAt === null) return [...sessions];
  const before = sessions.map((s) => time(s.at)).filter((at) => at <= time(resetAt));
  const reference = before.length === 0 ? null : Math.max(...before);
  return sessions.filter((session) => reference === null || time(session.at) >= reference);
}

/**
 * The earlier sessions that still count for an exercise in a slot (the app's
 * `TrainingHistory.of` and `ExerciseHistory.counted`): those of the slot once it was trained
 * there, else all; from the latest progress reference on; without sets no lifter could have done.
 */
export function countedSessions<S extends DoneSet>(
  sessions: readonly EarlierSession<S>[],
  slotId: string | null,
  resetAt: string | null,
): EarlierSession<S>[] {
  const inSlot = slotId === null ? [] : sessions.filter((session) => session.slotId === slotId);
  const own = inSlot.length === 0 ? sessions : inSlot;
  const isPlausible = plausibleAmong(own.flatMap((session) => session.sets));
  return sinceReset(own, resetAt).map((session) => ({
    ...session,
    sets: session.sets.filter(isPlausible),
  }));
}

const hasValue = (set: DoneSet): boolean =>
  set.weight !== null ||
  (set.weightText ?? '').trim() !== '' ||
  set.reps !== null ||
  set.seconds !== null;

function beats(set: DoneSet, best: DoneSet): boolean {
  if (set.weight !== best.weight) return (set.weight ?? 0) > (best.weight ?? 0);
  const count = set.reps ?? set.seconds ?? 0;
  const most = best.reps ?? best.seconds ?? 0;
  return count === most ? doneAt(set) > doneAt(best) : count > most;
}

/**
 * The earlier set an empty row shows in its fields and an untyped tick logs (the app's
 * `previousValueOf`): of the same kind and place, from a normal week while there is one, no deload
 * set and none without a value; the heaviest, then the most reps or seconds, then the latest. An
 * exercise logged in words, or one without weights, shows the latest.
 */
export function previousValueOf<S extends DoneSet>(
  sessions: readonly EarlierSession<S>[],
  place: { type: string; index: number },
  { byText = false } = {},
): S | null {
  const candidatesOf = (from: readonly EarlierSession<S>[]) =>
    from
      .flatMap((session) => session.sets)
      .filter((set) => set.type === place.type && set.index === place.index)
      .filter((set) => hasValue(set) && (set.rir === null || set.rir < DELOAD_RIR));
  const judged = candidatesOf(sessions.filter((session) => session.weekKind === 'normal'));
  const candidates = judged.length > 0 ? judged : candidatesOf(sessions);
  const weighed = candidates.filter((set) => set.weight !== null);
  const latest = byText || weighed.length === 0;
  const best = (latest ? candidates : weighed).reduce<S | null>((found, set) => {
    if (found === null) return set;
    return (latest ? doneAt(set) > doneAt(found) : beats(set, found)) ? set : found;
  }, null);
  return best;
}
