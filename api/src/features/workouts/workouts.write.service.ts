import {
  deletedRow,
  instantNow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import type { Instant } from '../../engine/sync/instant.js';
import { changedTimes, movedBy, startShift } from '../../engine/workout-times.js';
import { openSlotFor } from '../../engine/plan/workout-slots.js';
import type { JsonRecord } from '../../engine/plan/program-day.js';
import type { DecodedRow } from '../../model/decode.js';
import { flat } from '../../model/resources.js';
import { ROW_DATA } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import type { WorkoutWritesRepository } from './workouts.write.repository.js';
import { workoutView, type WorkoutView } from './workouts.service.js';
import {
  plannedFrom,
  type ProgramDay,
  type StartDeps,
  type StartedFrom,
  type StartWorkout,
} from './workout-start.js';
import { lightenDay, type LighterDeps } from './workout-lighter.js';
import { easeStarted, type EaseDeps } from './workout-readiness.js';
import { finishChange, pauseChange, resumeChange, type PauseState } from './workout-pause.js';

export type { ProgramDay, StartWorkout } from './workout-start.js';

export interface WorkoutChange {
  name?: string | null | undefined;
  started_at?: string | undefined;
  completed_at?: string | null | undefined;
  /** How long it lasted without pauses; sets its end and leaves no pause in it. */
  duration_seconds?: number | undefined;
  /** Null or blank takes the note off. */
  note?: string | null | undefined;
}

export interface SetFields {
  weight?: number | null | undefined;
  weight_text?: string | null | undefined;
  reps?: number | null | undefined;
  seconds?: number | null | undefined;
  meters?: number | null | undefined;
  rir?: number | null | undefined;
  rest_seconds_actual?: number | null | undefined;
}

export interface NewSet extends SetFields {
  exercise_id: string;
  /** Left out, the open slot of the exercise; null says it is outside the plan. */
  slot_id?: string | null | undefined;
  workout_exercise_id?: string | undefined;
  type: string;
  logged_at?: string | undefined;
}

export type LoggedSetView = ReturnType<typeof flat<'logged_sets'>>;

export interface WorkoutWritesService {
  /** `byCoach` starts it for a client: then nothing of their Readiness changes it. */
  start(
    userId: string,
    input: StartWorkout,
    by?: { byCoach?: boolean | undefined },
  ): Promise<WorkoutView>;
  change(userId: string, id: string, change: WorkoutChange): Promise<WorkoutView | null>;
  finish(userId: string, id: string, completedAt?: string): Promise<WorkoutView | null>;
  /** Stops the workout's clock until `resume`; a paused or finished workout stays as it is. */
  pause(userId: string, id: string): Promise<WorkoutView | null>;
  resume(userId: string, id: string): Promise<WorkoutView | null>;
  remove(userId: string, id: string): Promise<boolean>;
  addSet(userId: string, workoutId: string, set: NewSet): Promise<LoggedSetView | null>;
  changeSet(
    userId: string,
    id: string,
    change: SetFields & { type?: string | undefined },
  ): Promise<LoggedSetView | null>;
  removeSet(userId: string, id: string): Promise<boolean>;
}

export interface WorkoutWritesDeps extends StartDeps, LighterDeps, EaseDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: WorkoutWritesRepository;
  now: () => Date;
  /** The unfinished workout of a program day; null without one. */
  openOfDay(trx: UserTransaction, day: ProgramDay): Promise<DecodedRow<'workouts'> | null>;
  /** Whether a coach manages the lifter's plans: then the plan stays as the coach left it. */
  isManaged(userId: string): Promise<boolean>;
  /** Says on a cardio item of the weekly plan which workout was started from it. */
  linkPlanned(
    trx: UserTransaction,
    userId: string,
    itemId: string,
    workoutId: string,
  ): Promise<void>;
  /** The slots the workout was planned with: of its own plan or of its program day. */
  plannedSlots(trx: UserTransaction, workouts: DecodedRow<'workouts'>[]): Promise<JsonRecord[][]>;
}

/** A note as kept: trimmed, and null for a blank one; undefined leaves it as it is. */
const noteOf = (note: string | null | undefined): string | null | undefined =>
  note === undefined ? undefined : note?.trim() || null;

const defined = <T extends object>(fields: T): Partial<T> =>
  Object.fromEntries(Object.entries(fields).filter(([, v]) => v !== undefined)) as Partial<T>;

/** A warm-up never has an RIR (docs/DOMAIN_MODEL.md); every other set only when given one. */
function checkRir(type: unknown, rir: unknown): void {
  if (type === 'warmup' && rir !== null && rir !== undefined)
    throw new ApiError(400, 'rir_on_warmup', 'A warm-up set has no RIR');
}

const write = (
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  userId: string,
  rows: Parameters<RowWriter>[2],
) => writeThrough(deps.writer, trx, userId, rows);

async function view(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  id: string,
): Promise<WorkoutView | null> {
  const tree = await deps.reads.get(trx, id);
  return tree === null ? null : workoutView(tree);
}

/** The unfinished workout of the same day or item: it is gone on with, not begun twice. */
async function alreadyBegun(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  { planned_session_id: itemId }: StartWorkout,
  planned: StartedFrom,
) {
  if (planned.program_id !== undefined) {
    const open = await deps.openOfDay(trx, planned);
    return open === null ? null : view(deps, trx, open.id);
  }
  if (itemId === undefined) return null;
  const { workoutId } = (await deps.plannedItem(trx, itemId))?.data.document ?? {};
  const started = workoutId === undefined ? null : await view(deps, trx, workoutId);
  return started?.completed_at === null ? started : null;
}

/** What the lifter's own weekly plan makes of a new workout: its item knows it, its day is lighter. */
async function followPlan(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  userId: string,
  { id, input, planned }: { id: string; input: StartWorkout; planned: StartedFrom },
): Promise<void> {
  const itemId = input.planned_session_id;
  if (itemId !== undefined) await deps.linkPlanned(trx, userId, itemId, id);
  if (planned.program_id !== undefined) await lightenDay(deps, trx, userId, id);
}

async function start(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  userId: string,
  input: StartWorkout,
  { isManaged, byCoach }: { isManaged: boolean; byCoach: boolean },
) {
  const at = instantNow(deps.now);
  const id = input.id ?? deps.newId();
  // The same start sent again, after an answer that got lost.
  const known = input.id === undefined ? null : await view(deps, trx, id);
  if (known !== null) return known;
  const planned = await plannedFrom(deps, trx, input);
  const startedAt = input.started_at ?? at;
  const done = input.completed_at;
  if (done !== undefined && Date.parse(done) <= Date.parse(startedAt))
    throw new ApiError(400, 'ends_before_start', 'A workout ends after it starts');
  const begun = done === undefined ? await alreadyBegun(deps, trx, input, planned) : null;
  if (begun !== null) return begun;
  const data = ROW_DATA.workouts.parse({
    started_at: startedAt,
    ...(done === undefined ? {} : { completed_at: done }),
    ...planned,
  });
  await write(deps, trx, userId, [liveRow('workouts', id, at, data)]);
  if (!isManaged) await followPlan(deps, trx, userId, { id, input, planned });
  if (done === undefined && !byCoach) await easeStarted(deps, trx, userId, id);
  const started = await view(deps, trx, id);
  if (started === null) throw new ApiError(409, 'conflict', 'The workout was not taken');
  return started;
}

const pauseState = (row: DecodedRow<'workouts'>): PauseState => ({
  completed_at: row.data.completed_at,
  paused_seconds: row.data.paused_seconds,
  paused_at: row.data.paused_at,
});

async function changeWorkout(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  userId: string,
  id: string,
  change: (row: DecodedRow<'workouts'>, at: Instant) => Record<string, unknown>,
) {
  const row = await deps.repository.workout(trx, id);
  if (row === null) return null;
  const at = writeMoment(deps.now, row.updatedAt);
  const data = ROW_DATA.workouts.parse({ ...row.data, ...change(row, at) });
  await write(deps, trx, userId, [liveRow('workouts', id, at, data)]);
  return view(deps, trx, id);
}

function checkTimes({ data }: DecodedRow<'workouts'>, change: WorkoutChange): void {
  if (change.duration_seconds !== undefined && data.completed_at === null)
    throw new ApiError(409, 'not_finished', 'Only a finished workout has a length');
  const { started_at, completed_at } = { ...data, ...changedTimes(data, change) };
  if (completed_at !== null && Date.parse(completed_at) <= Date.parse(started_at))
    throw new ApiError(400, 'ends_before_start', 'A workout ends after it starts');
}

/** The sets of a finished workout go where its start goes, so they stay within it. */
async function movedSets(deps: WorkoutWritesDeps, trx: UserTransaction, id: string, ms: number) {
  const sets = await deps.repository.setsOfWorkout(trx, id);
  return sets.map((set) => {
    const { logged_at, modified_at } = set.data;
    return liveRow('logged_sets', set.id, writeMoment(deps.now, set.updatedAt), {
      ...set.data,
      logged_at: movedBy(logged_at, ms),
      modified_at: modified_at === null ? null : movedBy(modified_at, ms),
    });
  });
}

/** The name, the note and when it took place: see `changedTimes`. */
async function changeDetails(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  userId: string,
  id: string,
  change: WorkoutChange,
) {
  const row = await deps.repository.workout(trx, id);
  if (row === null) return null;
  const { name, note, ...times } = change;
  if (Object.values(times).some((value) => value !== undefined)) checkTimes(row, times);
  const shift = row.data.completed_at === null ? 0 : startShift(row.data, times);
  if (shift !== 0) await write(deps, trx, userId, await movedSets(deps, trx, id, shift));
  return changeWorkout(deps, trx, userId, id, ({ data }) =>
    defined({ name, note: noteOf(note), ...changedTimes(data, times) }),
  );
}

async function removeWorkout(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  userId: string,
  id: string,
) {
  const row = await deps.repository.workout(trx, id);
  if (row === null) return false;
  await write(deps, trx, userId, [
    deletedRow('workouts', id, writeMoment(deps.now, row.updatedAt)),
  ]);
  return true;
}

/** The workout exercise a new set goes under: given, found by slot or exercise, or new. */
async function exerciseFor(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  workout: DecodedRow<'workouts'>,
  set: NewSet,
  at: Instant,
) {
  if (set.workout_exercise_id !== undefined) {
    const row = await deps.repository.exercise(trx, set.workout_exercise_id);
    if (row === null || row.data.workout_id !== workout.id)
      throw new ApiError(404, 'not_found', 'No such exercise in this workout');
    return { id: row.id, rows: [] };
  }
  const exercises = await deps.repository.exercisesOf(trx, workout.id);
  const found = exercises.find((e) =>
    typeof set.slot_id === 'string'
      ? e.data.slot_id === set.slot_id
      : e.data.exercise_id === set.exercise_id,
  );
  if (found !== undefined) return { id: found.id, rows: [] };
  const taken = exercises.map((e) => e.data.slot_id);
  const slot =
    set.slot_id === undefined
      ? openSlotFor((await deps.plannedSlots(trx, [workout])).flat(), taken, set.exercise_id)
      : set.slot_id;
  const id = deps.newId();
  const position = exercises.reduce((max, e) => Math.max(max, e.data.position + 1), 0);
  const data = ROW_DATA.workout_exercises.parse({
    workout_id: workout.id,
    position,
    exercise_id: set.exercise_id,
    slot_id: slot,
  });
  return { id, rows: [liveRow('workout_exercises', id, at, data)] };
}

const setFields = (set: SetFields): Partial<SetFields> =>
  defined({
    weight: set.weight,
    weight_text: set.weight_text,
    reps: set.reps,
    seconds: set.seconds,
    meters: set.meters,
    rir: set.rir,
    rest_seconds_actual: set.rest_seconds_actual,
  });

async function addSet(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  userId: string,
  workoutId: string,
  set: NewSet,
) {
  const workout = await deps.repository.workout(trx, workoutId);
  if (workout === null) return null;
  checkRir(set.type, set.rir);
  const at = instantNow(deps.now);
  const exercise = await exerciseFor(deps, trx, workout, set, at);
  const siblings = exercise.rows.length > 0 ? [] : await deps.repository.setsOf(trx, exercise.id);
  const index = siblings
    .filter((s) => s.data.type === set.type)
    .reduce((max, s) => Math.max(max, s.data.set_index + 1), 0);
  const id = deps.newId();
  const data = ROW_DATA.logged_sets.parse({
    ...setFields(set),
    workout_exercise_id: exercise.id,
    type: set.type,
    set_index: index,
    // One added to a finished workout is dated within it, not today, as in the app.
    logged_at: set.logged_at ?? workout.data.completed_at ?? at,
  });
  await write(deps, trx, userId, [...exercise.rows, liveRow('logged_sets', id, at, data)]);
  const logged = await deps.repository.set(trx, id);
  return logged === null ? null : flat(logged);
}

async function changeSet(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  userId: string,
  id: string,
  change: SetFields & { type?: string | undefined },
) {
  const row = await deps.repository.set(trx, id);
  if (row === null) return null;
  const at = writeMoment(deps.now, row.updatedAt);
  const data = ROW_DATA.logged_sets.parse({ ...row.data, ...defined(change), modified_at: at });
  checkRir(data.type, data.rir);
  await write(deps, trx, userId, [liveRow('logged_sets', id, at, data)]);
  const changed = await deps.repository.set(trx, id);
  return changed === null ? null : flat(changed);
}

/** Deletes a set and closes the gap: later sets of its kind move one place up. */
async function removeSet(
  deps: WorkoutWritesDeps,
  trx: UserTransaction,
  userId: string,
  id: string,
) {
  const row = await deps.repository.set(trx, id);
  if (row === null) return false;
  const later = (await deps.repository.setsOf(trx, row.data.workout_exercise_id)).filter(
    (s) => s.data.type === row.data.type && s.data.set_index > row.data.set_index,
  );
  const at = writeMoment(deps.now, row.updatedAt, ...later.map((s) => s.updatedAt));
  await write(deps, trx, userId, [
    deletedRow('logged_sets', id, at),
    ...later.map((s) =>
      liveRow('logged_sets', s.id, at, { ...s.data, set_index: s.data.set_index - 1 }),
    ),
  ]);
  return true;
}

export function createWorkoutWritesService(deps: WorkoutWritesDeps): WorkoutWritesService {
  const { scope } = deps;
  return {
    async start(userId, input, { byCoach = false } = {}) {
      const isManaged = await deps.isManaged(userId);
      return scope(userId, (trx) => start(deps, trx, userId, input, { isManaged, byCoach }));
    },
    change: (userId, id, change) =>
      scope(userId, (trx) => changeDetails(deps, trx, userId, id, change)),
    finish: (userId, id, completedAt) =>
      scope(userId, (trx) =>
        changeWorkout(deps, trx, userId, id, (row, at) =>
          finishChange(pauseState(row), completedAt ?? at),
        ),
      ),
    pause: (userId, id) =>
      scope(userId, (trx) =>
        changeWorkout(deps, trx, userId, id, (row, at) => pauseChange(pauseState(row), at)),
      ),
    resume: (userId, id) =>
      scope(userId, (trx) =>
        changeWorkout(deps, trx, userId, id, (row, at) => resumeChange(pauseState(row), at)),
      ),
    remove: (userId, id) => scope(userId, (trx) => removeWorkout(deps, trx, userId, id)),
    addSet: (userId, workoutId, set) =>
      scope(userId, (trx) => addSet(deps, trx, userId, workoutId, set)),
    changeSet: (userId, id, change) =>
      scope(userId, (trx) => changeSet(deps, trx, userId, id, change)),
    removeSet: (userId, id) => scope(userId, (trx) => removeSet(deps, trx, userId, id)),
  };
}
