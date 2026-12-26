import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Plus } from 'lucide-react';
import type { ExerciseNote } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { NoteList, useNoteDialogs, type NoteActions } from '../../../notes/ExerciseNotes';
import { useNotice } from '../../../ui/Notice';
import { SectionCard } from '../../../ui/States';
import { t } from '../../../text/text';

interface Notes {
  notes: ExerciseNote[];
}

/** The notes on an exercise; each write answers with all of them as they stand after it. */
function useExerciseNotes(id: string) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const url = `/v1/exercises/${encodeURIComponent(id)}/notes`;
  const queryKey = ['exercise-notes', id];
  const query = useQuery({ queryKey, queryFn: () => api.get<Notes>(url) });
  const write = useMutation({
    mutationFn: (send: () => Promise<Notes>) => send(),
    onSuccess: (notes) => queryClient.setQueryData(queryKey, notes),
    onError: (error) => notice.error(error),
  });
  const noteUrl = (noteId: string) => `${url}/${encodeURIComponent(noteId)}`;
  const actions: NoteActions = {
    save: (text, noteId) =>
      write.mutate(() =>
        noteId === null
          ? api.post<Notes>(url, { text })
          : api.patch<Notes>(noteUrl(noteId), { text }),
      ),
    remove: (noteId) => write.mutate(() => api.delete<Notes>(noteUrl(noteId))),
    order: (ids) => write.mutate(() => api.put<Notes>(`${url}/order`, { ids })),
  };
  return { notes: query.data?.notes, actions };
}

/** The lifter's own notes on the exercise; the first is the one a workout shows. */
export function ExerciseNotesSection({ id }: { id: string }) {
  const { notes, actions } = useExerciseNotes(id);
  const { dialogs, write, askDelete } = useNoteDialogs(actions);
  if (notes === undefined) return null;
  return (
    <SectionCard
      title={t('Notes')}
      actions={
        <button type="button" className="btn btn-secondary btn-sm" onClick={() => write(null)}>
          <Plus size={14} aria-hidden /> {t('Add note')}
        </button>
      }
    >
      {notes.length === 0 ? (
        <p className="text-sm text-mu">{t('No notes on this exercise yet.')}</p>
      ) : (
        <div className="-my-2.5">
          <NoteList notes={notes} actions={actions} onEdit={write} onDelete={askDelete} />
        </div>
      )}
      {dialogs}
    </SectionCard>
  );
}
