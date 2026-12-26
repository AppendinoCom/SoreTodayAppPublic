import { useMutation, useQueryClient } from '@tanstack/react-query';
import type { BodyMeasurement, WeighIn } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useNotice } from '../../ui/Notice';
import type { MeasureKind } from '../../stats/measures';
import { t } from '../../text/text';

/** What shows a weigh-in or a measurement: the page's trends, the progress and the sync page. */
const STALE = [['body-weights'], ['body-measurements'], ['workouts', 'stats'], ['sync-overview']];

function useRefresh() {
  const queryClient = useQueryClient();
  return () =>
    Promise.all(STALE.map((queryKey) => queryClient.invalidateQueries({ queryKey }))).then(
      () => undefined,
    );
}

export interface TypedMeasure {
  kind: MeasureKind;
  /** Centimetres or percent. */
  value: number;
}

/** Logging and deleting of weigh-ins and measurements. */
export function useBodyLog() {
  const { api } = useAuth();
  const notice = useNotice();
  const refresh = useRefresh();
  const onError = (error: unknown) => notice.error(error);
  const done = (text: string) => async () => {
    notice.show(text);
    await refresh();
  };
  return {
    refresh,
    logWeight: useMutation({
      mutationFn: (entry: { day: string; kilograms: number }) =>
        api.post<WeighIn>('/v1/body-weights', entry),
      onSuccess: done(t('Weigh-in saved')),
      onError,
    }),
    removeWeight: useMutation({
      mutationFn: (id: string) => api.delete(`/v1/body-weights/${encodeURIComponent(id)}`),
      onSuccess: done(t('Weigh-in deleted')),
      onError,
    }),
    logMeasures: useMutation({
      mutationFn: async ({ day, measures }: { day: string; measures: readonly TypedMeasure[] }) => {
        for (const measure of measures)
          await api.post<BodyMeasurement>('/v1/body-measurements', { day, ...measure });
      },
      onSuccess: done(t('Measurements saved')),
      // Some of them may have been saved before the one that failed.
      onError: async (error) => {
        onError(error);
        await refresh();
      },
    }),
    removeMeasure: useMutation({
      mutationFn: (id: string) => api.delete(`/v1/body-measurements/${encodeURIComponent(id)}`),
      onSuccess: done(t('Measurement deleted')),
      onError,
    }),
  };
}
