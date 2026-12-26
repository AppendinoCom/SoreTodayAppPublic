import type { Instant } from '../../../engine/sync/instant.js';
import { ApiError } from '../../../plugins/api-error.js';
import type { ChangeContext } from './change-context.js';
import type { SheetChange } from './live.schemas.js';

/** What the lifter writes down while training: on an exercise, or on the workout. */

type Of<K extends SheetChange['kind']> = Extract<SheetChange, { kind: K }>;
export type NoteChange = Of<'save_note' | 'delete_note' | 'order_notes' | 'note_workout'>;

const KINDS: readonly string[] = ['save_note', 'delete_note', 'order_notes', 'note_workout'];
export const isNoteChange = (change: SheetChange): change is NoteChange =>
  KINDS.includes(change.kind);

const on = (context: ChangeContext, exerciseId: string) => ({
  ...{ trx: context.trx, userId: context.userId, exerciseId },
});

/** A new note, or other words for the one of `note_id`. */
async function saveNote(context: ChangeContext, change: Of<'save_note'>): Promise<void> {
  const { deps, workout } = context;
  // The lifter's own moment names the note, so one sent twice stays one.
  const at = (change.at as Instant | undefined) ?? context.moment();
  const { note_id: id, text } = change;
  if (id === null) {
    const { program_id, cycle, week_number, day_id } = workout.data;
    const position = { program_id, cycle, week_number, day_id };
    await deps.notes.add(on(context, change.exercise_id), { text, at, position });
    return;
  }
  if (!(await deps.notes.rewrite(on(context, change.exercise_id), id, text, at)))
    throw new ApiError(404, 'note_not_found', 'There is no such note');
}

export async function applyNote(context: ChangeContext, change: NoteChange): Promise<void> {
  switch (change.kind) {
    case 'save_note':
      return saveNote(context, change);
    case 'delete_note':
      // One that is gone already is fine.
      await context.deps.notes.remove(on(context, change.exercise_id), change.note_id);
      return;
    case 'order_notes':
      return context.deps.notes.order(on(context, change.exercise_id), change.note_ids);
    case 'note_workout':
      return context.write(context.workoutWith({ note: change.text.trim() || null }));
  }
}
