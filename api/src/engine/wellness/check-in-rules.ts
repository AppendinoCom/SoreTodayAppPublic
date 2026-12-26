/**
 * What a morning check-in may hold (the app's `check_in_rules.dart`, docs/WELLNESS.md 6.2). Health
 * data: nothing here is ever logged.
 */

export const CHECK_IN_LIMITS = {
  restingHr: { min: 30, max: 130 },
  hrv: { min: 5, max: 250 },
  /** A night shorter or longer than this is asked about before it is saved. */
  nightMinutes: { min: 60, max: 14 * 60 },
} as const;

/** What the lifter answered; the night and the typed heart values are left out when not given. */
export interface CheckInAnswers {
  soreness: number;
  rested: number;
  stress: number;
  /** Wall clock, `23:05`. */
  bedtime?: string | undefined;
  wakeTime?: string | undefined;
  sleepQuality?: number | undefined;
  restingHr?: number | undefined;
  hrv?: number | undefined;
}

export const CHECK_IN_PROBLEMS = [
  'answerOutOfRange',
  'nightIncomplete',
  'nightEmpty',
  'qualityWithoutNight',
  'restingHrOutOfRange',
  'hrvOutOfRange',
] as const;
export type CheckInProblem = (typeof CHECK_IN_PROBLEMS)[number];

const DAY_MINUTES = 24 * 60;

function minuteOf(clock: string): number {
  const [hour = 0, minute = 0] = clock.split(':').map(Number);
  return hour * 60 + minute;
}

/** Bedtime to wake time, across midnight; null without both. */
export function nightMinutesOf({ bedtime, wakeTime }: CheckInAnswers): number | null {
  if (bedtime === undefined || wakeTime === undefined) return null;
  return (minuteOf(wakeTime) - minuteOf(bedtime) + DAY_MINUTES) % DAY_MINUTES;
}

const isAnswer = (value: number | undefined): boolean =>
  value === undefined || (value >= 1 && value <= 5);

const isWithin = (value: number | undefined, { min, max }: { min: number; max: number }) =>
  value === undefined || (value >= min && value <= max);

/** Everything that keeps the answers from being saved, in the app's order. */
export function checkInProblems(answers: CheckInAnswers): CheckInProblem[] {
  const { soreness, rested, stress, sleepQuality, bedtime, wakeTime } = answers;
  const night = nightMinutesOf(answers);
  const isBegun = bedtime !== undefined || wakeTime !== undefined;
  const checks: Record<CheckInProblem, boolean> = {
    answerOutOfRange: ![soreness, rested, stress, sleepQuality].every(isAnswer),
    nightIncomplete: isBegun && night === null,
    nightEmpty: night === 0,
    qualityWithoutNight: (night !== null) !== (sleepQuality !== undefined),
    restingHrOutOfRange: !isWithin(answers.restingHr, CHECK_IN_LIMITS.restingHr),
    hrvOutOfRange: !isWithin(answers.hrv, CHECK_IN_LIMITS.hrv),
  };
  return CHECK_IN_PROBLEMS.filter((problem) => checks[problem]);
}

/** Whether a night is so short or so long that the lifter is asked *Is that right?* first. */
export function nightNeedsConfirming(answers: CheckInAnswers): boolean {
  const minutes = nightMinutesOf(answers);
  return minutes !== null && minutes > 0 && !isWithin(minutes, CHECK_IN_LIMITS.nightMinutes);
}
