import { addDays } from '../plan/week-plan.js';

/**
 * Tonight: how much sleep the lifter needs, the debt they go to bed with and when to be in bed
 * (docs/WELLNESS.md 2.2, 2.3; the app's `tonight.dart`, `sleep_need.dart`, `sleep_day.dart`).
 * Pinned by `fixtures/tonight.json`.
 */

const DAY = 24 * 60;
/** Weights of the last nights in the sleep bank, newest first. */
export const BANK_WEIGHTS = [1, 0.85, 0.7, 0.55, 0.4, 0.25, 0.1] as const;
/** The last days tonight reads: the nights of the bank, and of the usual wake time. */
export const TONIGHT_DAYS = BANK_WEIGHTS.length;
const FEWEST_WAKES = 3;
const MINUTES_PER_POINT = 0.25;
const MOST_FOR_TRAINING = 45;
const DEBT_SHARE = 0.25;
const MOST_FOR_DEBT = 60;
const MOST_OVER_GOAL = 90;
/** The bedtime is told to five minutes. */
const BEDTIME_STEP = 5;
/** A night typed by hand is at most this long. */
const LONGEST_LOGGED = 16 * 60;

/** The setting with the lifter's sleep goal in minutes, and what the app takes it for. */
export const SLEEP_GOAL = 'sleepGoalMinutes';
const USUAL_GOAL = 480;

export const sleepGoalOf = (value: unknown): number =>
  typeof value === 'number' && Number.isInteger(value) && value >= 360 && value <= 600
    ? value
    : USUAL_GOAL;

/** What is stored of a day, as the app reads it. */
export interface NightFacts {
  /** The day's document: `sleep` as the health store measured it, `naps`. */
  document?: Record<string, unknown> | undefined;
  /** The morning check-in with its `bedtime` and `wakeTime`. */
  checkIn?: Record<string, unknown> | undefined;
}

interface Night {
  asleep: number;
  /** When it ended, minutes after midnight on the wall clock. */
  wake: number;
}

export interface Tonight {
  neededMinutes: number;
  debtMinutes: number;
  /** Minutes after midnight; null without a usual wake time. */
  bedtimeMinute: number | null;
}

const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

const mod = (value: number, by: number): number => ((value % by) + by) % by;

/** Rounded with halves away from zero, as the app rounds. */
const round = (value: number): number => Math.sign(value) * Math.round(Math.abs(value));

const isMoment = (value: unknown): value is string =>
  typeof value === 'string' && !Number.isNaN(Date.parse(value));

/** The night the health store measured; it needs its two ends and the minutes asleep. */
function measuredNight(sleep: unknown, utcOffsetMinutes: number): Night | null {
  if (!isRecord(sleep)) return null;
  const { start, end, asleepTo, asleepMinutes } = sleep;
  if (!isMoment(start) || !isMoment(end) || typeof asleepMinutes !== 'number') return null;
  const woke = new Date(isMoment(asleepTo) ? asleepTo : end);
  return {
    asleep: round(asleepMinutes),
    wake: mod(woke.getUTCHours() * 60 + woke.getUTCMinutes() + utcOffsetMinutes, DAY),
  };
}

function clockMinutes(text: unknown): number | null {
  const [, hour, minute] = /^(\d{2}):(\d{2})$/.exec(typeof text === 'string' ? text : '') ?? [];
  if (hour === undefined || Number(hour) > 23 || Number(minute) > 59) return null;
  return Number(hour) * 60 + Number(minute);
}

/** The night typed in the check-in, in bed from its bedtime to its wake time. */
function loggedNight(checkIn: Record<string, unknown> | undefined): Night | null {
  const bed = clockMinutes(checkIn?.['bedtime']);
  const wake = clockMinutes(checkIn?.['wakeTime']);
  if (bed === null || wake === null) return null;
  return { asleep: Math.min(mod(wake - bed, DAY), LONGEST_LOGGED), wake };
}

/** The mean of clock times on the clock face; null with fewer than three, or when they cancel out. */
function usualTime(times: readonly number[]): number | null {
  if (times.length < FEWEST_WAKES) return null;
  const angles = times.map((minutes) => (2 * Math.PI * minutes) / DAY);
  const x = angles.reduce((sum, angle) => sum + Math.cos(angle), 0);
  const y = angles.reduce((sum, angle) => sum + Math.sin(angle), 0);
  if (Math.abs(x) < 1e-9 && Math.abs(y) < 1e-9) return null;
  return mod(round((Math.atan2(y, x) / (2 * Math.PI)) * DAY), DAY);
}

export interface TonightFacts {
  /** The calendar day the night follows. */
  today: string;
  /** The stored days, by day; the last `TONIGHT_DAYS` are read. */
  days: ReadonlyMap<string, NightFacts>;
  goalMinutes: number;
  /** The load points of today's training (`loadPoints`). */
  loadPoints: number;
  /** Minutes east of UTC on the lifter's phone. */
  utcOffsetMinutes: number;
}

export function tonightOf(facts: TonightFacts): Tonight {
  const { today, days, goalMinutes: goal, loadPoints, utcOffsetMinutes } = facts;
  const last = BANK_WEIGHTS.map((weight, i) => {
    const stored = days.get(addDays(today, -i));
    // A measured night wins over a typed one.
    const night =
      measuredNight(stored?.document?.['sleep'], utcOffsetMinutes) ?? loggedNight(stored?.checkIn);
    const naps = stored?.document?.['naps'];
    return { weight, night, naps: typeof naps === 'number' ? round(naps) : 0 };
  });
  const balance = last.reduce(
    (sum, { weight, night, naps }) => sum + (night ? weight * (night.asleep + naps - goal) : 0),
    0,
  );
  const debt = Math.max(0, -balance);
  const neededMinutes = round(
    Math.min(
      goal + MOST_OVER_GOAL,
      goal +
        Math.min(MOST_FOR_TRAINING, loadPoints * MINUTES_PER_POINT) +
        Math.min(MOST_FOR_DEBT, debt * DEBT_SHARE),
    ),
  );
  const wake = usualTime(last.flatMap(({ night }) => night?.wake ?? []));
  return {
    neededMinutes,
    debtMinutes: round(debt),
    bedtimeMinute: wake === null ? null : bedtimeFor(wake, neededMinutes),
  };
}

const bedtimeFor = (wake: number, needed: number): number =>
  mod(Math.round(mod(wake - needed, DAY) / BEDTIME_STEP) * BEDTIME_STEP, DAY);
