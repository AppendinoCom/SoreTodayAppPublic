import { readLifterCalendar } from '../../../db/lifter-calendar.js';
import type { UserScope, UserTransaction } from '../../../db/user-scope.js';
import { localDay } from '../../../engine/calendar/lifter-calendar.js';
import { guidedResultOf } from '../../../engine/cardio/guided-result.js';
import { notesOfWorkout, type ProgramPlace } from '../../../engine/notes/exercise-notes.js';
import { isRecord } from '../../../engine/plan/program-day.js';
import {
  recordEvents,
  sessionsByWorkout,
  type RecordSession,
} from '../../../engine/stats/records.js';
import { volumeOf } from '../../../engine/stats/weekly-volume.js';
import type { ExerciseNoteResource } from '../../../model/exercise-note.js';
import type { WorkoutTree, WorkoutsRepository } from '../workouts.repository.js';
import { workoutView } from '../workouts.service.js';
import type { LiveWorkoutRepository } from '../live/live.repository.js';
import { doneIn } from './done-exercises.js';
import { previousAlike } from './summary.repository.js';
import type { WorkoutSummary } from './summary.schemas.js';
import {
  routineOfferOf,
  saveAsRoutine,
  updateRoutine,
  type RoutineOfWorkoutDeps,
} from './workout-routine.js';

interface TrainedFacts {
  name: string;
  primary_muscles: string[];
  secondary_muscles: string[];
  input_mode: string | null;
}

interface WrittenNote {
  exerciseId: string;
  createdAt: string;
  position: ProgramPlace | null;
  view: ExerciseNoteResource;
}

export interface WorkoutSummaryDeps extends RoutineOfWorkoutDeps {
  scope: UserScope;
  reads: WorkoutsRepository;
  live: Pick<LiveWorkoutRepository, 'earlier'>;
  facts(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, TrainedFacts>>;
  /** Every note on these exercises. */
  notesOn(trx: UserTransaction, exerciseIds: readonly string[]): Promise<WrittenNote[]>;
}

export interface WorkoutSummaryService {
  /** What a workout came to; null when there is none. */
  summary(userId: string, workoutId: string): Promise<WorkoutSummary | null>;
  /** Keeps the workout as a new routine and answers its id. */
  saveAsRoutine(userId: string, workoutId: string, name: string): Promise<string | null>;
  /** Brings the routine it was trained from up to it and answers its id. */
  updateRoutine(userId: string, workoutId: string): Promise<string | null>;
}

type Facts = Map<string, TrainedFacts>;

/** The bests the workout beat, exercise by exercise. */
async function recordsOf(
  deps: WorkoutSummaryDeps,
  trx: UserTransaction,
  { workout, ...tree }: WorkoutTree,
  facts: Facts,
): Promise<WorkoutSummary['records']> {
  const startedAt = workout.data.started_at;
  const own = doneIn({ workout, ...tree });
  const ids = [...new Set(own.map((exercise) => exercise.exerciseId))];
  const before = { startedAt, workoutId: workout.id };
  const earlier = await deps.live.earlier(trx, ids, before);
  const session = (of: { exerciseId: string; sets: readonly RecordSession['sets'][number][] }) => ({
    ...{ workoutId: workout.id, startedAt, exerciseId: of.exerciseId, sets: [...of.sets] },
  });
  const sessions = [
    // Of the workouts before only what they reached counts, not which one it was.
    ...earlier.map((e) => ({ ...session(e), workoutId: e.startedAt, startedAt: e.startedAt })),
    ...own.map(session),
  ];
  const byDistance = new Set(ids.filter((id) => facts.get(id)?.input_mode === 'distance'));
  return recordEvents(sessionsByWorkout(sessions), byDistance)
    .filter((event) => event.workoutId === workout.id)
    .toSorted((a, b) => ids.indexOf(a.exerciseId) - ids.indexOf(b.exerciseId))
    .map(({ exerciseId, kind, value, previous, weight, reps, seconds, meters }) => ({
      ...{ exercise_id: exerciseId, name: facts.get(exerciseId)?.name ?? null },
      ...{ kind, value, previous, weight, reps, seconds, meters },
    }));
}

function musclesOf(tree: WorkoutTree, facts: Facts): WorkoutSummary['muscles'] {
  const work = doneIn(tree).map(({ exerciseId, sets }) => ({
    primaryMuscles: facts.get(exerciseId)?.primary_muscles ?? [],
    secondaryMuscles: facts.get(exerciseId)?.secondary_muscles ?? [],
    sets,
  }));
  return volumeOf(work).muscles.map(({ muscle, sets, directSets, indirectSets }) => ({
    ...{ muscle, sets, direct_sets: directSets, indirect_sets: indirectSets },
  }));
}

/** How the guided session of a workout with a plan of its own kept to its range. */
function guidedOf({ workout, exercises }: WorkoutTree): WorkoutSummary['guided'] {
  const slots = workout.data.plan?.['slots'];
  if (!Array.isArray(slots)) return null;
  const result = guidedResultOf(
    slots.filter(isRecord),
    exercises.map(({ exercise, sets }) => ({
      slotId: exercise.data.slot_id,
      sets: sets.map(({ data }) => ({
        ...{ type: data.type, index: data.set_index },
        zones: data.cardio?.zones ?? null,
      })),
    })),
  );
  if (result === null) return null;
  const { intent, inRange, measured } = result;
  return { intent, in_range_seconds: inRange, measured_seconds: measured };
}

/** The note written on each exercise during the workout, the latest where there are more. */
async function notesOf(
  deps: WorkoutSummaryDeps,
  trx: UserTransaction,
  { workout, exercises }: WorkoutTree,
): Promise<WorkoutSummary['notes']> {
  const exerciseIds = [...new Set(exercises.map(({ exercise }) => exercise.data.exercise_id))];
  const written = await deps.notesOn(trx, exerciseIds);
  if (written.length === 0) return [];
  const calendar = await readLifterCalendar(trx);
  const dayOf = (moment: string) => localDay(moment, calendar);
  const { program_id: programId, cycle, week_number: weekNumber, day_id: dayId } = workout.data;
  const position =
    programId === null || cycle === null || weekNumber === null || dayId === null
      ? null
      : { programId, cycle, weekNumber, dayId };
  const of = { exerciseIds, day: dayOf(workout.data.started_at), position };
  const newest = notesOfWorkout(of, written, dayOf).toSorted((a, b) =>
    a.createdAt < b.createdAt ? 1 : -1,
  );
  return exerciseIds.flatMap((id) => {
    const note = newest.find(({ exerciseId }) => exerciseId === id);
    return note === undefined ? [] : [{ exercise_id: id, note: note.view }];
  });
}

async function previousOf(deps: WorkoutSummaryDeps, trx: UserTransaction, tree: WorkoutTree) {
  const id = await previousAlike(trx, tree.workout);
  const previous = id === null ? null : await deps.reads.get(trx, id);
  if (previous === null) return null;
  const { workout } = previous;
  return {
    ...{ id: workout.id, started_at: workout.data.started_at },
    totals: workoutView(previous).totals,
  };
}

export function createWorkoutSummaryService(deps: WorkoutSummaryDeps): WorkoutSummaryService {
  const inWorkout = <T>(
    userId: string,
    workoutId: string,
    work: (of: { trx: UserTransaction; userId: string; tree: WorkoutTree }) => Promise<T>,
  ): Promise<T | null> =>
    deps.scope(userId, async (trx) => {
      const tree = await deps.reads.get(trx, workoutId);
      return tree === null ? null : work({ trx, userId, tree });
    });
  return {
    summary: (userId, workoutId) =>
      inWorkout(userId, workoutId, async ({ trx, tree }) => {
        const ids = tree.exercises.map(({ exercise }) => exercise.data.exercise_id);
        const facts = await deps.facts(trx, [...new Set(ids)]);
        return {
          totals: workoutView(tree).totals,
          records: await recordsOf(deps, trx, tree, facts),
          muscles: musclesOf(tree, facts),
          guided: guidedOf(tree),
          notes: await notesOf(deps, trx, tree),
          previous: await previousOf(deps, trx, tree),
          routine_offer: await routineOfferOf(deps, trx, tree),
        };
      }),
    saveAsRoutine: (userId, workoutId, name) =>
      inWorkout(userId, workoutId, (of) => saveAsRoutine(deps, of, name)),
    updateRoutine: (userId, workoutId) =>
      inWorkout(userId, workoutId, (of) => updateRoutine(deps, of)),
  };
}
