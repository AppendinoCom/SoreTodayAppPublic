import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { Workout } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { useNotice } from '../../../ui/Notice';
import { t } from '../../../text/text';

/** What a finished workout can do for the lifter's routines, in the app's words. */
export const ROUTINE_OFFER = { save: t('Save as routine'), update: t('Update routine') } as const;

export type RoutineOfferState = ReturnType<typeof useRoutineOffer>;

/** Keeping the workout as a routine, or its routine as it was trained. */
export function useRoutineOffer({ id }: Workout) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const navigate = useNavigate();
  const notice = useNotice();
  const [naming, setNaming] = useState(false);
  const url = `/v1/workouts/${encodeURIComponent(id)}/routine`;
  const done = async (routineId: string, message: string) => {
    setNaming(false);
    notice.show(message, 'success', {
      ...{
        label: t('Open'),
        onClick: () => navigate(`/routines/${encodeURIComponent(routineId)}`),
      },
    });
    const keys = [['workout', id], ['workouts'], ['routines'], ['routine', routineId]];
    await Promise.all(keys.map((queryKey) => queryClient.invalidateQueries({ queryKey })));
  };
  const onError = (error: unknown) => notice.error(error);
  const save = useMutation({
    mutationFn: (name: string) => api.post<{ routine_id: string }>(url, { name }),
    onSuccess: ({ routine_id }) => done(routine_id, t('Saved to your routines')),
    onError,
  });
  const update = useMutation({
    mutationFn: () => api.put<{ routine_id: string }>(url, {}),
    onSuccess: ({ routine_id }) => done(routine_id, t('Routine updated')),
    onError,
  });
  return {
    naming,
    busy: save.isPending || update.isPending,
    /** Asks for the name of a new routine, or updates the one there is. */
    take: (offer: 'save' | 'update') => (offer === 'save' ? setNaming(true) : update.mutate()),
    save: (name: string) => save.mutate(name),
    close: () => setNaming(false),
  };
}
