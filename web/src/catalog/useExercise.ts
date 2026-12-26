import { useMutation, useQuery, useQueryClient, type QueryClient } from '@tanstack/react-query';
import type { Exercise, ExerciseDetail } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { useNotice } from '../ui/Notice';
import { language, t } from '../text/text';
import { loadExerciseSteps } from './shownExercises';

const pathOf = (id: string) => `/v1/exercises/${encodeURIComponent(id)}`;
const keyOf = (id: string) => ['exercise', id] as const;

/** All that is known of an exercise: its steps, note, video, twin and where it counts from. */
export function useExercise(id: string, enabled = true) {
  const { api } = useAuth();
  return useQuery({
    queryKey: keyOf(id),
    queryFn: () => api.get<ExerciseDetail>(pathOf(id)),
    enabled,
  });
}

/** The library's steps of an exercise in the language of the page; undefined in English. */
export function useStepsInLanguage(id: string | null): readonly string[] | undefined {
  const { data } = useQuery({
    queryKey: ['exercise-steps', language()],
    queryFn: loadExerciseSteps,
    enabled: id !== null && language() !== 'en',
    staleTime: Infinity,
  });
  return id === null ? undefined : data?.[id];
}

/** Where the exercise's picture, name, muscles or steps show. */
const catalogChanged = (client: QueryClient, id: string) =>
  Promise.all(
    [['exercise-catalog'], keyOf(id)].map((queryKey) => client.invalidateQueries({ queryKey })),
  );

/** What is counted from the workouts of an exercise: tips, empty sets and planned percentages. */
const COUNTED = ['live-workout', 'plan-today', 'adapted-day', 'routines', 'routine', 'program'];
const countChanged = (client: QueryClient, id: string) =>
  Promise.all(
    [keyOf(id), ...COUNTED.map((key) => [key])].map((queryKey) =>
      client.invalidateQueries({ queryKey }),
    ),
  );

/** What any exercise takes, also one of the library: a video, a twin, where it counts from. */
export function useExerciseWrites(id: string) {
  const { api } = useAuth();
  const client = useQueryClient();
  const notice = useNotice();
  const onError = (error: unknown) => notice.error(error);
  const video = useMutation({
    mutationFn: (link: string | null) => api.patch<Exercise>(pathOf(id), { video_url: link }),
    onSuccess: (_, link) => {
      notice.show(link === null ? t('Video link removed') : t('Video link saved'));
      return catalogChanged(client, id);
    },
    onError,
  });
  const twin = useMutation({
    mutationFn: (twinId: string | null) =>
      api.put<Exercise>(`${pathOf(id)}/library`, { exercise_id: twinId }),
    onSuccess: () => catalogChanged(client, id),
    onError,
  });
  const reference = useMutation({
    mutationFn: (from: string | null) => api.put(`${pathOf(id)}/reference`, { counts_from: from }),
    onSuccess: () => countChanged(client, id),
    onError,
  });
  return { video, twin, reference };
}
