import { useQuery } from '@tanstack/react-query';
import { useContext, useEffect, useMemo, useState, useSyncExternalStore } from 'react';
import { isUnreachable } from '../api/client';
import type { LiveWorkout } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { LiveContext, useLive } from './liveContext';
import { liveKey, RUNNING_KEY, type LiveStore } from './liveStores';
import type { OutboxState } from './outbox/outbox';
import { withPending } from './projection';

/** How often another device's changes are looked for. */
const POLL_MS = 15_000;
const RUNNING_POLL_MS = 30_000;

/** The changes made here that are laid over what the server says. */
interface ShownChanges {
  outbox: Pick<LiveStore['outbox'], 'subscribe' | 'snapshot'>;
}

/** Where nobody trains there is nothing on its way. */
const NOTHING_SENT: OutboxState = { changes: [], status: 'idle', confirmed: null };
const NO_CHANGES: ShownChanges = {
  outbox: { subscribe: () => () => undefined, snapshot: () => NOTHING_SENT },
};

/** A workout read from the server with the changes on their way laid over it. */
export function useWithPending(
  { outbox }: ShownChanges,
  read: LiveWorkout | null | undefined,
  readAt: number,
): LiveWorkout | null | undefined {
  const { subscribe, snapshot } = outbox;
  const { changes, confirmed } = useSyncExternalStore(subscribe, snapshot, snapshot);
  const base = confirmed && confirmed.at >= readAt ? confirmed.workout : read;
  return useMemo(() => base && withPending(base, changes), [base, changes]);
}

/**
 * The workout as the lifter sees it now, and how it is read. It starts from the copy this browser
 * keeps, so a reload in a gym without a signal goes on where it was; `waiting` says the server
 * has not been reached since.
 */
export function useLiveWorkout(id: string) {
  const { stores } = useLive();
  const store = stores.of(id);
  const { outbox } = store;
  const pending = useSyncExternalStore(outbox.subscribe, outbox.snapshot).changes.length > 0;
  const query = useQuery({
    queryKey: liveKey(id),
    queryFn: () => stores.read(id),
    initialData: () => stores.copyOf(id),
    // Read long ago, so it is read again at once; 0 would mean it was never read.
    initialDataUpdatedAt: 1,
    staleTime: 0,
    refetchInterval: pending ? false : POLL_MS,
    refetchOnWindowFocus: !pending,
  });
  const workout = useWithPending(store, query.data, query.dataUpdatedAt);
  const waiting =
    query.fetchStatus === 'paused' || isUnreachable(query.error ?? query.failureReason);
  return { workout: workout ?? undefined, query, store, waiting };
}

/**
 * The workout going on now, wherever it was started; null without one, and for a coach who looks at
 * a client's pages.
 */
export function useRunningWorkout(enabled = true): LiveWorkout | null {
  const { api } = useAuth();
  const live = useContext(LiveContext);
  const query = useQuery({
    queryKey: RUNNING_KEY,
    enabled: enabled && live !== null,
    queryFn: () => api.get<{ workout: LiveWorkout | null }>('/v1/workouts/running'),
    refetchInterval: RUNNING_POLL_MS,
    refetchOnWindowFocus: true,
  });
  const running = live && (query.data?.workout ?? null);
  const store = live?.stores.of(running?.id ?? 'none') ?? NO_CHANGES;
  const shown = useWithPending(store, running, query.dataUpdatedAt);
  return shown?.completed_at === null ? shown : null;
}

/** Seconds trained: from the start to now, or to the end, without the pauses. */
export function trainedSeconds(
  workout: Pick<LiveWorkout, 'started_at' | 'completed_at' | 'paused_at' | 'paused_seconds'>,
  now: number,
): number {
  const until = Date.parse(workout.completed_at ?? workout.paused_at ?? '') || now;
  const seconds = (until - Date.parse(workout.started_at)) / 1000 - workout.paused_seconds;
  return Math.max(0, Math.floor(seconds));
}

/** The time trained, counted by the second while the workout goes on. */
export function useTrainedSeconds(workout: LiveWorkout): number {
  const [now, setNow] = useState(() => Date.now());
  const isGoing = workout.completed_at === null && workout.paused_at === null;
  useEffect(() => {
    if (!isGoing) return;
    const tick = () => setNow(Date.now());
    tick();
    const interval = setInterval(tick, 1000);
    return () => clearInterval(interval);
  }, [isGoing]);
  return trainedSeconds(workout, now);
}
