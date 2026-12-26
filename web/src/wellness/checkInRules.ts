import type { CheckInAnswers } from '../api/types';

/**
 * What a check-in may hold (the app's check_in_rules.dart); the API refuses the same. Here only so
 * the dialog can say so before anything is sent.
 */

export const LIMITS = {
  restingHr: { min: 30, max: 130 },
  hrv: { min: 5, max: 250 },
  /** A night shorter or longer than this is asked about before it is saved. */
  night: { min: 60, max: 14 * 60 },
} as const;

const DAY_MINUTES = 24 * 60;

function minuteOf(clock: string): number {
  const [hour = 0, minute = 0] = clock.split(':').map(Number);
  return hour * 60 + minute;
}

type Night = Pick<CheckInAnswers, 'bedtime' | 'wakeTime'>;

/** Bedtime to wake time, across midnight; null without both. */
export function nightMinutes({ bedtime, wakeTime }: Night): number | null {
  if (!bedtime || !wakeTime) return null;
  return (minuteOf(wakeTime) - minuteOf(bedtime) + DAY_MINUTES) % DAY_MINUTES;
}

const isAnswer = (value: number | undefined): boolean =>
  value === undefined || (value >= 1 && value <= 5);

export const isWithin = (
  value: number | undefined,
  { min, max }: { min: number; max: number },
): boolean => value === undefined || (value >= min && value <= max);

/** Everything that keeps the answers from being saved, in the app's order and names. */
export function checkInProblems(answers: CheckInAnswers): string[] {
  const { soreness, rested, stress, sleepQuality, bedtime, wakeTime } = answers;
  const night = nightMinutes(answers);
  const checks: [string, boolean][] = [
    ['answerOutOfRange', ![soreness, rested, stress, sleepQuality].every(isAnswer)],
    ['nightIncomplete', Boolean(bedtime ?? wakeTime) && night === null],
    ['nightEmpty', night === 0],
    ['qualityWithoutNight', (night !== null) !== (sleepQuality !== undefined)],
    ['restingHrOutOfRange', !isWithin(answers.restingHr, LIMITS.restingHr)],
    ['hrvOutOfRange', !isWithin(answers.hrv, LIMITS.hrv)],
  ];
  return checks.filter(([, applies]) => applies).map(([problem]) => problem);
}

/** Whether a night is so short or so long that *Is that right?* is asked first. */
export function needsConfirming(answers: Night): boolean {
  const minutes = nightMinutes(answers);
  return minutes !== null && minutes > 0 && !isWithin(minutes, LIMITS.night);
}
