import type { CardioGuide } from '../../api/types';

/**
 * The timer of a cardio session led part after part (the app's `SegmentClock` and `livePhaseOf`):
 * which part is on, how long it has left and how long each finished one took. A part with a time
 * ends by itself, one by distance when the lifter says so. Kept in the shape the app keeps it in.
 */
export interface PartClock {
  /** ISO moments; null before the start and while it runs. */
  startedAt: string | null;
  pausedAt: string | null;
  /** Seconds spent paused before `pausedAt`. */
  paused: number;
  /** The part on; as many as there are parts once all are over. */
  index: number;
  segments: number;
  /** Running seconds at which the part on began. */
  segmentStart: number;
  /** How many seconds each finished part took. */
  done: number[];
  /** How many finished parts were seen to; one of them that is not logged was deleted. */
  seen?: number;
}

export type GuidePart = CardioGuide['parts'][number];
type Parts = readonly Pick<GuidePart, 'seconds'>[];

export const newClock = (parts: Parts): PartClock => ({
  ...{ startedAt: null, pausedAt: null, paused: 0 },
  ...{ index: 0, segments: parts.length, segmentStart: 0, done: [] },
});

export const isStarted = (clock: PartClock): boolean => clock.startedAt !== null;
export const isPaused = (clock: PartClock): boolean => clock.pausedAt !== null;
export const isOver = (clock: PartClock): boolean => clock.index >= clock.segments;
export const isRunning = (clock: PartClock): boolean =>
  isStarted(clock) && !isPaused(clock) && !isOver(clock);

const between = (from: string, to: number): number => Math.trunc((to - Date.parse(from)) / 1000);

/** Seconds run since the start, pauses left out. */
export function elapsed({ startedAt, pausedAt, paused }: PartClock, now: number): number {
  if (startedAt === null) return 0;
  return between(startedAt, pausedAt === null ? now : Date.parse(pausedAt)) - paused;
}

/** Seconds into the part on. */
export const inPart = (clock: PartClock, now: number): number =>
  elapsed(clock, now) - clock.segmentStart;

/** The part on ends after `seconds`. */
const ended = (clock: PartClock, seconds: number): PartClock => ({
  ...clock,
  index: clock.index + 1,
  segmentStart: clock.segmentStart + seconds,
  done: [...clock.done, seconds],
});

/** Ends every part whose time is up, each at its own length, so a late look still lands right. */
export function settled(clock: PartClock, parts: Parts, now: number): PartClock {
  let next = clock;
  while (isRunning(next)) {
    const seconds = parts[next.index]?.seconds ?? null;
    if (seconds === null || inPart(next, now) < seconds) break;
    next = ended(next, seconds);
  }
  return next;
}

export type Press = 'start' | 'pause' | 'resume' | 'next' | 'finish';

function resumed(clock: PartClock, now: number): PartClock {
  if (clock.pausedAt === null || isOver(clock)) return clock;
  return { ...clock, pausedAt: null, paused: clock.paused + between(clock.pausedAt, now) };
}

/** The session is over now: the part on counts as done, the ones after it were not reached. */
const finished = (clock: PartClock, now: number): PartClock =>
  isStarted(clock) && !isOver(clock)
    ? { ...ended(clock, inPart(clock, now)), index: clock.segments }
    : clock;

/** The clock after what the lifter pressed; a press that does not apply changes nothing. */
export function pressed(clock: PartClock, parts: Parts, press: Press, now: number): PartClock {
  const at = settled(clock, parts, now);
  switch (press) {
    case 'start':
      return isStarted(at) ? at : { ...at, startedAt: new Date(now).toISOString() };
    case 'pause':
      return isRunning(at) ? { ...at, pausedAt: new Date(now).toISOString() } : at;
    case 'resume':
      return resumed(at, now);
    case 'next':
      return isStarted(at) && !isOver(at) ? ended(at, inPart(at, now)) : at;
    case 'finish':
      return finished(at, now);
  }
}

/** How many seconds before a part ends it is counted down. */
export const COUNTDOWN_SECONDS = 3;

/** Where a session stands, as the page shows it. */
export interface Phase {
  /** Seconds left in the part; null for one that ends on distance or by hand. */
  left: number | null;
  /** 3, 2, 1 before the next part; null outside that and in the last one. */
  countdown: number | null;
  /** Seconds of the session still to go, a distance at its pace. */
  toGo: number;
}

/** Null once the session is over. */
export function phaseOf(
  clock: PartClock,
  parts: readonly Pick<GuidePart, 'seconds' | 'estimated_seconds'>[],
  now: number,
): Phase | null {
  const at = settled(clock, parts, now);
  const part = parts[at.index];
  if (!part) return null;
  const { seconds } = part;
  const left =
    seconds === null
      ? null
      : Math.min(seconds, Math.max(0, seconds - (isStarted(at) ? inPart(at, now) : 0)));
  const after = parts.slice(at.index + 1);
  const isCounted = after.length > 0 && left !== null && left > 0 && left <= COUNTDOWN_SECONDS;
  // A part that says neither time nor distance counts as a minute.
  const length = (one: { estimated_seconds: number }) => one.estimated_seconds || 60;
  return {
    left,
    countdown: isCounted ? left : null,
    toGo: after.reduce((sum, one) => sum + length(one), left ?? length(part)),
  };
}
