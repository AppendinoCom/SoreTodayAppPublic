import { isRunning, newClock, pressed, settled, type PartClock, type Press } from './partClock';

/** A session is not gone on with after so long, as in the app. */
const KEPT_MS = 24 * 60 * 60 * 1000;

export interface PartClocksDeps {
  storage: Pick<Storage, 'getItem' | 'setItem'>;
  key: string;
  now(): number;
}

/** `held` stands still with its workout, not by the lifter's own pause. */
type KeptClock = PartClock & { held?: boolean };
type Clocks = Readonly<Record<string, KeptClock>>;
type Parts = Parameters<typeof settled>[1];

const isClock = (value: unknown): value is PartClock =>
  typeof value === 'object' && value !== null && Array.isArray((value as PartClock).done);

/** Names the clock of an exercise in a workout. */
export const clockKey = (workoutId: string, exerciseKey: string): string =>
  `${workoutId}/${exerciseKey}`;

/**
 * The clocks of the cardio sessions of this browser. They live outside the pages, so a session runs
 * on while another page is open, and in the browser's storage, so it survives a reload.
 */
export class PartClocks {
  private clocks: Clocks;
  private readonly listeners = new Set<() => void>();

  constructor(private readonly deps: PartClocksDeps) {
    this.clocks = this.read();
  }

  private read(): Clocks {
    try {
      const stored = JSON.parse(this.deps.storage.getItem(this.deps.key) ?? '{}') as unknown;
      const since = this.deps.now() - KEPT_MS;
      return Object.fromEntries(
        Object.entries((stored ?? {}) as Record<string, unknown>).filter(
          (entry): entry is [string, PartClock] =>
            isClock(entry[1]) && Date.parse(entry[1].startedAt ?? '') > since,
        ),
      );
    } catch {
      return {};
    }
  }

  readonly snapshot = (): Clocks => this.clocks;

  readonly subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
  };

  private tell(): void {
    for (const listener of this.listeners) listener();
  }

  private set(clocks: Clocks): void {
    this.clocks = clocks;
    try {
      this.deps.storage.setItem(this.deps.key, JSON.stringify(clocks));
    } catch {
      // The session runs on in this tab.
    }
    this.tell();
  }

  /** Another tab changed them. */
  reload(): void {
    this.clocks = this.read();
    this.tell();
  }

  /** The clock under `key`; a new one where there is none or the session has other parts now. */
  of(key: string, parts: Parts): PartClock {
    const clock = this.clocks[key];
    return clock?.segments === parts.length ? clock : newClock(parts);
  }

  press(key: string, parts: Parts, press: Press): PartClock {
    const before = this.of(key, parts);
    const clock = pressed(before, parts, press, this.deps.now());
    if (clock !== before) this.set({ ...this.clocks, [key]: clock });
    return clock;
  }

  /** Ends the parts whose time is up and answers the clock. */
  settle(key: string, parts: Parts): PartClock {
    const before = this.of(key, parts);
    const clock = settled(before, parts, this.deps.now());
    if (clock !== before) this.set({ ...this.clocks, [key]: clock });
    return clock;
  }

  /** The first `count` ended parts were seen to: logged, unless they were by hand already. */
  see(key: string, count: number): void {
    const clock = this.clocks[key];
    if (clock && clock.seen !== count)
      this.set({ ...this.clocks, [key]: { ...clock, seen: count } });
  }

  private change(workoutId: string, to: (clock: KeptClock) => KeptClock | null): void {
    const changed = Object.entries(this.clocks).flatMap(([key, clock]) => {
      const next = key.startsWith(`${workoutId}/`) ? to(clock) : null;
      return next === null ? [] : [[key, next] as const];
    });
    if (changed.length > 0) this.set({ ...this.clocks, ...Object.fromEntries(changed) });
  }

  /** The workout was paused: what runs in it stands still with it. */
  hold(workoutId: string): void {
    const pausedAt = new Date(this.deps.now()).toISOString();
    this.change(workoutId, (clock) =>
      isRunning(clock) ? { ...clock, pausedAt, held: true } : null,
    );
  }

  /** The workout goes on, and what it held with it. */
  release(workoutId: string): void {
    this.change(workoutId, (clock) =>
      clock.held ? { ...pressed(clock, [], 'resume', this.deps.now()), held: false } : null,
    );
  }

  /** Forgets the clock of an exercise, or with only a workout all of its clocks. */
  forget(workoutId: string, exerciseKey?: string): void {
    const isOwn = (key: string) =>
      exerciseKey === undefined
        ? key.startsWith(`${workoutId}/`)
        : key === clockKey(workoutId, exerciseKey);
    const left = Object.entries(this.clocks).filter(([key]) => !isOwn(key));
    if (left.length < Object.keys(this.clocks).length) this.set(Object.fromEntries(left));
  }
}
