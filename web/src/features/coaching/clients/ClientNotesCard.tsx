import { useMutation, useQueryClient } from '@tanstack/react-query';
import { Pencil, Trash2 } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import type { CoachClientNote } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { overviewKeys, useClientNotes } from '../../../coaching/useCoachOverview';
import { formatDateTime } from '../../../lib/format';
import { TextAreaField } from '../../../ui/Fields';
import { useNotice } from '../../../ui/Notice';
import { ErrorState, SectionCard, Spinner } from '../../../ui/States';
import { t } from '../../../text/text';

function useNoteWrites(clientId: string, onSaved: () => void) {
  const { api } = useAuth();
  const notice = useNotice();
  const queryClient = useQueryClient();
  const base = `/v1/coach/clients/${clientId}/notes`;
  const refresh = () => queryClient.invalidateQueries({ queryKey: overviewKeys.notes(clientId) });
  return {
    save: useMutation({
      mutationFn: ({ id, body }: { id: string | null; body: string }) =>
        id === null
          ? api.post<CoachClientNote>(base, { body })
          : api.patch<CoachClientNote>(`${base}/${id}`, { body }),
      onSuccess: async () => {
        onSaved();
        await refresh();
      },
      onError: (error) => notice.error(error),
    }),
    remove: useMutation({
      mutationFn: (id: string) => api.delete(`${base}/${id}`),
      onSuccess: refresh,
      onError: (error) => notice.error(error),
    }),
  };
}

function NoteList({
  notes,
  onEdit,
  onDelete,
}: {
  notes: CoachClientNote[];
  onEdit: (note: CoachClientNote) => void;
  onDelete: (note: CoachClientNote) => void;
}) {
  if (notes.length === 0) return null;
  return (
    <ul className="divide-y divide-divider">
      {notes.map((note) => (
        <li key={note.id} className="py-2.5">
          <p className="flex items-center gap-2 text-xs text-mu">
            <span className="flex-1">{formatDateTime(note.updated_at)}</span>
            <button
              type="button"
              className="btn btn-ghost btn-icon"
              aria-label={t('Edit private note')}
              onClick={() => onEdit(note)}
            >
              <Pencil size={14} />
            </button>
            <button
              type="button"
              className="btn btn-ghost btn-icon"
              aria-label={t('Delete private note')}
              onClick={() => onDelete(note)}
            >
              <Trash2 size={14} />
            </button>
          </p>
          <p className="mt-0.5 whitespace-pre-line text-sm">{note.body}</p>
        </li>
      ))}
    </ul>
  );
}

/** What the coach keeps about the client for themselves; the client never sees it. */
export function ClientNotesCard({ clientId }: { clientId: string }) {
  const notes = useClientNotes(clientId);
  const [editing, setEditing] = useState<string | null>(null);
  const [body, setBody] = useState('');
  const reset = () => {
    setEditing(null);
    setBody('');
  };
  const { save, remove } = useNoteWrites(clientId, reset);
  const submit = (event: FormEvent) => {
    event.preventDefault();
    if (body.trim()) save.mutate({ id: editing, body: body.trim() });
  };
  return (
    <SectionCard title={t('Private notes')} description={t('Only you see these.')}>
      <div className="space-y-3">
        {notes.isPending && <Spinner />}
        {notes.isError && <ErrorState error={notes.error} onRetry={() => void notes.refetch()} />}
        {notes.data && (
          <NoteList
            notes={notes.data.notes}
            onEdit={(note) => {
              setEditing(note.id);
              setBody(note.body);
            }}
            onDelete={(note) => remove.mutate(note.id)}
          />
        )}
        <form onSubmit={submit} className="space-y-2">
          <TextAreaField
            label={editing ? t('Edit note') : t('New note')}
            rows={3}
            maxLength={4000}
            value={body}
            onChange={(event) => setBody(event.target.value)}
          />
          <div className="flex justify-end gap-2">
            {editing && (
              <button type="button" className="btn btn-secondary btn-sm" onClick={reset}>
                {t('Cancel edit')}
              </button>
            )}
            <button
              type="submit"
              className="btn btn-secondary btn-sm"
              disabled={!body.trim() || save.isPending}
            >
              {editing ? t('Save note') : t('Add note')}
            </button>
          </div>
        </form>
      </div>
    </SectionCard>
  );
}
