import { compactInstant, type Instant } from '../sync/instant.js';

/**
 * The lifter's notes on exercises, as the app keeps them (`domain/notes/note_order.dart`,
 * `domain/stats/workout_notes.dart`).
 */

export interface PlacedNote {
  id: string;
  createdAt: string;
  /** Its place among the notes of its exercise; null for one never placed. */
  sortOrder: number | null;
}

/**
 * The notes of one exercise in the lifter's order: the placed ones by their place, then the others
 * newest first. The first is the one a workout shows.
 */
export function orderedNotes<N extends PlacedNote>(notes: readonly N[]): N[] {
  const newestFirst = (a: N, b: N) =>
    a.createdAt < b.createdAt ? 1 : a.createdAt > b.createdAt ? -1 : 0;
  return notes.toSorted((a, b) => {
    if (a.sortOrder !== null && b.sortOrder !== null)
      return a.sortOrder - b.sortOrder || newestFirst(a, b);
    if (a.sortOrder !== null) return -1;
    if (b.sortOrder !== null) return 1;
    return newestFirst(a, b);
  });
}

/** The places to save so the notes stand as in `ordered`: only those not there already. */
export const placesToSave = (ordered: readonly PlacedNote[]): { id: string; place: number }[] =>
  ordered.flatMap(({ id, sortOrder }, place) => (sortOrder === place ? [] : [{ id, place }]));

/** The id the app gives a note (`ExerciseRepository._noteId`), so both write one row. */
export const noteIdOf = (exerciseId: string, createdAt: Instant): string =>
  `${exerciseId}@${compactInstant(createdAt)}`;

/** Where in a program a workout was trained or a note written. */
export interface ProgramPlace {
  programId: string;
  cycle: number;
  weekNumber: number;
  dayId: string;
}

const isSamePlace = (a: ProgramPlace, b: ProgramPlace): boolean =>
  a.programId === b.programId &&
  a.cycle === b.cycle &&
  a.weekNumber === b.weekNumber &&
  a.dayId === b.dayId;

/**
 * The notes written during a workout: on one of its exercises, at the same place in the program
 * or, where a note or the workout has none, on the same day.
 */
export const notesOfWorkout = <
  N extends { exerciseId: string; createdAt: string; position: ProgramPlace | null },
>(
  workout: { exerciseIds: readonly string[]; day: string; position: ProgramPlace | null },
  notes: readonly N[],
  dayOf: (moment: string) => string,
): N[] =>
  notes.filter(
    ({ exerciseId, createdAt, position }) =>
      workout.exerciseIds.includes(exerciseId) &&
      (workout.position !== null && position !== null
        ? isSamePlace(workout.position, position)
        : dayOf(createdAt) === workout.day),
  );
