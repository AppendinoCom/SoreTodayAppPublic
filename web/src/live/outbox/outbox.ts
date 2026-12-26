import type { LiveExercise, LiveWorkout, SheetChange } from '../../api/types';

/**
 * The changes to a workout that the server does not have yet, in the order they were made. They
 * are kept in this browser until the server has taken them, so a reload, a closed tab or a lost
 * connection loses none; every one is sent again until it got through.
 */

export interface PendingChange {
  id: string;
  change: SheetChange;
  /** Not sent before this moment (ms), so it can still be taken back. */
  heldUntil?: number;
  /** What an exercise added or swapped in looks like until the server lays it out. */
  added?: LiveExercise;
}

export type OutboxStatus = 'idle' | 'sending' | 'retrying';

export interface OutboxState {
  changes: readonly PendingChange[];
  status: OutboxStatus;
  /** The workout as the server last answered a change with, and when that was. */
  confirmed: { workout: LiveWorkout; at: number } | null;
}

export interface OutboxDeps {
  key: string;
  storage: Pick<Storage, 'getItem' | 'setItem' | 'removeItem'>;
  send(changes: SheetChange[]): Promise<LiveWorkout>;
  /** What a failed send means: tried again later, one change refused, or no such workout. */
  failureOf(error: unknown): 'later' | 'refused' | 'gone';
  onConfirmed(workout: LiveWorkout): void;
  onRefused(change: SheetChange, error: unknown): void;
  onGone(): void;
  now(): number;
  newId(): string;
  /** Runs one send at a time across the tabs of the browser; false when another tab is sending. */
  exclusive(run: () => Promise<void>): Promise<boolean>;
}

const MAX_BATCH = 50;
const FIRST_RETRY_MS = 2_000;
const MAX_RETRY_MS = 30_000;

const isSamePlace = (a: SheetChange, b: SheetChange): boolean =>
  a.kind === 'log_set' &&
  b.kind === 'log_set' &&
  a.exercise_id === b.exercise_id &&
  a.slot_id === b.slot_id &&
  a.type === b.type &&
  a.set_index === b.set_index;

export class Outbox {
  private state: OutboxState;
  private readonly listeners = new Set<() => void>();
  private readonly drained = new Set<{ resolve(): void; reject(error: unknown): void }>();
  private inFlight = new Set<string>();
  private timer: ReturnType<typeof setTimeout> | undefined;
  private failures = 0;
  private busy = false;
  private stopped = false;
  /** The storage is full or forbidden: the changes live on this page only. */
  private unkept = false;
  /** After a refusal, changes go one by one to find the one refused. */
  private oneByOne = false;
  /** Moves with every send, so an answer read meanwhile is known to be old. */
  revision = 0;

  constructor(private readonly deps: OutboxDeps) {
    this.state = { changes: this.read() ?? [], status: 'idle', confirmed: null };
  }

  readonly snapshot = (): OutboxState => this.state;

  readonly subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
  };

  private set(part: Partial<OutboxState>): void {
    this.state = { ...this.state, ...part };
    for (const listener of this.listeners) listener();
  }

  private read(): PendingChange[] | null {
    try {
      const stored = JSON.parse(this.deps.storage.getItem(this.deps.key) ?? 'null') as unknown;
      return Array.isArray(stored) ? (stored as PendingChange[]) : [];
    } catch {
      return null;
    }
  }

  /** Changes the list as it is kept now, which another tab may have added to. */
  private update(change: (list: readonly PendingChange[]) => readonly PendingChange[]): void {
    const changes = change((this.unkept ? null : this.read()) ?? this.state.changes);
    try {
      if (changes.length === 0) this.deps.storage.removeItem(this.deps.key);
      else this.deps.storage.setItem(this.deps.key, JSON.stringify(changes));
    } catch {
      this.unkept = true;
    }
    this.set({ changes });
  }

  /** Another tab changed the list. */
  reload(): void {
    if (!this.unkept) this.set({ changes: this.read() ?? this.state.changes });
  }

  /** Puts a change at the end and sends what can go; the answer names it for `takeBack`. */
  push(change: SheetChange, options: { holdMs?: number; added?: LiveExercise } = {}): string {
    const { now, newId } = this.deps;
    const id = newId();
    const at = new Date(now()).toISOString();
    const pending: PendingChange = {
      id,
      change: { ...change, at: change.at ?? at },
      ...(options.holdMs !== undefined && { heldUntil: now() + options.holdMs }),
      ...(options.added !== undefined && { added: options.added }),
    };
    this.update((list) => {
      const last = list.at(-1);
      // Typing on in a set logged a moment ago only corrects it.
      if (last && !this.inFlight.has(last.id) && isSamePlace(last.change, pending.change))
        return [
          ...list.slice(0, -1),
          { ...pending, change: { ...pending.change, at: last.change.at } },
        ];
      return [...list, pending];
    });
    void this.flush();
    return id;
  }

  /** Forgets a change that was not sent yet; false when it is too late. */
  takeBack(id: string): boolean {
    if (this.inFlight.has(id) || !this.state.changes.some((each) => each.id === id)) return false;
    this.update((list) => list.filter((each) => each.id !== id));
    void this.flush();
    return true;
  }

  /** Lets held changes go now: the page is about to close, or the workout to finish. */
  release(): void {
    if (this.state.changes.some((each) => each.heldUntil))
      this.update((list) => list.map((each) => ({ ...each, heldUntil: 0 })));
    void this.flush();
  }

  /** Resolves once the server has everything; rejects when a send fails meanwhile. */
  drain(): Promise<void> {
    this.release();
    if (this.state.changes.length === 0) return Promise.resolve();
    return new Promise((resolve, reject) => this.drained.add({ resolve, reject }));
  }

  /** Forgets what is unsent: the workout itself is thrown away. */
  abandon(): void {
    this.update(() => []);
    this.failures = 0;
    this.settle();
  }

  stop(): void {
    this.stopped = true;
    clearTimeout(this.timer);
  }

  start(): void {
    this.stopped = false;
    void this.flush();
  }

  /** Tries at once, without waiting for the next retry. */
  readonly retry = (): void => {
    clearTimeout(this.timer);
    void this.flush();
  };

  private later(ms: number): void {
    clearTimeout(this.timer);
    this.timer = setTimeout(() => void this.flush(), ms);
  }

  /** What can go now: up to the first held change, so the order stays. */
  private sendable(): PendingChange[] {
    const now = this.deps.now();
    const held = this.state.changes.findIndex((each) => (each.heldUntil ?? 0) > now);
    const free = held < 0 ? this.state.changes : this.state.changes.slice(0, held);
    if (held === 0) this.later(this.state.changes[0]!.heldUntil! - now);
    return free.slice(0, this.oneByOne ? 1 : MAX_BATCH);
  }

  async flush(): Promise<void> {
    if (this.busy || this.stopped) return;
    if (this.sendable().length === 0) return this.settle();
    this.busy = true;
    try {
      const mine = await this.deps.exclusive(() => this.sendBatch());
      if (!mine) return this.later(FIRST_RETRY_MS);
    } finally {
      this.busy = false;
    }
    if (this.failures === 0 && !this.stopped && this.state.changes.length > 0) await this.flush();
    else this.settle();
  }

  private settle(): void {
    if (this.failures === 0 && this.state.status !== 'idle') this.set({ status: 'idle' });
    if (this.state.changes.length > 0) return;
    for (const { resolve } of this.drained) resolve();
    this.drained.clear();
  }

  private async sendBatch(): Promise<void> {
    this.reload();
    const batch = this.sendable();
    if (batch.length === 0) return;
    this.inFlight = new Set(batch.map((each) => each.id));
    this.revision += 1;
    this.set({ status: this.failures > 0 ? 'retrying' : 'sending' });
    try {
      const workout = await this.deps.send(batch.map((each) => each.change));
      this.failures = 0;
      this.state = { ...this.state, confirmed: { workout, at: this.deps.now() } };
      this.sent(batch);
      this.deps.onConfirmed(workout);
    } catch (error) {
      this.failed(batch, error);
    } finally {
      this.revision += 1;
      this.inFlight.clear();
    }
  }

  private sent(batch: readonly PendingChange[]): void {
    const ids = new Set(batch.map((each) => each.id));
    this.update((list) => list.filter((each) => !ids.has(each.id)));
    if (this.state.changes.length === 0) this.oneByOne = false;
  }

  private failed(batch: readonly PendingChange[], error: unknown): void {
    const failure = this.deps.failureOf(error);
    if (failure === 'gone') {
      this.update(() => []);
      this.failures = 0;
      return this.deps.onGone();
    }
    if (failure === 'refused') {
      this.failures = 0;
      if (batch.length > 1) this.oneByOne = true;
      else {
        this.sent(batch);
        this.deps.onRefused(batch[0]!.change, error);
      }
      return;
    }
    this.failures += 1;
    this.set({ status: 'retrying' });
    this.later(Math.min(MAX_RETRY_MS, FIRST_RETRY_MS * 2 ** (this.failures - 1)));
    for (const { reject } of this.drained) reject(error);
    this.drained.clear();
  }
}
