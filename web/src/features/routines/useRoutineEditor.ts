import {
  useMutation,
  useQuery,
  type QueryClient,
  type UseQueryResult,
} from '@tanstack/react-query';
import { useEffect, useRef } from 'react';
import type { NavigateFunction } from 'react-router-dom';
import type { Routine, RoutineFolder } from '../../api/types';
import type { ApiClient } from '../../api/client';
import { useAuth } from '../../auth/AuthProvider';
import { useDraftHistory, type DraftHistory } from '../../editor/useDraftHistory';
import { newId, type RoutineDocument, type SlotDocument } from '../../editor/model';
import { newRoutine } from '../../editor/routine';
import { tidyTexts } from '../../editor/tidy';
import { t } from '../../text/text';

export interface RoutineSource {
  api: ApiClient;
  query: UseQueryResult<Routine>;
  foldersQuery: UseQueryResult<{ folders: RoutineFolder[] }>;
  history: DraftHistory<RoutineDraft>;
}

/** What the routine editor edits: the routine and the folder it is filed in. */
export interface RoutineDraft {
  routine: RoutineDocument;
  folderId: string | null;
}

const draftOf = (row: Routine): RoutineDraft => ({
  routine: { ...row.document, id: row.id, name: row.name },
  folderId: row.folder_id,
});

export function useRoutineSource(id: string, isNew: boolean): RoutineSource {
  const { api } = useAuth();
  const history = useDraftHistory<RoutineDraft>();
  const loadedId = useRef<string | null>(null);
  const query = useQuery({
    queryKey: ['routine', id],
    queryFn: () => api.get<Routine>(`/v1/routines/${id}`),
    enabled: !isNew,
  });
  const foldersQuery = useQuery({
    queryKey: ['routine-folders'],
    queryFn: () => api.get<{ folders: RoutineFolder[] }>('/v1/routine-folders'),
  });
  useEffect(() => {
    if (isNew) {
      if (loadedId.current === 'new') return;
      loadedId.current = 'new';
      history.load({ routine: newRoutine(newId()), folderId: null });
      return;
    }
    const row = query.data;
    if (!row || loadedId.current === row.id) return;
    loadedId.current = row.id;
    // A new routine just saved is on the page already, with its undo and what was typed since.
    if (history.saved?.routine.id === row.id) return;
    history.load(draftOf(row));
  }, [isNew, query.data]);
  return { api, query, foldersQuery, history };
}

interface RoutineSaveBody {
  name: string;
  slots: SlotDocument[];
  progression: string | null;
  note: string | null;
  folder_id: string | null;
}

const bodyOf = ({ routine, folderId }: RoutineDraft): RoutineSaveBody => ({
  name: routine.name.trim(),
  slots: tidyTexts(routine.slots ?? []),
  progression: routine.progression ?? null,
  note: routine.note?.trim() || null,
  folder_id: folderId,
});

export function useRoutineSave({
  id,
  isNew,
  source,
  notice,
  queryClient,
  navigate,
}: {
  id: string;
  isNew: boolean;
  source: RoutineSource;
  notice: {
    show(message: string, kind?: 'success' | 'info' | 'error'): void;
    error(error: unknown): void;
  };
  queryClient: QueryClient;
  navigate: NavigateFunction;
}) {
  const mutation = useMutation({
    mutationFn: (draft: RoutineDraft) => {
      const body = bodyOf(draft);
      return isNew
        ? source.api.post<Routine>('/v1/routines', { id: draft.routine.id, ...body })
        : source.api.patch<Routine>(`/v1/routines/${id}`, body);
    },
    onSuccess: async (row, sent) => {
      notice.show(t('Routine saved'));
      source.history.markSaved(sent, draftOf(row));
      queryClient.setQueryData(['routine', row.id], row);
      await queryClient.invalidateQueries({ queryKey: ['routines'] });
      await queryClient.invalidateQueries({ queryKey: ['sync-overview'] });
      if (isNew) navigate(`/workouts/routines/${row.id}`, { replace: true });
    },
    onError: (error) => notice.error(error),
  });
  const submit = (draft: RoutineDraft) => {
    if (draft.routine.name.trim() === '') {
      notice.show(t('Give the routine a name first'), 'error');
      return;
    }
    mutation.mutate(draft);
  };
  return { mutation, submit };
}
