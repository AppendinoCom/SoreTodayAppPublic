import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import type { Routine, RoutineFolder } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useNotice } from '../../ui/Notice';
import { copyOfRoutine } from './routineShelf';
import { arranged, type ShelfOrder } from './shelfOrder';
import { t } from '../../text/text';

/** The dialog that is open and what it is about. */
export type RoutinesDialog =
  | { kind: 'deleteRoutine'; routine: Routine }
  | { kind: 'moveRoutine'; routine: Routine }
  | { kind: 'choose'; to: 'share' | 'export' }
  | { kind: 'newFolder' }
  | { kind: 'renameFolder'; folder: RoutineFolder }
  | { kind: 'deleteFolder'; folder: RoutineFolder };

/** Runs a change of the routines or their folders, tells what was done and closes the dialog. */
function useShelfChange(done: () => void) {
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: async ({ run, said }: { run: () => Promise<unknown>; said: string }) => {
      await run();
      return said;
    },
    onSuccess: async (said) => {
      notice.show(said);
      done();
      await Promise.all(
        ['routines', 'routine-folders', 'sync-overview'].map((key) =>
          queryClient.invalidateQueries({ queryKey: [key] }),
        ),
      );
    },
    onError: (error) => notice.error(error),
  });
}

type RoutineList = { routines: Routine[] };
type FolderList = { folders: RoutineFolder[] };

/** Puts the routines and folders in another order: seen at once, stored right after. */
function useArrange() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (order: ShelfOrder) => api.put<ShelfOrder>('/v1/routines/order', order),
    onMutate: async (order) => {
      await queryClient.cancelQueries({ queryKey: ['routines'], exact: true });
      const list = queryClient.getQueryData<RoutineList>(['routines']);
      const held = queryClient.getQueryData<FolderList>(['routine-folders']);
      if (!list) return;
      const next = arranged({ routines: list.routines, folders: held?.folders ?? [] }, order);
      queryClient.setQueryData<RoutineList>(['routines'], { routines: next.routines });
      if (held)
        queryClient.setQueryData<FolderList>(['routine-folders'], { folders: next.folders });
    },
    onError: (error) => notice.error(error),
    onSettled: () =>
      Promise.all(
        ['routines', 'routine-folders', 'sync-overview'].map((key) =>
          queryClient.invalidateQueries({ queryKey: [key] }),
        ),
      ),
  });
}

export function useRoutinesPage() {
  const { api } = useAuth();
  const [dialog, setDialog] = useState<RoutinesDialog | null>(null);
  const change = useShelfChange(() => setDialog(null));
  const arrange = useArrange();
  const routines = useQuery({
    queryKey: ['routines'],
    queryFn: () => api.get<RoutineList>('/v1/routines'),
  });
  const folders = useQuery({
    queryKey: ['routine-folders'],
    queryFn: () => api.get<FolderList>('/v1/routine-folders'),
  });
  const routineAt = (id: string) => `/v1/routines/${encodeURIComponent(id)}`;
  const folderAt = (id: string) => `/v1/routine-folders/${encodeURIComponent(id)}`;
  const actions = {
    duplicate: (routine: Routine) =>
      change.mutate({
        run: () =>
          api.post(
            '/v1/routines',
            copyOfRoutine(routine, () => crypto.randomUUID()),
          ),
        said: t('Routine copied'),
      }),
    move: (routine: Routine, folderId: string | null) =>
      change.mutate({
        run: () => api.patch(routineAt(routine.id), { folder_id: folderId }),
        said: t('Routine moved'),
      }),
    moveToNew: (routine: Routine, name: string) =>
      change.mutate({
        run: async () => {
          const made = await api.post<RoutineFolder>('/v1/routine-folders', { name });
          await api.patch(routineAt(routine.id), { folder_id: made.id });
        },
        said: t('Routine moved'),
      }),
    arrange: arrange.mutate,
    remove: (routine: Routine) =>
      change.mutate({ run: () => api.delete(routineAt(routine.id)), said: t('Routine deleted') }),
    createFolder: (name: string) =>
      change.mutate({
        run: () => api.post('/v1/routine-folders', { name }),
        said: t('Folder created'),
      }),
    renameFolder: (folder: RoutineFolder, name: string) =>
      change.mutate({
        run: () => api.patch(folderAt(folder.id), { name }),
        said: t('Folder renamed'),
      }),
    removeFolder: (folder: RoutineFolder) =>
      change.mutate({ run: () => api.delete(folderAt(folder.id)), said: t('Folder deleted') }),
  };
  return { routines, folders, dialog, setDialog, actions, busy: change.isPending };
}

export type RoutinesPageState = ReturnType<typeof useRoutinesPage>;
