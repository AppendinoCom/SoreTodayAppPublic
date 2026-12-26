import type { RunDays, TodayPlan } from '../api/types';
import { dayString, formatPastDay } from '../lib/format';
import { t } from '../text/text';

type Program = NonNullable<TodayPlan['program']>;

/** Whether a program is not gone on with for now: it is paused, or begins on a later day. */
export const isWaiting = (run: Pick<RunDays, 'paused' | 'starts_on'>): boolean =>
  run.paused || Boolean(run.starts_on);

/** What a program waits for: the day it begins on, or null while it is only paused. */
export interface Waiting {
  programId: string;
  startsOn: string | null;
}

export function waitingOf(program: Program): Waiting | null {
  if (!isWaiting(program)) return null;
  // A paused program that begins later is first of all not begun, as in the app.
  return { programId: program.program_id, startsOn: program.starts_on ?? null };
}

/** "Program starts Mon, Jan 5", "Program paused since Sat, Dec 12". */
export function waitingText(program: Program): string {
  if (program.starts_on)
    return t('Program starts {day}', { day: formatPastDay(program.starts_on) });
  if (!program.paused_at) return t('Program paused');
  return t('Program paused since {day}', {
    day: formatPastDay(dayString(new Date(program.paused_at))),
  });
}
