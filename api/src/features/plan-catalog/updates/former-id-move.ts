import { writeMoment, writeThrough, type RowWriter } from '../../../db/row-writer.js';
import type { UserTransaction } from '../../../db/user-scope.js';
import { noteIdOf } from '../../../engine/notes/exercise-notes.js';
import {
  substitutionsOfToday,
  type FormerExercises,
  type FormerIds,
  type UpdateExercise,
} from '../../../engine/plan-update/former-exercises.js';
import {
  documentOfToday,
  withFormerDefaults,
  withoutPinsOfSwapped,
} from '../../../engine/plan-update/former-ids.js';
import { videosSetBefore } from '../../../engine/plan-update/exercise-refresh.js';
import { dayDocument, documentOf, planOf, type Plan } from '../../../engine/plan-update/plan.js';
import type { JsonRecord } from '../../../engine/plan/program-day.js';
import { parseInstant, type Instant } from '../../../engine/sync/instant.js';
import type { RowDataOf } from '../../../model/rows.js';
import { createRowDraft, type RowDraft } from './row-draft.js';
import { swapOf, updateExerciseOf, type UpdatesRepository } from './updates.repository.js';

/** What brings a former id of an exercise together with the one it has today. */
export interface FormerIdMove {
  /** The plan that was just brought in, with its exercises. */
  brought: Plan;
  /** The exercises the lifter had before that. */
  known: ReadonlyMap<string, UpdateExercise>;
  former: FormerExercises;
  /** The slots of a program that have another id in its new version. */
  slots?: { programId: string; ids: FormerIds };
}

export interface FormerIdMoveDeps {
  writer: RowWriter;
  updates: UpdatesRepository;
  now: () => Date;
}

const NO_IDS: FormerIds = new Map();

/** An exercise of the lifter's own that goes by a former id is another one and stays. */
function idsToMove({ brought, known, former }: FormerIdMove): FormerIds {
  const ids = former.idsBefore(brought.exercises.map(({ id }) => String(id)));
  return new Map([...ids].filter(([before]) => known.get(before)?.source === 'program'));
}

/** Lets a plan that relies on what a former exercise says say it itself (`_keepWords`). */
function keepWords(draft: RowDraft, ids: FormerIds): void {
  const known = new Map(
    draft.all('exercises').map(([id, data]) => [id, updateExerciseOf({ id, data })]),
  );
  const kept = (document: JsonRecord): [Plan, Plan] => {
    const before = planOf(document);
    return [before, withFormerDefaults(before, ids, known)];
  };
  const isFormer = (document: unknown) => names(document, ids);
  for (const [programId, data] of draft.all('programs')) {
    if (isFormer(data.original))
      draft.change('programs', programId, { original: documentOf(kept(data.original!)[1]) });
    if (!isFormer(data.document)) continue;
    const [before, after] = kept(data.document);
    draft.change('programs', programId, { document: documentOf(after) });
    // A swap on a slot that says more itself now does not take that over.
    for (const [id, swap] of draft.all('slot_changes')) {
      if (swap.program_id !== programId) continue;
      const [{ patch } = swap] = withoutPinsOfSwapped([swapOf({ id, data: swap })], before, after);
      draft.change('slot_changes', id, { patch: patch as typeof swap.patch });
    }
  }
  for (const [id, { document }] of draft.all('routines')) {
    if (!isFormer(document)) continue;
    const [, { days }] = kept({ id, name: document.name, days: [document] });
    draft.change('routines', id, { document: dayDocument(days[0]!) });
  }
}

/** Whether a document names one of the ids, as a value or as a key. */
const names = (document: unknown, ids: FormerIds): boolean => {
  const text = JSON.stringify(document ?? null);
  return [...ids.keys()].some((id) => text.includes(JSON.stringify(id)));
};

/** The documents that name exercises and slots, by the field they are in. */
const DOCUMENTS = [
  ['programs', 'document'],
  ['programs', 'original'],
  ['routines', 'document'],
  ['slot_changes', 'patch'],
  ['workouts', 'plan'],
  ['workouts', 'slot_patches'],
  ['workouts', 'exercise_order'],
] as const;

function renameInDocuments(draft: RowDraft, ids: FormerIds): void {
  for (const [collection, field] of DOCUMENTS)
    for (const [id, data] of draft.all(collection)) {
      const document = (data as unknown as JsonRecord)[field];
      if (names(document, ids))
        draft.change(collection, id, { [field]: documentOfToday(document, ids) });
    }
}

/**
 * A note is found again by an id made of its exercise and the moment it was written, so the id
 * moves with it. Two of the same moment are told apart by a millisecond.
 */
function moveNotes(draft: RowDraft, ids: FormerIds): void {
  const taken = new Set(draft.all('exercise_notes').map(([id]) => id));
  for (const [id, note] of draft.all('exercise_notes')) {
    const exercise_id = ids.get(note.exercise_id);
    if (exercise_id === undefined) continue;
    let created_at = note.created_at as Instant;
    while (taken.has(noteIdOf(exercise_id, created_at))) created_at = millisecondAfter(created_at);
    const now = noteIdOf(exercise_id, created_at);
    taken.add(now);
    draft.remove('exercise_notes', id);
    draft.put('exercise_notes', now, { ...note, exercise_id, created_at });
  }
}

const millisecondAfter = (moment: Instant): Instant => {
  const next = new Date(Date.parse(moment) + 1).toISOString();
  return parseInstant(`${next.slice(0, 23)}${moment.slice(23, 26)}Z`)!;
};

/** Progress counts from the later of the two moments. */
function moveResets(draft: RowDraft, ids: FormerIds): void {
  for (const [id, { reset_at }] of draft.all('progress_resets')) {
    const now = ids.get(id);
    if (now === undefined) continue;
    draft.remove('progress_resets', id);
    const own = draft.get('progress_resets', now);
    if (own === null || own.reset_at <= reset_at) draft.put('progress_resets', now, { reset_at });
  }
}

/** Everything about the exercises, wherever it is (`ofExercises`). */
function moveExercises(draft: RowDraft, ids: FormerIds): void {
  keepWords(draft, ids);
  for (const [id, { exercise_id }] of draft.all('workout_exercises'))
    draft.change('workout_exercises', id, { exercise_id: ids.get(exercise_id) ?? exercise_id });
  moveNotes(draft, ids);
  moveResets(draft, ids);
  renameInDocuments(draft, ids);
  for (const [id, { substitution_ids }] of draft.all('exercises')) {
    if (names(substitution_ids, ids))
      draft.change('exercises', id, {
        substitution_ids: substitutionsOfToday(substitution_ids, ids, id),
      });
    // Not deleted: a file from another device may still name it.
    if (ids.has(id)) draft.change('exercises', id, { is_archived: true });
  }
}

/** The places of the slots in the workouts of their program (`ofSlots`). */
function moveSlots(draft: RowDraft, { programId, ids }: { programId: string; ids: FormerIds }) {
  const workouts = draft.all('workouts').filter(([, data]) => data.program_id === programId);
  const own = new Set(workouts.map(([id]) => id));
  for (const [id, { workout_id, slot_id }] of draft.all('workout_exercises'))
    if (own.has(workout_id) && slot_id !== null)
      draft.change('workout_exercises', id, { slot_id: ids.get(slot_id) ?? slot_id });
  for (const [id, { slot_patches, exercise_order }] of workouts)
    draft.change('workouts', id, {
      slot_patches: documentOfToday(slot_patches, ids) as RowDataOf<'workouts'>['slot_patches'],
      exercise_order: documentOfToday(exercise_order, ids) as string[] | null,
    });
}

/**
 * Moves what the lifter logged, wrote and planned under a former id of an exercise to the id it
 * has today, so its history is one again (the app's `FormerIdMove`). Call it in the transaction
 * that brings the exercise of today in. Only rows that change are written, so a second move has
 * nothing to do.
 */
export async function moveFormerIds(
  deps: FormerIdMoveDeps,
  trx: UserTransaction,
  userId: string,
  move: FormerIdMove,
): Promise<void> {
  const ids = idsToMove(move);
  const slots = move.slots ?? { programId: '', ids: NO_IDS };
  if (ids.size === 0 && slots.ids.size === 0) return;
  const draft = createRowDraft(await deps.updates.naming(trx, ids, slots));
  for (const [id, video_url] of videosSetBefore(ids, move.brought, move.known, move.former))
    draft.change('exercises', id, { video_url });
  if (ids.size > 0) moveExercises(draft, ids);
  if (slots.ids.size > 0) moveSlots(draft, slots);
  const at = writeMoment(deps.now, ...draft.moments());
  await writeThrough(deps.writer, trx, userId, draft.changed(at));
}
