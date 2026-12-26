import type { LiveExercise, LiveSet } from '../../api/types';
import { isClosed, isExtension, isSettled, isWarmup, samePlace, type SetPlace } from '../types';

/** What follows a logged set, by the app's rules (`restAfterSet`; fixtures/rest-after-set.json). */

export type RestKind = 'warmup' | 'set' | 'superset' | 'manual';

export interface RestPlan {
  seconds: number;
  kind: RestKind;
}

export interface RestDecision {
  /** The rest to start, if any. */
  rest: RestPlan | null;
  /** The exercise to go on with right away: the next of a superset. */
  open: string | null;
}

const NONE: RestDecision = { rest: null, open: null };
/** Rest after a warm-up set that names none. */
const WARMUP_SECONDS = 15;
/** Rest of a set, and of the timer started by hand, when the plan names none. */
const DEFAULT_SECONDS = 90;

const secondsOf = (value: unknown): number | null => (typeof value === 'number' ? value : null);
const plannedRest = (line: LiveSet | undefined): number | null => secondsOf(line?.planned?.rest);
const supersetRest = (exercise: LiveExercise): number =>
  secondsOf(exercise.slot?.supersetRest) ?? 0;
const firstWorkingRest = (exercise: LiveExercise): number | null =>
  plannedRest(exercise.lines.find((line) => line.type === 'working'));

function linesAfter(exercise: LiveExercise, place: SetPlace): LiveSet[] {
  const at = exercise.lines.findIndex((line) => samePlace(line, place));
  return exercise.lines.slice(at + 1);
}

/** The exercises done in turn with this one, itself among them; empty outside a superset. */
function supersetMembers(
  exercises: readonly LiveExercise[],
  exercise: LiveExercise,
): LiveExercise[] {
  const group = exercise.slot?.superset;
  if (!group) return [];
  const members = exercises.filter((other) => other.slot?.superset === group);
  return members.length > 1 ? members : [];
}

function afterSupersetSet(
  members: readonly LiveExercise[],
  exercise: LiveExercise,
  line: LiveSet,
  timerEnabled: boolean,
): RestDecision {
  const position = members.findIndex((member) => member.key === exercise.key);
  const next = members.slice(position + 1).find((member) => !isClosed(member));
  if (next) return { rest: null, open: next.key };
  const roundDone = members.every(
    (member) =>
      isClosed(member) ||
      !member.lines.some(
        (each) =>
          each.type === 'working' && each.set_index === line.set_index && each.logged === null,
      ),
  );
  if (!roundDone) return NONE;
  const open = members.find((member) => !isSettled(member))?.key ?? null;
  const seconds = Math.max(...members.map(supersetRest), plannedRest(line) ?? 0);
  return { rest: timerEnabled && seconds > 0 ? { seconds, kind: 'superset' } : null, open };
}

export interface LoggedMoment {
  /** The exercises of the workout with that set already logged. */
  exercises: readonly LiveExercise[];
  exercise: LiveExercise;
  line: LiveSet;
  /** An edit of a set logged before starts nothing. */
  isFirstLog: boolean;
  timerEnabled: boolean;
}

function afterExtension(exercise: LiveExercise, line: LiveSet): number | null {
  const own = plannedRest(line) ?? 0;
  if (own > 0) return own;
  const moreFollow = linesAfter(exercise, line).some(
    (later) => isExtension(later) && later.logged === null,
  );
  return moreFollow ? null : (firstWorkingRest(exercise) ?? DEFAULT_SECONDS);
}

export function restAfterSet(moment: LoggedMoment): RestDecision {
  const { exercises, exercise, line, isFirstLog, timerEnabled } = moment;
  if (!isFirstLog) return NONE;
  const rest = (seconds: number | null, kind: RestKind): RestDecision =>
    timerEnabled && seconds !== null && seconds > 0
      ? { rest: { seconds, kind }, open: null }
      : NONE;
  const byDistance = exercise.input_mode === 'distance';
  const planned = plannedRest(line);
  if (isWarmup(line)) return rest(planned || (byDistance ? null : WARMUP_SECONDS), 'warmup');
  if (isExtension(line)) return rest(afterExtension(exercise, line), 'set');
  const members = supersetMembers(exercises, exercise);
  if (members.length > 0) return afterSupersetSet(members, exercise, line, timerEnabled);
  if (byDistance) return rest(planned, 'set');
  const later = linesAfter(exercise, line);
  const isLastWorking = !later.some((each) => each.type === 'working');
  if (isLastWorking && later.some((each) => isExtension(each) && each.logged === null)) return NONE;
  return rest(planned ?? DEFAULT_SECONDS, 'set');
}

/** The rest of the timer started by hand in an exercise. */
export const manualRest = (exercise: LiveExercise): RestPlan => ({
  seconds: firstWorkingRest(exercise) || supersetRest(exercise) || DEFAULT_SECONDS,
  kind: 'manual',
});
