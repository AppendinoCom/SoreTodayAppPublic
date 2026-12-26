import type {
  CardioGuide,
  LiveExercise,
  LiveSet,
  LiveWorkout,
  SetValues,
  SheetChange,
} from '../../api/types';
import { currentLine, isClosed } from '../types';
import type { GuidePart, PartClock } from './partClock';

/** A cardio exercise of a workout in progress as one session, and what it is logged as. */

/** One part that only the lifter ends: plain cardio, timed by hand. */
const OPEN_PART: GuidePart = {
  ...{ kind: 'steady', seconds: null, meters: null, estimated_seconds: 0 },
  ...{ effort: 4, zone_from: 2, zone_to: 2, pace: null, incline: null },
  ...{ round: null, block: { at: 1, of: 1 } },
};

export interface LiveSession {
  guide: CardioGuide;
  /** The sets its parts are logged as, in order. */
  lines: LiveSet[];
  /** Plain cardio: its sets are filled in by hand, the timer only helps with the one it is at. */
  isPlain: boolean;
}

const plannedLines = ({ lines }: LiveExercise): LiveSet[] => lines.filter((line) => !line.extra);

/**
 * The session an exercise is; null for lifting, and once there is nothing left to do in it. A
 * planned session runs by its timer (the app's `runsByTimer`): its parts are logged as they end.
 */
export function sessionOf(exercise: LiveExercise): LiveSession | null {
  if (isClosed(exercise)) return null;
  const { guide } = exercise;
  if (guide !== null) {
    const lines = plannedLines(exercise);
    const isDone = lines.every((line) => line.logged !== null);
    return isDone || lines.length !== guide.parts.length ? null : { guide, lines, isPlain: false };
  }
  const line = currentLine(exercise);
  if (exercise.input_mode !== 'distance' || !line) return null;
  const { seconds, meters } = (line.planned ?? {}) as { seconds?: unknown; meters?: unknown };
  const goal: CardioGuide['goal'] =
    typeof seconds === 'number' && seconds > 0
      ? { kind: 'time', value: seconds }
      : typeof meters === 'number' && meters > 0
        ? { kind: 'distance', value: meters }
        : { kind: 'none', value: null };
  const open = { parts: [OPEN_PART], run_walk: false, goal };
  return { guide: open, lines: [line], isPlain: true };
}

/** Whether the exercise is a planned session whose sets have no rows to type into. */
export const isSession = (exercise: LiveExercise): boolean =>
  exercise.guide !== null && exercise.guide.parts.length === plannedLines(exercise).length;

/**
 * Whether the workout holds cardio with a timer of its own: its Pause and End session stand beside
 * the workout's, which then say that they are the workout's.
 */
export const leadsCardio = ({ exercises }: Pick<LiveWorkout, 'exercises'>): boolean =>
  exercises.some((exercise) => isSession(exercise) || exercise.input_mode === 'distance');

/** What a part is logged with: the time it took, and its distance where it had no time. */
export const partValues = (
  seconds: number,
  part: Pick<GuidePart, 'seconds' | 'meters'>,
  goal: CardioGuide['goal'],
): Partial<SetValues> => ({
  seconds: Math.max(1, seconds),
  meters: goal?.kind === 'distance' ? goal.value : part.seconds === null ? part.meters : null,
});

/** Details as a set takes them: a null takes one off. */
export type SessionDetails = NonNullable<
  Extract<SheetChange, { kind: 'log_set' }>['values']['cardio']
>;

/** A whole session as the lifter says it was. */
export interface SessionResult {
  seconds: number;
  meters: number | null;
  details: SessionDetails;
}

/** Which finished parts were deleted since: seen to, and logged no more. */
export const deletedParts = (
  lines: readonly Pick<LiveSet, 'logged'>[],
  { done, seen = 0 }: Pick<PartClock, 'done' | 'seen'>,
): ReadonlySet<number> =>
  new Set(
    done.flatMap((_, at) => (at < seen && lines[at] && lines[at].logged === null ? [at] : [])),
  );

/** `total` shared out in whole numbers by `weights`, adding up to it exactly. */
export function shares(total: number, weights: readonly number[]): number[] {
  const all = weights.reduce((sum, weight) => sum + weight, 0);
  let before = 0;
  let given = 0;
  return weights.map((weight) => {
    before += weight;
    const upTo = all === 0 ? 0 : Math.round((total * before) / all);
    const share = upTo - given;
    given = upTo;
    return share;
  });
}

/** The metres of each part: by its planned distance where it has one, the rest by time. */
function metersOf(total: number, parts: readonly GuidePart[], seconds: readonly number[]) {
  const fixed = parts.map((part) => (part.seconds === null ? (part.meters ?? 0) : 0));
  const known = fixed.reduce((sum, meters) => sum + meters, 0);
  if (fixed.every((meters) => meters > 0)) return shares(total, fixed);
  if (known === 0 || known >= total) return shares(total, seconds);
  const rest = shares(
    total - known,
    seconds.map((value, at) => (fixed[at] ? 0 : value)),
  );
  return rest.map((meters, at) => meters + fixed[at]!);
}

/** The totals of a session go on its last part alone, as in the app (`spreadOverSession`). */
const TOTALS = ['kcal', 'elev', 'laps'] as const;

/**
 * A session's result as the sets of its parts. The clock knows how long each part took; without it
 * the planned lengths stand. A time or a distance of the whole is shared out by them, so the parts
 * add up to what was typed; the heart rate is that of every part.
 */
export function resultByPart(
  parts: readonly GuidePart[],
  clock: Pick<PartClock, 'done'>,
  { seconds: total, meters, details }: SessionResult,
): (Partial<SetValues> & { cardio: SessionDetails })[] {
  const isTimed = clock.done.length > 0;
  const done = isTimed ? parts.slice(0, clock.done.length) : parts;
  const lengths = isTimed ? clock.done : done.map((part) => part.estimated_seconds || 60);
  const sum = lengths.reduce((all, length) => all + length, 0);
  const seconds = sum === total ? [...lengths] : shares(total, lengths);
  const distances = meters === null ? null : metersOf(meters, done, seconds);
  return done.map((part, at) => {
    const own: SessionDetails = { ...details };
    if (at < done.length - 1) for (const key of TOTALS) delete own[key];
    return {
      seconds: Math.max(1, seconds[at]!),
      meters: distances?.[at] ?? (part.seconds === null ? part.meters : null),
      cardio: own,
    };
  });
}
