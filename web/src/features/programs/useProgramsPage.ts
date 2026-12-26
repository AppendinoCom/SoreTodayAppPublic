import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { Program, ProgramSummary } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import type { ProgramDocument } from '../../editor/model';
import { duplicateProgram, newProgram } from '../../editor/program';
import { useNotice } from '../../ui/Notice';
import type { NewProgramPlan } from './NewProgramDialog';
import { t } from '../../text/text';

export const programPath = (id: string): string => `/workouts/programs/${encodeURIComponent(id)}`;

/** The lifter's programs with where each stands. */
export function useProgramList() {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['programs'],
    queryFn: () => api.get<{ programs: ProgramSummary[] }>('/v1/programs'),
  });
}

/** The programs with what can be done to them from the list. */
export function useProgramsPage() {
  const { api } = useAuth();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const [deleting, setDeleting] = useState<ProgramSummary | null>(null);
  const [creating, setCreating] = useState(false);
  const refresh = () =>
    Promise.all(
      ['programs', 'sync-overview'].map((key) =>
        queryClient.invalidateQueries({ queryKey: [key] }),
      ),
    );
  const onError = (error: unknown) => notice.error(error);
  const store = (document: ProgramDocument) => api.post<Program>('/v1/programs', { document });
  const programs = useProgramList();
  const create = useMutation({
    mutationFn: (plan: NewProgramPlan) => store(newProgram(crypto.randomUUID(), plan)),
    onSuccess: async (made) => {
      await refresh();
      navigate(programPath(made.id));
    },
    onError,
  });
  const duplicate = useMutation({
    mutationFn: async ({ id }: ProgramSummary) => {
      const source = await api.get<Program>(`/v1/programs/${encodeURIComponent(id)}`);
      const document = { ...source.document, id: source.id, name: source.name } as ProgramDocument;
      return store(duplicateProgram(document, crypto.randomUUID()));
    },
    onSuccess: async (made) => {
      notice.show(t('{name} added to your programs', { name: made.name }));
      await refresh();
    },
    onError,
  });
  const remove = useMutation({
    mutationFn: (id: string) => api.delete(`/v1/programs/${encodeURIComponent(id)}`),
    onSuccess: async () => {
      notice.show(t('Program deleted'));
      setDeleting(null);
      await refresh();
    },
    onError,
  });
  return {
    ...{ programs, create, duplicate, remove },
    ...{ deleting, setDeleting, creating, setCreating },
  };
}
