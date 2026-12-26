import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { sessionOf, weekOfRoutines } from '../../engine/plan-check/check-week.js';
import { checkOwnWeek, checkProgram, type PlanCheck } from '../../engine/plan-check/plan-check.js';
import type { CheckSettings } from '../../engine/plan-check/standards.js';
import type { CheckedExercise } from '../../engine/plan-check/tally.js';
import { isRecord, records, type JsonRecord } from '../../engine/plan/program-day.js';
import { exercisesOfPlan } from '../../engine/stats/plan-volume.js';
import { aimOf } from '../../engine/stats/muscle-load.js';
import { plannerProfile } from '../../engine/week-planner/candidates.js';
import type { PlanCheckRequest, PlanCheckView } from './plan-check.schemas.js';
import { planCheckView } from './plan-check.view.js';

/** A program or a routine as it is stored, or as an editor has it. */
export interface CheckedPlan {
  id: string;
  name: string;
  document: JsonRecord;
}

export interface PlanCheckDeps {
  scope: UserScope;
  /** The exercises with these ids that the lifter has or the library knows. */
  exercises(
    trx: UserTransaction,
    ids: readonly string[],
  ): Promise<ReadonlyMap<string, CheckedExercise>>;
  settings(trx: UserTransaction, keys: readonly string[]): Promise<ReadonlyMap<string, unknown>>;
  program(trx: UserTransaction, id: string): Promise<CheckedPlan | null>;
  routine(trx: UserTransaction, id: string): Promise<CheckedPlan | null>;
  /** The program the lifter follows; null without one and while it is paused. */
  followed(trx: UserTransaction): Promise<CheckedPlan | null>;
  /** The routine of each weekday (1 is Monday) of the lifter's standing week. */
  week(trx: UserTransaction): Promise<ReadonlyMap<number, CheckedPlan>>;
}

export type Detail = 'full' | 'summary';

export interface PlanCheckService {
  /** The plan the lifter follows: their program, else their week; null without either. */
  current(userId: string, detail: Detail): Promise<PlanCheckView | null>;
  week(userId: string, detail: Detail): Promise<PlanCheckView>;
  /** Null when there is no such program. */
  program(userId: string, id: string, detail: Detail): Promise<PlanCheckView | null>;
  routine(userId: string, id: string, detail: Detail): Promise<PlanCheckView | null>;
  /** A plan as it is in an editor. */
  draft(userId: string, draft: PlanCheckRequest, detail: Detail): Promise<PlanCheckView>;
}

const PROFILE = 'trainingProfile';
const TRACK_EFFORT = 'trackEffort';

/** Who the plan is checked for; time only once the lifter saved it, a default would be a guess. */
function settingsOf(stored: ReadonlyMap<string, unknown>): CheckSettings {
  const profile = stored.get(PROFILE);
  const json = isRecord(profile) ? profile : {};
  const text = (value: unknown) => (typeof value === 'string' ? value : null);
  const hasProfile = profile !== undefined && profile !== null;
  return {
    ...aimOf({ goal: text(json['goal']), level: text(json['level']) }),
    sessionMinutes: hasProfile ? plannerProfile(profile).sessionMinutes : null,
    tracksEffort: stored.get(TRACK_EFFORT) !== false,
  };
}

const exercisesOfRoutines = (routines: Iterable<JsonRecord>): string[] => [
  ...new Set(
    [...routines]
      .flatMap((routine) => records(routine['slots']))
      .flatMap(({ exercise }) => (typeof exercise === 'string' ? [exercise] : [])),
  ),
];

type Exercises = ReadonlyMap<string, CheckedExercise>;

interface Asked {
  subject: PlanCheckView['subject'];
  exerciseIds: string[];
  /** The routine of each day; none in a program. */
  routines: ReadonlyMap<string, string>;
  check(exercises: Exercises, settings: CheckSettings): PlanCheck;
}

const askProgram = ({ id, name, document }: CheckedPlan): Asked => ({
  subject: { kind: 'program', id, name },
  exerciseIds: exercisesOfPlan(document),
  routines: new Map(),
  check: (exercises, settings) => checkProgram(document, exercises, settings),
});

const askRoutine = ({ id, name, document }: CheckedPlan): Asked => ({
  subject: { kind: 'routine', id, name },
  exerciseIds: exercisesOfRoutines([document]),
  routines: new Map([[id, id]]),
  check: (exercises, settings) =>
    checkOwnWeek(sessionOf({ ...document, id, name }), exercises, settings),
});

const askWeek = (byWeekday: ReadonlyMap<number, CheckedPlan>): Asked => {
  const days = new Map(
    [...byWeekday].map(([weekday, { name, document }]) => [weekday, { ...document, name }]),
  );
  return {
    subject: { kind: 'week', id: null, name: null },
    exerciseIds: exercisesOfRoutines(days.values()),
    routines: new Map([...byWeekday].map(([weekday, { id }]) => [String(weekday), id])),
    check: (exercises, settings) => checkOwnWeek(weekOfRoutines(days), exercises, settings),
  };
};

const askDraft = (draft: PlanCheckRequest): Asked => {
  if ('program' in draft) {
    const { program } = draft;
    return askProgram({ id: program.id, name: program.name, document: program });
  }
  const { routine } = draft;
  return askRoutine({ id: routine.id, name: routine.name, document: routine });
};

export function createPlanCheckService(deps: PlanCheckDeps): PlanCheckService {
  const answer = async (trx: UserTransaction, asked: Asked, detail: Detail) => {
    const exercises = await deps.exercises(trx, asked.exerciseIds);
    const settings = settingsOf(await deps.settings(trx, [PROFILE, TRACK_EFFORT]));
    const nameOf = (id: string) => exercises.get(id)?.name ?? 'Unknown exercise';
    const routineOf = (dayId: string) => asked.routines.get(dayId) ?? null;
    const known = { nameOf, routineOf, detail };
    return planCheckView(asked.check(exercises, settings), asked.subject, known);
  };
  return {
    current: (userId, detail) =>
      deps.scope(userId, async (trx) => {
        const followed = await deps.followed(trx);
        if (followed !== null) return answer(trx, askProgram(followed), detail);
        const week = await deps.week(trx);
        return week.size === 0 ? null : answer(trx, askWeek(week), detail);
      }),
    week: (userId, detail) =>
      deps.scope(userId, async (trx) => answer(trx, askWeek(await deps.week(trx)), detail)),
    program: (userId, id, detail) =>
      deps.scope(userId, async (trx) => {
        const program = await deps.program(trx, id);
        return program === null ? null : answer(trx, askProgram(program), detail);
      }),
    routine: (userId, id, detail) =>
      deps.scope(userId, async (trx) => {
        const routine = await deps.routine(trx, id);
        return routine === null ? null : answer(trx, askRoutine(routine), detail);
      }),
    draft: (userId, draft, detail) =>
      deps.scope(userId, (trx) => answer(trx, askDraft(draft), detail)),
  };
}
