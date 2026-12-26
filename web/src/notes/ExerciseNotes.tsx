import { ArrowDown, ArrowUp, Pencil, Trash2 } from 'lucide-react';
import { useState } from 'react';
import type { ExerciseNote } from '../api/types';
import { formatDay } from '../lib/format';
import { dayOf } from '../stats/moment';
import { ConfirmDialog } from '../ui/ConfirmDialog';
import { Menu } from '../ui/Menu';
import { NoteDialog } from './NoteDialog';
import { t } from '../text/text';

/** What can be done with the notes on an exercise. */
export interface NoteActions {
  /** A new note without an id, else other words for that one. */
  save(text: string, id: string | null): void;
  remove(id: string): void;
  order(ids: string[]): void;
}

/** "Tue, Dec 22 · cycle 1, week 3 · edited", as the app has it. */
export const noteFacts = ({ created_at, edited_at, cycle, week_number }: ExerciseNote): string =>
  [
    formatDay(dayOf(created_at)),
    cycle !== null &&
      week_number !== null &&
      t('cycle {cycle}, week {week}', { cycle, week: week_number }),
    edited_at !== null && t('edited'),
  ]
    .filter(Boolean)
    .join(' · ');

function moved(ids: readonly string[], at: number, step: 1 | -1): string[] {
  const next = [...ids];
  [next[at], next[at + step]] = [next[at + step]!, next[at]!];
  return next;
}

type Asked =
  { kind: 'write'; note: ExerciseNote | null } | { kind: 'delete'; note: ExerciseNote } | null;

/** The dialogs of the notes: writing one, rewriting one, deleting one. */
export function useNoteDialogs({ save, remove }: Pick<NoteActions, 'save' | 'remove'>) {
  const [asked, setAsked] = useState<Asked>(null);
  const close = () => setAsked(null);
  const dialogs = (
    <>
      {asked?.kind === 'write' && (
        <NoteDialog
          title={asked.note ? t('Edit note') : t('Add note')}
          hint={t('How it went, a machine setting to remember…')}
          initial={asked.note?.text ?? ''}
          onSave={(text) => {
            save(text, asked.note?.id ?? null);
            close();
          }}
          onClose={close}
        />
      )}
      <ConfirmDialog
        open={asked?.kind === 'delete'}
        title={t('Delete this note?')}
        body={t('It cannot be brought back.')}
        confirmLabel={t('Delete note')}
        danger
        onConfirm={() => {
          if (asked?.kind === 'delete') remove(asked.note.id);
          close();
        }}
        onCancel={close}
      />
    </>
  );
  return {
    dialogs,
    write: (note: ExerciseNote | null) => setAsked({ kind: 'write', note }),
    askDelete: (note: ExerciseNote) => setAsked({ kind: 'delete', note }),
  };
}

/** The notes on an exercise in the lifter's order; the first is the one a workout shows. */
export function NoteList({
  notes,
  actions,
  onEdit,
  onDelete,
}: {
  notes: readonly ExerciseNote[];
  actions: Pick<NoteActions, 'order'>;
  onEdit: (note: ExerciseNote) => void;
  onDelete: (note: ExerciseNote) => void;
}) {
  const ids = notes.map(({ id }) => id);
  return (
    <ul className="divide-y divide-line" data-testid="exercise-notes">
      {notes.map((note, at) => (
        <li key={note.id} className="flex items-start gap-2 py-2.5">
          <div className="min-w-0 flex-1">
            <p className="whitespace-pre-line break-words text-sm">{note.text}</p>
            <p className="mt-0.5 text-xs text-mu">{noteFacts(note)}</p>
          </div>
          <Menu
            label={t('Options of the note')}
            items={[
              { label: t('Edit note'), icon: <Pencil size={14} />, onSelect: () => onEdit(note) },
              {
                ...{ label: t('Move up'), icon: <ArrowUp size={14} />, disabled: at === 0 },
                onSelect: () => actions.order(moved(ids, at, -1)),
              },
              {
                ...{ label: t('Move down'), icon: <ArrowDown size={14} /> },
                disabled: at === notes.length - 1,
                onSelect: () => actions.order(moved(ids, at, 1)),
              },
              {
                ...{
                  label: t('Delete note'),
                  icon: <Trash2 size={14} />,
                  danger: true,
                  ruled: true,
                },
                onSelect: () => onDelete(note),
              },
            ]}
          />
        </li>
      ))}
    </ul>
  );
}
