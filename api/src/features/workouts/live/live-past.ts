import type { UserTransaction } from '../../../db/user-scope.js';
import { isRecord } from '../../../engine/plan/program-day.js';
import { programWeekKind } from '../../../engine/plan/week-kind.js';
import { countedSessions, type EarlierSession } from '../../../engine/workout/previous-values.js';
import type { DoneSet } from '../../../engine/workout/sheet-types.js';
import {
  weekBeforeOf,
  type ProgramPlace,
  type WeekBefore,
} from '../../../engine/workout/weekly-progress.js';
import type { DecodedRow } from '../../../model/decode.js';
import type { EarlierExercise, LiveWorkoutRepository } from './live.repository.js';

/** An exercise in the workouts started before the one being done. */
export interface Past {
  /** All of them, the earliest first. */
  all: readonly EarlierSession[];
  /** Those that still count for its slot. */
  counted: readonly EarlierSession[];
  /** When the lifter last took a new reference for it. */
  resetAt: string | null;
  /** The sets of the last workout the exercise was trained in. */
  last: readonly DoneSet[];
  /** When that was, and in which week of a program with weeks; null the first time. */
  lastTime: { at: string; week: number | null } | null;
  /** The heaviest weight lifted in it before; null when it never was. */
  bestWeight: number | null;
  /** The same program day a week earlier; null when there is nothing to hold today against. */
  weekBefore: WeekBefore | null;
}

const placeOf = ({ data }: DecodedRow<'workouts'>): ProgramPlace | null =>
  data.program_id === null || data.week_number === null
    ? null
    : {
        programId: data.program_id,
        weekNumber: data.week_number,
        cycle: data.cycle,
        dayId: data.day_id,
      };

/** What a set must beat to be a record (the app's `bestWeights`): warm-ups aside. */
function bestWeightOf(earlier: readonly EarlierExercise[]): number | null {
  const lifted = earlier
    .flatMap(({ sets }) => sets)
    .flatMap(({ type, weight }) => (type === 'warmup' || weight === null ? [] : [weight]));
  return lifted.length === 0 ? null : lifted.reduce((best, weight) => Math.max(best, weight));
}

/** Whether a program goes by weeks; a plain set of routines has none to name. */
const hasWeeks = (document: unknown): boolean =>
  isRecord(document) && Array.isArray(document['weeks']) && document['weeks'].length > 0;

export async function pastOf(
  live: LiveWorkoutRepository,
  trx: UserTransaction,
  workout: DecodedRow<'workouts'>,
  exerciseIds: readonly string[],
): Promise<(place: { exerciseId: string; slotId: string | null }) => Past> {
  const before = { startedAt: workout.data.started_at, workoutId: workout.id };
  const earlier = await live.earlier(trx, exerciseIds, before);
  const resets = await live.resets(trx, exerciseIds);
  const programs = await live.programs(trx, [
    ...new Set(earlier.flatMap((e) => (e.week === null ? [] : [e.week.programId]))),
  ]);
  const session = (each: EarlierExercise): EarlierSession => {
    const { startedAt, slotId, week, sets, madeLighter } = each;
    const document = week === null ? null : programs.get(week.programId);
    return {
      ...{ at: startedAt, slotId, sets, madeLighter },
      weekKind: week === null ? 'normal' : programWeekKind(document, week.weekNumber),
    };
  };
  const lastTime = (each: EarlierExercise | undefined): Past['lastTime'] => {
    if (each === undefined) return null;
    const isInWeek = each.week !== null && hasWeeks(programs.get(each.week.programId));
    return { at: each.startedAt, week: isInWeek ? (each.week?.weekNumber ?? null) : null };
  };
  const now = placeOf(workout);
  const program = now && programs.get(now.programId);
  return ({ exerciseId, slotId }) => {
    const own = earlier.filter((e) => e.exerciseId === exerciseId);
    const all = own.map(session);
    const resetAt = resets.get(exerciseId) ?? null;
    return {
      ...{ all, resetAt },
      counted: countedSessions(all, slotId, resetAt),
      last: own.at(-1)?.sets ?? [],
      lastTime: lastTime(own.at(-1)),
      bestWeight: bestWeightOf(own),
      weekBefore: weekBeforeOf(now, program, own),
    };
  };
}
