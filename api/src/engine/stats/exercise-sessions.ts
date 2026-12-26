import { summarizeSession, type SessionSummary } from './exercise-history.js';
import {
  byMoment,
  weekKindAt,
  type LogSet,
  type LogWorkout,
  type ProgramPosition,
  type Programs,
} from './log.js';
import type { WeekKind } from '../plan/week-kind.js';
import { isWorkSet } from './sets.js';

/** Every time an exercise was done, with its sets and where in a program (the app's `sessionsOf`). */

export interface DetailedSession extends SessionSummary {
  /** The name the workout carries, for one outside a program. */
  name: string | null;
  position: ProgramPosition | null;
  /** An intro or a deload week is light on purpose and never read as a step back. */
  weekKind: WeekKind;
  /** Most reps in one work set. */
  mostReps: number | null;
  /** Reps of all work sets together. */
  totalReps: number;
  sets: LogSet[];
}

const TYPE_FIRST = (set: LogSet): number => (set.type === 'warmup' ? 0 : 1);

/** Oldest first; an exercise done twice in a workout makes one session. */
export function detailedSessions(
  workouts: readonly LogWorkout[],
  exerciseId: string,
  programs: Programs,
): DetailedSession[] {
  return workouts
    .flatMap((workout) => {
      const sets = workout.exercises
        .filter((exercise) => exercise.exerciseId === exerciseId)
        .flatMap((exercise) => [...exercise.sets].sort((a, b) => TYPE_FIRST(a) - TYPE_FIRST(b)));
      if (sets.length === 0) return [];
      const reps = sets.filter(isWorkSet).flatMap((set) => set.reps ?? []);
      return [
        {
          ...summarizeSession({ workoutId: workout.id, startedAt: workout.startedAt, sets }),
          name: workout.name,
          position: workout.position,
          weekKind: weekKindAt(workout.position, programs),
          mostReps: reps.length === 0 ? null : Math.max(...reps),
          totalReps: reps.reduce((sum, count) => sum + count, 0),
          sets,
        },
      ];
    })
    .sort((a, b) => byMoment(a.startedAt, b.startedAt));
}
