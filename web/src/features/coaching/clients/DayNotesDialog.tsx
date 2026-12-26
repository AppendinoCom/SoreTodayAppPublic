import { useMutation, useQueryClient } from '@tanstack/react-query';
import { CalendarPlus, ChevronRight, Pencil, Trash2 } from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import type { DayNote } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { clientPath, clientWorkoutPath } from '../../../coaching/clientPlace';
import { readLabel } from '../../../coaching/DayNoteCard';
import { dayNotesKey } from '../../../coaching/useDayNotes';
import { formatLongDay } from '../../../lib/format';
import { cn } from '../../../ui/cn';
import { SelectField, TextAreaField } from '../../../ui/Fields';
import { useNotice } from '../../../ui/Notice';
import { Modal } from '../../../ui/Overlay';
import { plannedState, type CalendarDayItems } from './calendarDay';
import { usePlannedTitle } from './usePlannedTitle';
import { routineText } from '../../../text/planTexts';
import { t } from '../../../text/text';

interface NoteInput {
  id: string;
  body: string;
  planned_session_id: string | null;
}

function useNoteWrites(clientId: string, day: string | null, onSaved: () => void) {
  const { api } = useAuth();
  const notice = useNotice();
  const queryClient = useQueryClient();
  const refresh = () =>
    Promise.all([
      queryClient.invalidateQueries({ queryKey: ['coach-calendar', clientId] }),
      queryClient.invalidateQueries({ queryKey: dayNotesKey }),
    ]);
  const scoped = api.forClient(clientId);
  const save = useMutation({
    mutationFn: (note: NoteInput) =>
      scoped.put<DayNote>(`/v1/day-notes/${encodeURIComponent(note.id)}`, {
        day,
        body: note.body,
        planned_session_id: note.planned_session_id,
      }),
    onSuccess: async () => {
      notice.show(t('Note saved'));
      onSaved();
      await refresh();
    },
    onError: (error) => notice.error(error),
  });
  const remove = useMutation({
    mutationFn: (id: string) => scoped.delete(`/v1/day-notes/${encodeURIComponent(id)}`),
    onSuccess: async () => {
      notice.show(t('Note deleted'));
      await refresh();
    },
    onError: (error) => notice.error(error),
  });
  return { save, remove };
}

/** What was done that day, which opens to read, and what is planned, which opens to change. */
function DayContents({ clientId, items }: { clientId: string; items: CalendarDayItems }) {
  const titleOf = usePlannedTitle();
  const planned = [...items.planned, ...items.rest];
  if (items.workouts.length === 0 && planned.length === 0)
    return <p className="text-sm text-mu">{t('Nothing done or planned.')}</p>;
  const rows = [
    ...items.workouts.map((w) => ({
      ...{
        id: w.id,
        title: routineText(w.title),
        state: w.finished ? t('Done') : t('Not finished'),
      },
      isMissed: false,
      to: clientWorkoutPath(clientId, w.id),
    })),
    ...planned.map((p) => ({
      ...{ id: p.id, title: titleOf(p), state: plannedState(p) },
      isMissed: p.status === 'missed',
      to: `${clientPath(clientId)}/plan/${encodeURIComponent(p.id)}?day=${p.day}`,
    })),
  ];
  return (
    <ul className="-mt-2 divide-y divide-divider text-sm lg:divide-line">
      {rows.map(({ id, title, state, isMissed, to }) => (
        <li key={id}>
          <Link to={to} className="group flex items-center gap-3 py-2.5">
            <span className="min-w-0 flex-1 truncate font-medium group-hover:underline">
              {title}
            </span>
            <span className={cn('shrink-0 text-xs', isMissed ? 'text-am' : 'text-mu')}>
              {state}
            </span>
            <ChevronRight size={15} className="shrink-0 text-li" aria-hidden />
          </Link>
        </li>
      ))}
    </ul>
  );
}

function NoteRow({
  note,
  about,
  onEdit,
  onDelete,
}: {
  note: DayNote;
  about: string | null;
  onEdit: () => void;
  onDelete: () => void;
}) {
  return (
    <li className="border-b border-line pb-3">
      <p className="flex items-center gap-2 text-xs text-mu">
        <span className="flex-1">
          {about ?? t('Whole day')} · {readLabel(note)}
        </span>
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Edit note')}
          onClick={onEdit}
        >
          <Pencil size={14} />
        </button>
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Delete note')}
          onClick={onDelete}
        >
          <Trash2 size={14} />
        </button>
      </p>
      <p className="mt-1 whitespace-pre-line text-sm">{note.body}</p>
    </li>
  );
}

function NoteForm({
  draft,
  editing,
  planned,
  saving,
  onChange,
  onCancel,
  onSave,
}: {
  draft: NoteInput;
  editing: boolean;
  planned: CalendarDayItems['planned'];
  saving: boolean;
  onChange: (draft: NoteInput) => void;
  onCancel: () => void;
  onSave: (draft: NoteInput) => void;
}) {
  const titleOf = usePlannedTitle();
  return (
    <form
      className="space-y-3"
      onSubmit={(event) => {
        event.preventDefault();
        if (draft.body.trim()) onSave({ ...draft, body: draft.body.trim() });
      }}
    >
      <TextAreaField
        label={editing ? t('Edit note') : t('Note for this day')}
        hint={t('Your client sees it on Today and in the week plan, also offline.')}
        rows={3}
        maxLength={2000}
        value={draft.body}
        onChange={(event) => onChange({ ...draft, body: event.target.value })}
      />
      {planned.length > 0 && (
        <SelectField
          label={t('About')}
          value={draft.planned_session_id ?? ''}
          onChange={(event) =>
            onChange({ ...draft, planned_session_id: event.target.value || null })
          }
          options={[
            { value: '', label: t('The whole day') },
            ...planned.map((p) => ({ value: p.id, label: titleOf(p) })),
          ]}
        />
      )}
      <div className="flex justify-end gap-2">
        {editing && (
          <button type="button" className="btn btn-secondary" onClick={onCancel}>
            {t('Cancel edit')}
          </button>
        )}
        <button type="submit" className="btn btn-primary" disabled={!draft.body.trim() || saving}>
          {saving ? t('Saving…') : editing ? t('Save note') : t('Add note')}
        </button>
      </div>
    </form>
  );
}

/** The notes of the day, each with the session it is about. */
function DayNotes({
  items,
  onEdit,
  onDelete,
}: {
  items: CalendarDayItems;
  onEdit: (note: NoteInput) => void;
  onDelete: (id: string) => void;
}) {
  const titleOf = usePlannedTitle();
  const titles = new Map(items.planned.map((p) => [p.id, titleOf(p)]));
  const aboutOf = (note: DayNote) =>
    note.planned_session_id
      ? (titles.get(note.planned_session_id) ?? t('A planned session'))
      : null;
  return (
    <ul className="space-y-2">
      {items.notes.map((note) => (
        <NoteRow
          key={note.id}
          note={note}
          about={aboutOf(note)}
          onEdit={() =>
            onEdit({
              id: note.id,
              body: note.body,
              planned_session_id: note.planned_session_id,
            })
          }
          onDelete={() => onDelete(note.id)}
        />
      ))}
    </ul>
  );
}

/** A day of the client: what was done and planned, and the coach's notes, written here. */
export function DayNotesDialog({
  clientId,
  day,
  items,
  onClose,
}: {
  clientId: string;
  day: string | null;
  items: CalendarDayItems | null;
  onClose: () => void;
}) {
  const [draft, setDraft] = useState<NoteInput>({ id: '', body: '', planned_session_id: null });
  const blank = () => setDraft({ id: crypto.randomUUID(), body: '', planned_session_id: null });
  useEffect(blank, [day]);
  const { save, remove } = useNoteWrites(clientId, day, blank);
  if (day === null || items === null) return null;
  return (
    <Modal open title={formatLongDay(day)} onClose={onClose}>
      <div className="space-y-4">
        <DayContents clientId={clientId} items={items} />
        <Link
          to={`${clientPath(clientId)}/plan/new?day=${day}`}
          className="btn btn-secondary btn-sm"
        >
          <CalendarPlus size={14} aria-hidden /> {t('Plan an activity')}
        </Link>
        <DayNotes items={items} onEdit={setDraft} onDelete={(id) => remove.mutate(id)} />
        <NoteForm
          draft={draft}
          editing={items.notes.some((n) => n.id === draft.id)}
          planned={items.planned}
          saving={save.isPending}
          onChange={setDraft}
          onCancel={blank}
          onSave={(note) => save.mutate(note)}
        />
      </div>
    </Modal>
  );
}
