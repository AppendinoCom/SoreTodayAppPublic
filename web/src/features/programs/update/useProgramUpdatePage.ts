import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ApiProblem } from '../../../api/client';
import type { ProgramUpdate } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { KEPT_VERSIONS, PROGRAM_UPDATES_KEY } from '../../../programs/programUpdates';
import { useNotice } from '../../../ui/Notice';
import { t } from '../../../text/text';

const updatePath = (id: string) => `/v1/programs/${encodeURIComponent(id)}/update`;

/** What the newer version of a program changes; an error 404 where there is none. */
export function useUpdatePreview(programId: string) {
  const { api } = useAuth();
  return useQuery({
    queryKey: [...PROGRAM_UPDATES_KEY, programId],
    queryFn: () => api.get<ProgramUpdate>(updatePath(programId)),
    // The ticks are of the changes on the page, so they stay until the page is opened again.
    staleTime: Infinity,
    gcTime: 0,
  });
}

/** A set of slots the lifter ticks in and out. */
export function useSlots() {
  const [slots, setSlots] = useState<ReadonlySet<string>>(new Set());
  return {
    slots,
    has: (id: string) => slots.has(id),
    put: (id: string, isIn: boolean) =>
      setSlots((now) => new Set(isIn ? [...now, id] : [...now].filter((each) => each !== id))),
    set: (ids: readonly string[]) => setSlots(new Set(ids)),
  };
}

const PROGRAMS = '/workouts/programs';

/** Taking the update with what was left out of it, or keeping the lifter's version. */
export function useUpdateWrites(update: ProgramUpdate) {
  const { api } = useAuth();
  const { raw, update: saveSettings } = usePreferences();
  const queryClient = useQueryClient();
  const navigate = useNavigate();
  const notice = useNotice();
  const apply = useMutation({
    mutationFn: (choice: { left: string[]; removed: string[] }) =>
      api.post<{ program_id: string; name: string }>(updatePath(update.program_id), {
        ...{ agreed: update.kind, ...choice },
      }),
    onSuccess: async ({ name }) => {
      notice.show(t('{name} updated', { name }));
      navigate(PROGRAMS);
      // The plan changed for every page that shows it.
      await queryClient.invalidateQueries();
    },
    onError: async (error) => {
      const isStale = error instanceof ApiProblem && [404, 409].includes(error.status);
      if (!isStale) return notice.error(error);
      notice.show(t('The plan changed in the meantime. Nothing was updated.'));
      await queryClient.invalidateQueries({ queryKey: PROGRAM_UPDATES_KEY });
    },
  });
  const keep = async () => {
    const kept = raw[KEPT_VERSIONS];
    const others = typeof kept === 'object' && !Array.isArray(kept) ? kept : null;
    await saveSettings({ [KEPT_VERSIONS]: { ...others, [update.program_id]: update.version } });
    navigate(PROGRAMS);
    await queryClient.invalidateQueries({ queryKey: PROGRAM_UPDATES_KEY });
  };
  return { apply, keep };
}
