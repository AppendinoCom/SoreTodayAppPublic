import type { UserScope } from '../../../db/user-scope.js';
import { changeContext, type ChangeContext, type ChangeDeps } from './change-context.js';
import {
  addExercise,
  completeExercise,
  orderExercises,
  removeExercise,
  resetExercise,
  resetWorkout,
  skipExercise,
} from './exercise-changes.js';
import { liveWorkoutOf } from './live-sheet.js';
import type { LiveWorkout, SheetChange } from './live.schemas.js';
import { applyNote, isNoteChange, type NoteChange } from './note-changes.js';
import { editSlot, swapExercise } from './plan-changes.js';
import { undoReadiness } from './readiness-changes.js';
import { addSet, logSet, removeSet, restTaken, unlogSet } from './set-changes.js';

/** A workout in progress is offered on every screen this long after its start, as in the app. */
const RUNNING_WINDOW_MS = 12 * 60 * 60 * 1000;

export interface LiveWorkoutDeps extends ChangeDeps {
  scope: UserScope;
  /** Whether a coach manages the lifter's plans, so only the coach changes them. */
  isManaged(userId: string): Promise<boolean>;
}

export interface LiveWorkoutService {
  /** The workout going on now, started here or on the phone; null without one. */
  running(userId: string): Promise<LiveWorkout | null>;
  /** A workout laid out to be trained: exercises, sets, last time's values. */
  sheet(userId: string, workoutId: string): Promise<LiveWorkout | null>;
  /** Applies changes in order, all or none, and answers with the workout after them. */
  change(
    userId: string,
    workoutId: string,
    changes: readonly SheetChange[],
  ): Promise<LiveWorkout | null>;
}

type WholeChange = Extract<
  SheetChange,
  { kind: 'reset_workout' | 'order_exercises' | 'undo_readiness' }
>;

const isWholeChange = (change: SheetChange): change is WholeChange =>
  ['reset_workout', 'order_exercises', 'undo_readiness'].includes(change.kind);

/** A change of the workout as a whole, not of one exercise in it. */
function applyWhole(context: ChangeContext, change: WholeChange): Promise<void> {
  switch (change.kind) {
    case 'reset_workout':
      return resetWorkout(context);
    case 'order_exercises':
      return orderExercises(context, change.places);
    case 'undo_readiness':
      return undoReadiness(context);
  }
}

function applyTraining(
  context: ChangeContext,
  change: Exclude<SheetChange, NoteChange | WholeChange>,
): Promise<void> {
  switch (change.kind) {
    case 'log_set':
      return logSet(context, change, change.values);
    case 'unlog_set':
      return unlogSet(context, change);
    case 'add_set':
      return addSet(context, change);
    case 'remove_set':
      return removeSet(context, change);
    case 'rest_taken':
      return restTaken(context, change, change.seconds);
    case 'skip_exercise':
      return skipExercise(context, change, change.skipped);
    case 'complete_exercise':
      return completeExercise(context, change, change.completed);
    case 'add_exercise':
      return addExercise(context, change);
    case 'remove_exercise':
      return removeExercise(context, change);
    case 'reset_exercise':
      return resetExercise(context, change);
    case 'swap_exercise':
      return swapExercise(context, change, change);
    case 'edit_slot':
      return editSlot(context, change, change);
  }
}

function apply(context: ChangeContext, change: SheetChange): Promise<void> {
  if (isNoteChange(change)) return applyNote(context, change);
  return isWholeChange(change) ? applyWhole(context, change) : applyTraining(context, change);
}

export function createLiveWorkoutService(deps: LiveWorkoutDeps): LiveWorkoutService {
  const { scope, reads, live } = deps;
  const sheetOf = async (trx: ChangeContext['trx'], id: string, isManaged: boolean) => {
    const tree = await reads.get(trx, id);
    return tree === null ? null : liveWorkoutOf(deps, trx, tree, isManaged);
  };
  return {
    async running(userId) {
      const isManaged = await deps.isManaged(userId);
      return scope(userId, async (trx) => {
        const since = new Date(deps.now().getTime() - RUNNING_WINDOW_MS).toISOString();
        const open = await live.latestOpen(trx, since);
        return open === null ? null : sheetOf(trx, open.id, isManaged);
      });
    },
    async sheet(userId, workoutId) {
      const isManaged = await deps.isManaged(userId);
      return scope(userId, (trx) => sheetOf(trx, workoutId, isManaged));
    },
    async change(userId, workoutId, changes) {
      const isManaged = await deps.isManaged(userId);
      return scope(userId, async (trx) => {
        for (const change of changes) {
          // Each change is made to the workout as the one before it left it.
          const lifter = { userId, isManaged };
          const context = await changeContext(deps, trx, lifter, workoutId, change.at);
          if (context === null) return null;
          await apply(context, change);
        }
        return sheetOf(trx, workoutId, isManaged);
      });
    },
  };
}
