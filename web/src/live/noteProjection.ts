import type { ExerciseNote, LiveWorkout, SheetChange } from '../api/types';

type Of<K extends SheetChange['kind']> = Extract<SheetChange, { kind: K }>;
export type NoteChange = Of<'save_note' | 'delete_note' | 'order_notes' | 'note_workout'>;

export const isNoteChange = (change: SheetChange): change is NoteChange =>
  change.kind.endsWith('_note') || change.kind.endsWith('_notes') || change.kind === 'note_workout';

/** The notes on an exercise as they will be: a new one first, as the app puts it. */
export function withNote(
  notes: readonly ExerciseNote[],
  change: Exclude<NoteChange, { kind: 'note_workout' }>,
): ExerciseNote[] {
  if (change.kind === 'delete_note') return notes.filter((note) => note.id !== change.note_id);
  if (change.kind === 'order_notes') {
    const named = change.note_ids.flatMap((id) => notes.filter((note) => note.id === id));
    return [...named, ...notes.filter((note) => !change.note_ids.includes(note.id))];
  }
  const { note_id: rewritten, text } = change;
  const at = change.at ?? new Date().toISOString();
  if (rewritten !== null && rewritten !== undefined)
    return notes.map((note) => (note.id === rewritten ? { ...note, text, edited_at: at } : note));
  // The name the server gives it as well, so one rewritten before it was sent is found.
  const id = `${change.exercise_id}@${at}`;
  if (notes.some((note) => note.id === id)) return [...notes];
  const added = { id, text, created_at: at, edited_at: null, cycle: null, week_number: null };
  return [added, ...notes];
}

/** The workout with a note written, whichever of its exercises it is on. */
export function noted(workout: LiveWorkout, change: NoteChange): LiveWorkout {
  if (change.kind === 'note_workout') return { ...workout, note: change.text.trim() || null };
  return {
    ...workout,
    exercises: workout.exercises.map((exercise) =>
      exercise.exercise_id === change.exercise_id
        ? { ...exercise, notes: withNote(exercise.notes, change) }
        : exercise,
    ),
  };
}
