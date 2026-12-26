import { liveRow, writeMoment, writeThrough, type RowWriter } from '../../../db/row-writer.js';
import type { UserTransaction } from '../../../db/user-scope.js';
import type { Instant } from '../../../engine/sync/instant.js';
import { isRecord, type JsonRecord } from '../../../engine/plan/program-day.js';
import type { SheetExercise } from '../../../engine/workout/sheet-types.js';
import type { DecodedRow } from '../../../model/decode.js';
import { ROW_DATA, type RowDataOf } from '../../../model/rows.js';
import { ApiError } from '../../../plugins/api-error.js';
import type { WorkoutTree, WorkoutsRepository } from '../workouts.repository.js';
import type { PlanSources } from './lasting.js';
import { sheetsOf, type SheetDeps, type StoredSet } from './live-sheet.js';

/** How the notes on exercises are written. */
interface NoteWrites {
  add(on: NotesOf, note: { text: string; at: Instant; position?: NotePlace }): Promise<void>;
  rewrite(on: NotesOf, id: string, text: string, at: Instant): Promise<boolean>;
  remove(on: NotesOf, id: string): Promise<boolean>;
  order(on: NotesOf, ids: readonly string[]): Promise<void>;
}
type NotesOf = { trx: UserTransaction; userId: string; exerciseId: string };
type NotePlace = Pick<RowDataOf<'workouts'>, 'program_id' | 'cycle' | 'week_number' | 'day_id'>;

export interface ChangeDeps extends SheetDeps, PlanSources {
  notes: NoteWrites;
  reads: WorkoutsRepository;
  writer: RowWriter;
  now: () => Date;
  newId: () => string;
}

/** Which exercise of the workout: the one done, and the slot of the plan it is done for. */
export interface ExercisePlace {
  exercise_id: string;
  slot_id: string | null;
}

export interface SetPlace extends ExercisePlace {
  type: string;
  set_index: number;
}

export type Rows = Parameters<RowWriter>[2][number][];
type ExerciseData = RowDataOf<'workout_exercises'>;
type ExerciseRow = WorkoutTree['exercises'][number];

/** One change of a workout in the making: its rows as they are now, and how to write new ones. */
export interface ChangeContext {
  trx: UserTransaction;
  userId: string;
  deps: ChangeDeps;
  workout: DecodedRow<'workouts'>;
  tree: WorkoutTree;
  sheets: SheetExercise<StoredSet>[];
  isFree: boolean;
  /** A coach manages the lifter's plans: what is changed while training stays with the workout. */
  isManaged: boolean;
  /** The moment of the change: when the lifter made it, never later than now. */
  at: Instant;
  sheet(place: ExercisePlace): SheetExercise<StoredSet> | undefined;
  row(place: ExercisePlace): ExerciseRow | undefined;
  write(rows: Rows): Promise<void>;
  /** A row of the workout exercise with `change` in it; made when there is none yet. */
  exerciseWith(place: ExercisePlace, change: Partial<ExerciseData>): { id: string; rows: Rows };
  workoutWith(change: Partial<RowDataOf<'workouts'>>): Rows;
  moment(...stored: Instant[]): Instant;
}

const isAt = (place: ExercisePlace) => (row: ExerciseRow) =>
  row.exercise.data.exercise_id === place.exercise_id &&
  row.exercise.data.slot_id === place.slot_id;

function sameData(before: object, change: object): boolean {
  const stored = before as Record<string, unknown>;
  return Object.entries(change).every(
    ([field, value]) => JSON.stringify(stored[field] ?? null) === JSON.stringify(value ?? null),
  );
}

/** When the change was made, as its client says, but within the workout and not in the future. */
function momentOf(workout: DecodedRow<'workouts'>, now: Instant, at: string | undefined): Instant {
  const { completed_at, started_at } = workout.data;
  // What is changed in a finished workout is dated within it, as in the app.
  if (completed_at !== null) return completed_at as Instant;
  if (at === undefined || at > now) return now;
  return (at < started_at ? started_at : at) as Instant;
}

export async function changeContext(
  deps: ChangeDeps,
  trx: UserTransaction,
  { userId, isManaged }: { userId: string; isManaged: boolean },
  workoutId: string,
  at: string | undefined,
): Promise<ChangeContext | null> {
  const tree = await deps.reads.get(trx, workoutId);
  if (tree === null) return null;
  const { workout } = tree;
  const plan = await deps.workoutPlan(trx, workout);
  const sheets = sheetsOf(tree, plan);
  const moment = (...stored: Instant[]) => writeMoment(deps.now, ...stored);
  const row = (place: ExercisePlace) => tree.exercises.filter(isAt(place)).at(-1);
  return {
    ...{ trx, userId, deps, workout, tree, sheets, moment, row, isManaged },
    isFree: workout.data.program_id === null,
    at: momentOf(workout, moment(), at),
    sheet: (place) =>
      sheets.find((s) => s.exerciseId === place.exercise_id && s.slotId === place.slot_id),
    write: async (rows) => {
      if (rows.length > 0) await writeThrough(deps.writer, trx, userId, rows);
    },
    exerciseWith(place, change) {
      const stored = row(place)?.exercise;
      if (stored !== undefined) {
        if (sameData(stored.data, change)) return { id: stored.id, rows: [] };
        const data = ROW_DATA.workout_exercises.parse({ ...stored.data, ...change });
        const at = moment(stored.updatedAt);
        return { id: stored.id, rows: [liveRow('workout_exercises', stored.id, at, data)] };
      }
      const id = deps.newId();
      const positions = tree.exercises.map(({ exercise }) => exercise.data.position + 1);
      const data = ROW_DATA.workout_exercises.parse({
        workout_id: workout.id,
        position: Math.max(0, ...positions),
        ...{ exercise_id: place.exercise_id, slot_id: place.slot_id },
        ...change,
      });
      return { id, rows: [liveRow('workout_exercises', id, moment(), data)] };
    },
    workoutWith(change) {
      if (sameData(workout.data, change)) return [];
      const data = ROW_DATA.workouts.parse({ ...workout.data, ...change });
      return [liveRow('workouts', workout.id, moment(workout.updatedAt), data)];
    },
  };
}

/** The exercise of a change; refused when the workout does not have it. */
export function requireSheet(
  context: ChangeContext,
  place: ExercisePlace,
): SheetExercise<StoredSet> {
  const sheet = context.sheet(place);
  if (sheet === undefined)
    throw new ApiError(404, 'exercise_not_in_workout', 'The workout has no such exercise');
  return sheet;
}

/** The plan a free workout carries, or an empty one for a workout that started from nothing. */
export function ownPlan(workout: DecodedRow<'workouts'>): JsonRecord & { slots: JsonRecord[] } {
  const { plan, name } = workout.data;
  const document: JsonRecord = isRecord(plan) ? plan : { id: workout.id, name: name ?? '' };
  const slots = document['slots'];
  return { ...document, slots: Array.isArray(slots) ? slots.filter(isRecord) : [] };
}

/** The rows of a free workout whose plan has other slots. */
export const planWith = (context: ChangeContext, slots: readonly JsonRecord[]): Rows =>
  context.workoutWith({
    plan: { ...ownPlan(context.workout), slots } as unknown as RowDataOf<'workouts'>['plan'],
  });

/** The day of the run the workout is; null for one outside a program. */
export function runDay({ workout }: ChangeContext) {
  const { program_id, cycle, week_number, day_id } = workout.data;
  if (program_id === null || cycle === null || week_number === null || day_id === null) return null;
  return { program_id, cycle, week_number, day_id };
}
