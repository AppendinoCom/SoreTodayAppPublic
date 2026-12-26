import type { QueryClient } from '@tanstack/react-query';
import { ApiProblem, type ApiClient } from '../api/client';
import type { LiveWorkout, SheetChange } from '../api/types';
import { newId } from '../editor/model';
import { keptKey, readCopy, writeCopy } from '../lib/keptCopy';
import { Outbox } from './outbox/outbox';
import { CHANGES, LIVE_PREFIX, TYPED, TypedSets } from './outbox/typedSets';

/** What this browser keeps of the workouts being trained: the unsent changes and what is typed. */

/** How long a change may be on its way before it is sent again. */
const SEND_PATIENCE_MS = 20_000;
/** How long the server has to answer before the page says it is waiting for it. */
const READ_PATIENCE_MS = 8_000;

export const liveKey = (workoutId: string) => ['live-workout', workoutId];
export const RUNNING_KEY = ['running-workout'];

export interface LiveStore {
  outbox: Outbox;
  typed: TypedSets;
}

export interface LiveStoresDeps {
  owner: string;
  api: ApiClient;
  queryClient: QueryClient;
  storage: Storage;
  /** A change the server would not take. */
  onRefused(change: SheetChange, error: unknown): void;
  /** The workout was deleted meanwhile, on another device. */
  onGone(workoutId: string): void;
}

/** The workout was deleted, here or on another device. */
export const isGone = (error: unknown): boolean =>
  error instanceof ApiProblem && error.status === 404 && error.code === 'not_found';

function failureOf(error: unknown): 'later' | 'refused' | 'gone' {
  if (!(error instanceof ApiProblem)) return 'later';
  if (isGone(error)) return 'gone';
  return [400, 404, 409, 422].includes(error.status) ? 'refused' : 'later';
}

const exclusive = (name: string) => async (run: () => Promise<void>) => {
  if (!('locks' in navigator)) {
    await run();
    return true;
  }
  return navigator.locks.request(name, { ifAvailable: true }, async (lock) => {
    if (lock === null) return false;
    await run();
    return true;
  });
};

/** One store per workout, made when first asked for; unsent changes of earlier visits go first. */
export class LiveStores {
  private readonly stores = new Map<string, LiveStore>();

  constructor(private readonly deps: LiveStoresDeps) {}

  private key(workoutId: string, part: string): string {
    return `${LIVE_PREFIX}${this.deps.owner}.${workoutId}${part}`;
  }

  of(workoutId: string): LiveStore {
    const known = this.stores.get(workoutId);
    if (known) return known;
    const { api, queryClient, storage } = this.deps;
    const key = this.key(workoutId, CHANGES);
    const typed = new TypedSets(storage, this.key(workoutId, TYPED));
    const outbox = new Outbox({
      ...{ key, storage, failureOf, newId, exclusive: exclusive(key) },
      now: Date.now,
      send: (changes) =>
        api.request<LiveWorkout>(
          'POST',
          `/v1/workouts/${encodeURIComponent(workoutId)}/sheet/changes`,
          { body: { changes }, keepalive: true, timeoutMs: SEND_PATIENCE_MS },
        ),
      onConfirmed: (workout) => this.show(workout),
      onRefused: (change, error) => {
        this.deps.onRefused(change, error);
        void queryClient.invalidateQueries({ queryKey: liveKey(workoutId) });
      },
      onGone: () => {
        typed.forget();
        this.forgetCopy(workoutId);
        this.deps.onGone(workoutId);
      },
    });
    const store = { outbox, typed };
    this.stores.set(workoutId, store);
    return store;
  }

  /** Reads the workout from the server and keeps a copy of it. */
  async read(workoutId: string): Promise<LiveWorkout> {
    const { outbox } = this.of(workoutId);
    const before = outbox.revision;
    const path = `/v1/workouts/${encodeURIComponent(workoutId)}/sheet`;
    try {
      const read = await this.deps.api.request<LiveWorkout>('GET', path, {
        timeoutMs: READ_PATIENCE_MS,
      });
      // An answer from before a change that was sent meanwhile would take it back for a moment.
      const latest =
        outbox.revision === before ? read : (outbox.snapshot().confirmed?.workout ?? read);
      this.keepCopy(latest);
      return latest;
    } catch (error) {
      if (isGone(error)) this.forgetCopy(workoutId);
      throw error;
    }
  }

  private get copyKey(): string {
    // The number goes up when a workout holds more: a copy without it would not open.
    return keptKey(this.deps.owner, 'workout.4');
  }

  /** The workout as the server last gave it to this browser, for a reload without the server. */
  copyOf(workoutId: string): LiveWorkout | undefined {
    const copy = readCopy<LiveWorkout>(this.deps.storage, this.copyKey);
    return copy?.id === workoutId ? copy : undefined;
  }

  /** Keeps the workout for a reload while it goes on. */
  private keepCopy(workout: LiveWorkout): void {
    if (workout.completed_at === null) writeCopy(this.deps.storage, this.copyKey, workout);
    else this.forgetCopy(workout.id);
  }

  private forgetCopy(workoutId: string): void {
    if (this.copyOf(workoutId)) writeCopy(this.deps.storage, this.copyKey, null);
  }

  /** Puts the server's answer where the page of the workout and the running band read it. */
  show(workout: LiveWorkout): void {
    const { queryClient } = this.deps;
    this.keepCopy(workout);
    queryClient.setQueryData(liveKey(workout.id), workout);
    queryClient.setQueryData<{ workout: LiveWorkout | null }>(RUNNING_KEY, (now) =>
      now?.workout?.id === workout.id ? { workout } : now,
    );
  }

  /** Forgets a workout that was finished or thrown away. */
  drop(workoutId: string): void {
    this.stores.get(workoutId)?.typed.forget();
    this.forgetCopy(workoutId);
  }

  private each(run: (store: LiveStore) => void): void {
    for (const store of this.stores.values()) run(store);
  }

  /** Follows the browser: sends what is left from before, again once online, and on leaving. */
  watch(): () => void {
    const { storage } = this.deps;
    const own = `${LIVE_PREFIX}${this.deps.owner}.`;
    for (const key of Array.from({ length: storage.length }, (_, at) => storage.key(at)))
      if (key?.startsWith(own) && key.endsWith(CHANGES))
        this.of(key.slice(own.length, -CHANGES.length));
    this.each(({ outbox }) => outbox.start());
    const online = () => this.each(({ outbox }) => outbox.retry());
    const hidden = () => {
      if (document.visibilityState === 'hidden') this.each(({ outbox }) => outbox.release());
      else online();
    };
    const elsewhere = ({ key }: StorageEvent) =>
      this.stores.forEach(({ outbox }, id) => {
        if (key !== this.key(id, CHANGES)) return;
        outbox.reload();
        void this.deps.queryClient.invalidateQueries({ queryKey: liveKey(id) });
      });
    window.addEventListener('online', online);
    window.addEventListener('storage', elsewhere);
    document.addEventListener('visibilitychange', hidden);
    return () => {
      window.removeEventListener('online', online);
      window.removeEventListener('storage', elsewhere);
      document.removeEventListener('visibilitychange', hidden);
      this.each(({ outbox }) => outbox.stop());
    };
  }
}
