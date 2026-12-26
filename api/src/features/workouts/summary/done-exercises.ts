import { setTypeOrder } from '../../../engine/set-types.js';
import type { DoneExercise } from '../../../engine/workout/sheet-types.js';
import type { WorkoutTree } from '../workouts.repository.js';

/** The exercises of a workout as the rules of the app read them, their sets in order. */
export const doneIn = (tree: WorkoutTree): DoneExercise[] =>
  tree.exercises.map(({ exercise: { data }, sets }) => ({
    exerciseId: data.exercise_id,
    slotId: data.slot_id,
    skipped: data.skipped,
    completedAt: data.completed_at,
    extraSets: data.extra_sets,
    removedSets: data.removed_sets,
    sets: sets
      .map(({ data: set }) => ({
        ...set,
        index: set.set_index,
        weightText: set.weight_text,
        loggedAt: set.logged_at,
        modifiedAt: set.modified_at,
      }))
      .sort((a, b) => setTypeOrder(a.type) - setTypeOrder(b.type) || a.index - b.index),
  }));
