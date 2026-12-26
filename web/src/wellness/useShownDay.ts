import type { WellnessDay } from '../api/types';
import { addDays, parseDay } from '../lib/format';
import { latestSent } from './snapshot';
import { dayOf, useRecentWellness, useWellnessDays } from './useWellness';

/** Days the strip over a day shows at once. */
export const STRIP_DAYS = 14;

const DAY_MS = 24 * 60 * 60 * 1000;

/** The last day of the strip that holds `day`: strips lie side by side, counted back from today. */
export function stripEnd(day: string, today: string): string {
  const back = Math.round((parseDay(today).getTime() - parseDay(day).getTime()) / DAY_MS);
  return addDays(today, -Math.floor(Math.max(0, back) / STRIP_DAYS) * STRIP_DAYS);
}

/** Today as the server has it; undefined while nothing of it is known. */
export function useToday(today: string): WellnessDay | undefined {
  return dayOf(useRecentWellness(STRIP_DAYS).data?.days, today);
}

/** Half a year, the most the API gives at once: how far back the last day sent is looked for. */
const LOOK_BACK = 182;

export interface ShownDay {
  /** The day whose numbers show: the one asked for, else the newest the phone sent. */
  day: string;
  /** The days of the strip around it. */
  days: WellnessDay[];
  /** Nothing was ever sent, in half a year. */
  isEmpty: boolean;
  isPending: boolean;
  error: Error | null;
  refetch: () => void;
}

/** The newest day the phone sent, looked for only without a day `asked` for. */
function useNewestDay(isOn: boolean) {
  const recent = useRecentWellness(STRIP_DAYS, { enabled: isOn });
  const inStrip = latestSent(recent.data?.days)?.day;
  const looksBack = isOn && recent.isSuccess && inStrip === undefined;
  const older = useRecentWellness(LOOK_BACK, { details: 'none', enabled: looksBack });
  return {
    day: inStrip ?? latestSent(older.data?.days)?.day,
    isEmpty: looksBack && older.data?.days.length === 0,
    queries: [...(isOn ? [recent] : []), ...(looksBack ? [older] : [])],
  };
}

/**
 * The day to show: `asked`, or without one today once the phone has sent it, and before that the
 * newest day it did send. Days show with everything their snapshot says.
 */
export function useShownDay(asked: string | null, today: string): ShownDay {
  const newest = useNewestDay(asked === null);
  const day = asked ?? newest.day ?? today;
  const end = stripEnd(day, today);
  const strip = useWellnessDays(addDays(end, 1 - STRIP_DAYS), end);
  const queries = [strip, ...newest.queries];
  return {
    day,
    days: strip.data?.days ?? [],
    isEmpty: newest.isEmpty,
    isPending: queries.some((query) => query.isPending),
    error: queries.find((query) => query.isError)?.error ?? null,
    refetch: () => queries.forEach((query) => void query.refetch()),
  };
}
