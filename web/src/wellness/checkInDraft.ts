import type { CheckInAnswers, WellnessDay } from '../api/types';
import { parseDay } from '../lib/format';
import { checkInProblems, nightMinutes, LIMITS } from './checkInRules';
import { durationText } from './words';
import { locale, t } from '../text/text';

/** The answers while the lifter gives them; what is typed stays as it was typed. */
export interface CheckInDraft {
  soreness: number | null;
  rested: number | null;
  stress: number | null;
  bedtime: string;
  wakeTime: string;
  sleepQuality: number | null;
  restingHr: string;
  hrv: string;
}

type Stored = NonNullable<WellnessDay['check_in']>;

const typed = (value: number | null | undefined): string => (value == null ? '' : String(value));

/** The stored answers, to change; empty for a new check-in. */
export const draftOf = (stored: Stored | null | undefined): CheckInDraft => ({
  soreness: stored?.soreness ?? null,
  rested: stored?.rested ?? null,
  stress: stored?.stress ?? null,
  bedtime: stored?.bedtime ?? '',
  wakeTime: stored?.wakeTime ?? '',
  sleepQuality: stored?.sleepQuality ?? null,
  restingHr: typed(stored?.restingHr),
  hrv: typed(stored?.hrv),
});

export const withoutNight = (draft: CheckInDraft): CheckInDraft => ({
  ...draft,
  ...{ bedtime: '', wakeTime: '', sleepQuality: null },
});

/** A typed number; undefined for none, NaN for what is not one. */
function numberOf(text: string, pattern: RegExp): number | undefined {
  const trimmed = text.trim().replace(',', '.');
  if (trimmed === '') return undefined;
  return pattern.test(trimmed) ? Number(trimmed) : Number.NaN;
}

export const restingHrOf = (draft: CheckInDraft) => numberOf(draft.restingHr, /^\d+$/);
export const hrvOf = (draft: CheckInDraft) => numberOf(draft.hrv, /^\d+(\.\d+)?$/);

/** What it would send; null until the three answers are given and everything is in range. */
export function answersOf(draft: CheckInDraft): CheckInAnswers | null {
  const { soreness, rested, stress, bedtime, wakeTime, sleepQuality } = draft;
  if (soreness === null || rested === null || stress === null) return null;
  const restingHr = restingHrOf(draft);
  const hrv = hrvOf(draft);
  if (Number.isNaN(restingHr) || Number.isNaN(hrv)) return null;
  const answers: CheckInAnswers = {
    ...{ soreness, rested, stress },
    ...(bedtime && { bedtime }),
    ...(wakeTime && { wakeTime }),
    ...(sleepQuality !== null && { sleepQuality }),
    ...(restingHr !== undefined && { restingHr }),
    ...(hrv !== undefined && { hrv }),
  };
  return checkInProblems(answers).length === 0 ? answers : null;
}

/** What to ask about a night that is hardly one, in the app's words. */
export function confirmText({ bedtime = '', wakeTime = '' }: CheckInAnswers): string {
  const minutes = nightMinutes({ bedtime, wakeTime }) ?? 0;
  const said = { bedtime, wakeTime, duration: durationText(minutes) };
  return minutes < LIMITS.night.min
    ? t(
        '{bedtime} to {wakeTime} is {duration} of sleep. Under an hour is rare: check the wake time.',
        said,
      )
    : t(
        '{bedtime} to {wakeTime} is {duration} of sleep. Over 14 hours is rare: check the bedtime.',
        said,
      );
}

/** What is asked beyond the three: only what the health store does not have of the day. */
export interface CheckInQuestions {
  night: boolean;
  restingHr: boolean;
  hrv: boolean;
}

export function questionsOf(day: WellnessDay | undefined): CheckInQuestions {
  const { sleep, nightHr, hrv } = day?.values ?? {};
  const given = day?.check_in;
  return {
    // What was answered before stays to change, whatever came in since.
    night: sleep == null || given?.bedtime !== undefined,
    restingHr: nightHr == null || given?.restingHr !== undefined,
    hrv: hrv == null || given?.hrv !== undefined,
  };
}

const longWeekday = new Intl.DateTimeFormat(locale(), { weekday: 'long' });

export const askText = (day: string, today: string): string =>
  day === today
    ? t('How do you feel this morning?')
    : t('How did you feel on {weekday} morning?', {
        weekday: longWeekday.format(parseDay(day)),
      });

/** The days put away with *Not today* that are kept, as in the app. */
const SKIPPED_KEPT = 31;

export const skippedDays = (value: unknown): string[] =>
  Array.isArray(value) ? value.filter((day): day is string => typeof day === 'string') : [];

export const skippedWith = (skipped: readonly string[], day: string): string[] =>
  [...new Set([...skipped, day])].sort().slice(-SKIPPED_KEPT);
