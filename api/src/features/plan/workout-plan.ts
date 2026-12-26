import type { UserTransaction } from '../../db/user-scope.js';
import {
  applySlotPatch,
  isRecord,
  resolveRunDay,
  type JsonRecord,
  programDays,
} from '../../engine/plan/program-day.js';
import type { DecodedRow } from '../../model/decode.js';
import type { PlanRepository } from './plan.repository.js';
import { changeRefs } from './run-cycle.js';

const slotsOf = (plan: unknown): JsonRecord[] =>
  isRecord(plan) && Array.isArray(plan['slots']) ? plan['slots'].filter(isRecord) : [];

/** A named way to do the last sets, explained by the program that uses it. */
export interface PlanTechnique {
  id: string;
  name: string;
  description: string | null;
}

/** What a workout is trained by: its own plan, or its day of a program. */
export interface WorkoutPlan {
  slots: JsonRecord[];
  /** The name of the plan or of the day; null without one. */
  name: string | null;
  program_name: string | null;
  /** What the plan says about the whole day. */
  note: string | null;
  /** The program's or the routine's own choice about tracking effort; null follows the setting. */
  effort: 'on' | 'off' | null;
  techniques: PlanTechnique[];
  /** The progression rule of the routine or the day, as stored. */
  progression: unknown;
  /** The program as written; null for a workout with a plan of its own. */
  program: JsonRecord | null;
}

const NO_PLAN: WorkoutPlan = {
  ...{ slots: [], name: null, program_name: null, note: null, effort: null },
  ...{ techniques: [], progression: null, program: null },
};

const effortOf = (document: unknown): 'on' | 'off' | null => {
  const value = isRecord(document) ? document['effort'] : undefined;
  return value === 'on' || value === 'off' ? value : null;
};

function techniquesOf(document: JsonRecord): PlanTechnique[] {
  const { techniques } = document;
  return (Array.isArray(techniques) ? techniques.filter(isRecord) : []).flatMap((each) => {
    const { id, name, description } = each;
    if (typeof id !== 'string' || typeof name !== 'string') return [];
    return [{ id, name, description: typeof description === 'string' ? description : null }];
  });
}

const textOf = (document: unknown, field: 'name' | 'note'): string | null => {
  const text = isRecord(document) ? document[field] : undefined;
  return typeof text === 'string' && text.trim() !== '' ? text : null;
};

/**
 * The plan of a workout (the app's `workoutDay`): the one it carries, or its day of the program
 * with what the lifter changed for this workout only; a slot taken out of the workout is left out.
 */
export async function workoutPlanOf(
  repository: PlanRepository,
  trx: UserTransaction,
  workout: DecodedRow<'workouts'>,
): Promise<WorkoutPlan> {
  const { plan, program_id, cycle, week_number, day_id, slot_patches } = workout.data;
  if (plan !== null)
    return {
      slots: slotsOf(plan),
      name: textOf(plan, 'name'),
      note: textOf(plan, 'note'),
      program_name: null,
      effort: effortOf(plan),
      techniques: [],
      progression: isRecord(plan) ? plan['progression'] : null,
      program: null,
    };
  if (program_id === null || cycle === null || week_number === null || day_id === null)
    return NO_PLAN;
  const run = await repository.runOf(trx, program_id);
  if (run === null) return NO_PLAN;
  const at = { cycle, weekNumber: week_number, dayId: day_id };
  const document = run.program.data.document as JsonRecord;
  const day = resolveRunDay(document, changeRefs(run), at);
  const slots = (day?.slots ?? []).flatMap((slot) => {
    const patch = slot_patches?.[String(slot['id'])] as JsonRecord | undefined;
    return patch?.['removed'] === true ? [] : [applySlotPatch(slot, patch)];
  });
  return {
    slots,
    name: day?.name ?? null,
    note: textOf(
      programDays(document).find((each) => each['id'] === day_id),
      'note',
    ),
    program_name: run.program.data.name,
    effort: effortOf(document),
    techniques: techniquesOf(document),
    progression: day?.progression ?? null,
    program: document,
  };
}

/** What each of these workouts was planned by; the program they share is read once. */
export function workoutSlotsOf(
  repository: PlanRepository,
  trx: UserTransaction,
  workouts: readonly DecodedRow<'workouts'>[],
): Promise<JsonRecord[][]> {
  const runs = new Map<string, ReturnType<PlanRepository['runOf']>>();
  const runOf = (_: UserTransaction, programId: string) => {
    const run = runs.get(programId) ?? repository.runOf(trx, programId);
    runs.set(programId, run);
    return run;
  };
  const once = { ...repository, runOf };
  return Promise.all(
    workouts.map(async (workout) => (await workoutPlanOf(once, trx, workout)).slots),
  );
}
