import type { TimerBeep } from '../../prefs/appPrefs';
import type { RestKind, RestPlan } from './restRules';

/**
 * A running rest. It knows the moment it ends, not a count, so it stays right through a sleeping
 * tab, a reload and a page left and come back to (the app's `RestTimer`). Times in ms.
 */
export interface RestTimer {
  workoutId: string;
  exerciseName: string;
  kind: RestKind;
  startedAt: number;
  endsAt: number;
  /** The set it follows; null for a rest started by hand. */
  origin: RestOrigin | null;
  /** The browser tab that sounds it. */
  tab: string;
}

/** The set a rest follows, so the rest really taken can be written down with it. */
export interface RestOrigin {
  exercise_id: string;
  slot_id: string | null;
  type: string;
  set_index: number;
}

/** Longer than this was no rest: the lifter walked away. */
const MAX_REST_SECONDS = 30 * 60;

export const secondsLeft = (timer: RestTimer, now: number): number =>
  Math.max(0, Math.ceil((timer.endsAt - now) / 1000));

export const restProgress = (timer: RestTimer, now: number): number => {
  const all = timer.endsAt - timer.startedAt;
  return all <= 0 ? 1 : Math.min(1, Math.max(0, (now - timer.startedAt) / all));
};

export type Beep = 'tick' | 'lastTick' | 'end';

/** The sound due with so many whole seconds left (the app's `beepFor`). */
export function beepFor(setting: TimerBeep, left: number): Beep | null {
  if (setting === 'off' || left < 0) return null;
  if (left === 0) return 'end';
  const countdown = setting === 'last5' ? 5 : setting === 'last10' ? 10 : 0;
  if (left > countdown) return null;
  return left <= 3 ? 'lastTick' : 'tick';
}

interface RestState {
  timer: RestTimer | null;
  /** The rest whose taken time is not final yet: it ends with the next set logged. */
  open: { workoutId: string; origin: RestOrigin; since: number } | null;
  /** A paused workout and the rest it holds. */
  held: { workoutId: string; since: number; timer: RestTimer | null } | null;
}

const NOTHING: RestState = { timer: null, open: null, held: null };

export interface RestClockDeps {
  storage: Pick<Storage, 'getItem' | 'setItem' | 'removeItem'>;
  key: string;
  tab: string;
  now(): number;
  /** Writes down the rest taken after a set. */
  onTaken(workoutId: string, origin: RestOrigin, seconds: number): void;
}

const movedBy = (timer: RestTimer, by: number): RestTimer => ({
  ...timer,
  startedAt: timer.startedAt + by,
  endsAt: timer.endsAt + by,
});

/** The rest timer of the browser. It lives outside the pages, so a rest runs on across them. */
export class RestClock {
  private state: RestState;
  private readonly listeners = new Set<() => void>();

  constructor(private readonly deps: RestClockDeps) {
    this.state = this.read();
  }

  private read(): RestState {
    try {
      const stored = JSON.parse(this.deps.storage.getItem(this.deps.key) ?? 'null') as unknown;
      return stored !== null && typeof stored === 'object'
        ? { ...NOTHING, ...(stored as Partial<RestState>) }
        : NOTHING;
    } catch {
      return NOTHING;
    }
  }

  readonly timer = (): RestTimer | null => this.state.timer;

  readonly subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
  };

  private set(part: Partial<RestState>): void {
    this.state = { ...this.state, ...part };
    try {
      this.deps.storage.setItem(this.deps.key, JSON.stringify(this.state));
    } catch {
      // The rest runs on in this tab.
    }
    for (const listener of this.listeners) listener();
  }

  /** Another tab changed the rest. */
  reload(): void {
    this.state = this.read();
    for (const listener of this.listeners) listener();
  }

  /** Starts a rest in place of the one running. */
  start(
    { seconds, kind }: RestPlan,
    of: { workoutId: string; exerciseName: string; origin: RestOrigin | null },
  ): void {
    const now = this.deps.now();
    this.close(of.workoutId);
    const { workoutId, origin } = of;
    this.set({
      timer: { ...of, kind, startedAt: now, endsAt: now + seconds * 1000, tab: this.deps.tab },
      open: origin === null ? null : { workoutId, origin, since: now },
    });
  }

  /** Makes the rest longer, or shorter when negative; never ending before now. */
  shift(seconds: number): void {
    const { timer } = this.state;
    if (!timer) return;
    const endsAt = Math.max(this.deps.now(), timer.endsAt + seconds * 1000);
    this.set({ timer: { ...timer, endsAt, tab: this.deps.tab } });
  }

  /** Ends the rest early. Until the next set is logged it counts as what the timer ran. */
  skip(): void {
    const { timer } = this.state;
    if (timer) this.end(Math.floor((this.deps.now() - timer.startedAt) / 1000), true);
  }

  /** The rest ran out: called by whoever watches the time; answers whether it just did. */
  expire(): boolean {
    const { timer } = this.state;
    if (!timer || this.deps.now() < timer.endsAt) return false;
    // Every open tab sees it end; one of them writes it down.
    this.end(Math.round((timer.endsAt - timer.startedAt) / 1000), timer.tab === this.deps.tab);
    return true;
  }

  private end(seconds: number, isMine: boolean): void {
    const { timer, open } = this.state;
    this.set({ timer: null });
    if (isMine && open && timer?.origin) this.deps.onTaken(open.workoutId, open.origin, seconds);
  }

  /** A set was logged: the rest before it is over, and what it came to is written down. */
  close(workoutId: string): void {
    const { open, timer } = this.state;
    if (timer?.workoutId === workoutId) this.set({ timer: null });
    if (!open || open.workoutId !== workoutId) return;
    this.set({ open: null });
    const seconds = Math.floor((this.deps.now() - open.since) / 1000);
    if (seconds >= 0 && seconds <= MAX_REST_SECONDS)
      this.deps.onTaken(workoutId, open.origin, seconds);
  }

  /** The workout was paused: its rest stops where it stands, with no signal. */
  hold(workoutId: string): void {
    const { timer, held } = this.state;
    if (held?.workoutId === workoutId) return;
    const own = timer?.workoutId === workoutId ? timer : null;
    this.set({
      held: { workoutId, since: this.deps.now(), timer: own },
      ...(own && { timer: null }),
    });
  }

  /** The workout goes on: a held rest runs on from where it stopped. */
  release(workoutId: string): void {
    const { held, open, timer } = this.state;
    if (held?.workoutId !== workoutId) return;
    const now = this.deps.now();
    const by = now - held.since;
    const moved = held.timer && movedBy(held.timer, by);
    this.set({
      held: null,
      ...(open?.workoutId === workoutId && { open: { ...open, since: open.since + by } }),
      ...(moved && moved.endsAt > now && timer === null && { timer: moved }),
    });
  }

  /** Drops the rest of a workout without a word: it was finished or thrown away. */
  stopFor(workoutId: string): void {
    const { timer, open, held } = this.state;
    this.set({
      ...(timer?.workoutId === workoutId && { timer: null }),
      ...(open?.workoutId === workoutId && { open: null }),
      ...(held?.workoutId === workoutId && { held: null }),
    });
  }
}
