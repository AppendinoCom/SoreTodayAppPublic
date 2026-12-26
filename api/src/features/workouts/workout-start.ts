import type { UserTransaction } from '../../db/user-scope.js';
import { freeSegments } from '../../engine/cardio/free-session.js';
import type { SessionGoal } from '../../engine/cardio/guide.js';
import { modalityOf, type ModalityId } from '../../engine/cardio/modality.js';
import { plannedStart } from '../../engine/cardio/planned-start.js';
import { targetOf, type CardioSegment } from '../../engine/cardio/segment.js';
import { cardioRoutine } from '../../engine/cardio/slot.js';
import { repeatPlanOf } from '../../engine/workout/free-plan.js';
import type { DecodedRow } from '../../model/decode.js';
import type { RowDataOf } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import { doneIn } from './summary/done-exercises.js';
import type { WorkoutsRepository } from './workouts.repository.js';

/** Where a workout of a program run stands. */
export interface ProgramDay {
  program_id: string;
  cycle: number;
  week_number: number;
  day_id: string;
}

export interface StartWorkout {
  id?: string | undefined;
  started_at?: string | undefined;
  /** A workout done earlier, logged finished in the same write. */
  completed_at?: string | undefined;
  name?: string | undefined;
  /** Copies this routine into the workout as its plan. */
  routine_id?: string | undefined;
  /** Trains the day the active program run is up to. */
  program_day?: boolean | undefined;
  /** Trains this day of the active run's cycle, whatever is up next. */
  week_number?: number | undefined;
  day_id?: string | undefined;
  /** Trains the exercises of this workout again, as a free workout. */
  repeat_workout_id?: string | undefined;
  /** Trains this item of the weekly plan. */
  planned_session_id?: string | undefined;
  /** Trains this cardio session. */
  cardio?: CardioStart | undefined;
}

/** A cardio session to train: laid out part by part, or free towards a goal or nothing. */
export interface CardioStart {
  activity: ModalityId;
  segments?: readonly CardioPart[] | undefined;
  goal?: { kind: SessionGoal['kind']; value?: number | undefined } | undefined;
}

interface CardioPart {
  seconds?: number | undefined;
  meters?: number | undefined;
  cardio: Readonly<Record<string, unknown>>;
}

/** An item of the weekly plan, as far as starting it goes. */
export interface PlannedItem {
  id: string;
  data: RowDataOf<'planned_sessions'>;
}

/** What a started workout says of itself: a free one with its own plan, or a day of the program. */
export type StartedFrom =
  | { name: string | null; plan?: unknown; routine_id?: string | null; program_id?: undefined }
  | (ProgramDay & { name: string | null });

export interface StartDeps {
  reads: WorkoutsRepository;
  newId: () => string;
  /** A live routine of the lifter. */
  routine(trx: UserTransaction, id: string): Promise<DecodedRow<'routines'> | null>;
  /** The day the active program run is up to, or null without one. */
  nextProgramDay(trx: UserTransaction): Promise<ProgramDay | null>;
  /** A training day of the active run's cycle, or null when it has no such day. */
  programDay(
    trx: UserTransaction,
    at: { week_number: number; day_id: string },
  ): Promise<ProgramDay | null>;
  /** An item of the weekly plan, a week of a series included. */
  plannedItem(trx: UserTransaction, id: string): Promise<PlannedItem | null>;
}

async function repeated(deps: StartDeps, trx: UserTransaction, id: string, name?: string) {
  const tree = await deps.reads.get(trx, id);
  if (tree === null) throw new ApiError(404, 'not_found', 'No such workout');
  const { data } = tree.workout;
  const plan = repeatPlanOf(
    {
      plan: data.plan,
      routineId: data.routine_id,
      isFree: data.program_id === null,
      exercises: doneIn(tree),
    },
    name ?? data.name ?? '',
    deps.newId,
  );
  if (plan.slots.length === 0)
    throw new ApiError(409, 'nothing_to_repeat', 'Nothing was logged in that workout');
  // It counts as one more of the routine it was trained from; a program day is no routine.
  return {
    plan,
    routine_id: plan.id === data.routine_id ? data.routine_id : null,
    name: plan.name === '' ? null : plan.name,
  };
}

async function dayOf(deps: StartDeps, trx: UserTransaction, input: StartWorkout) {
  const { week_number, day_id } = input;
  if (week_number === undefined || day_id === undefined) {
    const next = await deps.nextProgramDay(trx);
    if (next === null)
      throw new ApiError(409, 'no_program_day', 'No active program run with a day to train');
    return next;
  }
  const day = await deps.programDay(trx, { week_number, day_id });
  if (day === null) throw new ApiError(404, 'not_found', 'The program has no such training day');
  return day;
}

async function ofRoutine(deps: StartDeps, trx: UserTransaction, id: string, name?: string) {
  const routine = await deps.routine(trx, id);
  if (routine === null) throw new ApiError(404, 'not_found', 'No such routine');
  return {
    plan: routine.data.document,
    routine_id: routine.id,
    name: name ?? routine.data.name,
  };
}

function ofCardio(deps: StartDeps, { data }: PlannedItem, name?: string) {
  const start = plannedStart(data.document);
  if (start === null)
    throw new ApiError(409, 'nothing_to_start', 'The item does not say what cardio it is');
  const called = name ?? data.document.title ?? start.activity;
  const plan = cardioRoutine({ id: `cardio-${deps.newId()}`, name: called, ...start });
  return { plan, name: called };
}

const partOf = ({ seconds, meters, cardio }: CardioPart): CardioSegment => ({
  ...(seconds !== undefined && { seconds }),
  ...(meters !== undefined && { meters }),
  cardio: targetOf(cardio),
});

/** A cardio session of its own, kept as the app keeps one it starts. */
function ofSession(deps: StartDeps, { activity, segments, goal }: CardioStart, name?: string) {
  const { exerciseId, name: called } = modalityOf(activity);
  const free = () =>
    freeSegments(activity, { kind: goal?.kind ?? 'none', value: goal?.value ?? null });
  const plan = cardioRoutine({
    ...{ id: `cardio-${deps.newId()}`, name: name ?? called, exerciseId },
    segments: segments === undefined ? free() : segments.map(partOf),
  });
  return { plan, name: name ?? called };
}

/** What an item of the weekly plan is trained as, as the app starts it. */
async function ofItem(
  deps: StartDeps,
  trx: UserTransaction,
  id: string,
  name?: string,
): Promise<StartedFrom> {
  const item = await deps.plannedItem(trx, id);
  if (item === null) throw new ApiError(404, 'not_found', 'No such item of the weekly plan');
  const { kind, document } = item.data;
  if (kind === 'rest') throw new ApiError(409, 'nothing_to_start', 'A rest day is not trained');
  if (kind === 'cardio') return ofCardio(deps, item, name);
  const { source, routineId, weekNumber, dayId } = document.strength ?? {};
  // Lifting without a plan of its own.
  if (document.strength === undefined) return { name: name ?? null };
  if (source === 'routine' && routineId !== undefined) return ofRoutine(deps, trx, routineId, name);
  if (source === 'program' && weekNumber !== undefined && dayId !== undefined)
    return {
      ...(await dayOf(deps, trx, { week_number: weekNumber, day_id: dayId })),
      name: name ?? null,
    };
  throw new ApiError(409, 'made_in_app', 'The app puts a Smart workout together on the day');
}

/** What a workout is started from: the plan it carries, or its place in the program. */
export async function plannedFrom(
  deps: StartDeps,
  trx: UserTransaction,
  input: StartWorkout,
): Promise<StartedFrom> {
  const isDay = input.program_day === true || input.day_id !== undefined;
  const sources = [
    input.routine_id !== undefined,
    isDay,
    input.repeat_workout_id !== undefined,
    input.planned_session_id !== undefined,
    input.cardio !== undefined,
  ];
  if (sources.filter(Boolean).length > 1)
    throw new ApiError(
      400,
      'validation_failed',
      'Start from one thing: a routine, a day, a workout, an item or a cardio session',
    );
  if (input.repeat_workout_id !== undefined)
    return repeated(deps, trx, input.repeat_workout_id, input.name);
  if (input.planned_session_id !== undefined)
    return ofItem(deps, trx, input.planned_session_id, input.name);
  if (input.routine_id !== undefined) return ofRoutine(deps, trx, input.routine_id, input.name);
  if (input.cardio !== undefined) return ofSession(deps, input.cardio, input.name);
  if (isDay) return { ...(await dayOf(deps, trx, input)), name: input.name ?? null };
  return { name: input.name ?? null };
}
