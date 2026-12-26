import { isRecord, programDays, type JsonRecord } from '../plan/program-day.js';

/** What the lifter's own copy of an exercise says where a plan's slot says nothing. */
export interface KnownExercise {
  note: string | null;
  subs: readonly string[];
}

const KEYS = ['note', 'subs'] as const;
type Key = (typeof KEYS)[number];
type PinOf = (exerciseId: unknown, key: Key) => unknown;

const isAbsent = (value: unknown): boolean => value === undefined || value === null;

/** The plan's word on a key, where the lifter's exercise would say otherwise; else null. */
function pinsOf(program: JsonRecord, known: ReadonlyMap<string, KnownExercise>): PinOf {
  const exercises = program['exercises'];
  const own = new Map(
    (Array.isArray(exercises) ? exercises.filter(isRecord) : []).map((each) => [each['id'], each]),
  );
  return (exerciseId, key) => {
    const mine = own.get(exerciseId);
    const stored = typeof exerciseId === 'string' ? known.get(exerciseId) : undefined;
    if (mine === undefined || stored === undefined) return null;
    const value = mine[key] ?? (key === 'note' ? '' : []);
    const theirs = stored[key] ?? '';
    return JSON.stringify(value) === JSON.stringify(theirs) ? null : value;
  };
}

/**
 * A week's patch that takes the slot's own words off, or puts another exercise in its place,
 * leaves them to the exercise, too.
 */
function pinnedPatch(patch: JsonRecord, slot: JsonRecord | undefined, pinOf: PinOf): JsonRecord {
  const exerciseId = patch['exercise'] ?? slot?.['exercise'];
  const pinned = { ...patch };
  for (const key of KEYS) {
    const isLeft =
      key in patch ? patch[key] === null : 'exercise' in patch && isAbsent(slot?.[key]);
    if (isLeft) pinned[key] = pinOf(exerciseId, key);
  }
  return pinned;
}

function pinnedSlot(slot: JsonRecord, pinOf: PinOf): JsonRecord {
  const pins = KEYS.filter((key) => isAbsent(slot[key]))
    .map((key) => [key, pinOf(slot['exercise'], key)] as const)
    .filter(([, value]) => value !== null);
  return { ...slot, ...Object.fromEntries(pins) };
}

/**
 * The program reading as its own file says once it is stored next to exercises the lifter already
 * has (`withPinnedDefaults` of the app). An exercise is kept once and never overwritten, so it may
 * carry another note or other substitutions than this program gives it; where it does, the slot
 * that relies on them says them itself.
 */
export function withPinnedDefaults<P extends JsonRecord>(
  program: P,
  known: ReadonlyMap<string, KnownExercise>,
): P {
  const pinOf = pinsOf(program, known);
  const slotsOf = (day: JsonRecord): JsonRecord[] =>
    Array.isArray(day['slots']) ? day['slots'].filter(isRecord) : [];
  const slots = new Map(
    programDays(program)
      .flatMap(slotsOf)
      .map((slot) => [slot['id'], slot]),
  );
  const pinnedWeek = (week: unknown): unknown => {
    if (!isRecord(week) || !isRecord(week['patches'])) return week;
    const patches = Object.entries(week['patches']).map(([id, patch]) => [
      id,
      isRecord(patch) ? pinnedPatch(patch, slots.get(id), pinOf) : patch,
    ]);
    return { ...week, patches: Object.fromEntries(patches) as JsonRecord };
  };
  const { weeks } = program;
  return {
    ...program,
    days: programDays(program).map((day) =>
      isAbsent(day['slots'])
        ? day
        : { ...day, slots: slotsOf(day).map((slot) => pinnedSlot(slot, pinOf)) },
    ),
    ...(Array.isArray(weeks) && { weeks: weeks.map(pinnedWeek) }),
  };
}
