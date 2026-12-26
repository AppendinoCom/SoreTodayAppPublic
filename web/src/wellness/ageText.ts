import type { AgeDetails } from '../api/types';
import { fixed, signed } from './words';
import { t } from '../text/text';

/** The app's words for the biological age and what moves it (age_text.dart). */

type Factor = AgeDetails['factors'][number];

const NAMES: Record<string, string> = {
  sleep: t('Sleep'),
  nightHr: t('Night heart rate'),
  hrv: t('HRV'),
  activity: t('Activity'),
  strength: t('Strength'),
  stress: t('Stress'),
};

export const factorName = (factor: string): string => NAMES[factor] ?? factor;

/** "3.7 years under your age of 38". */
export function gapText(estimate: number, age: number): string {
  const gap = fixed(Math.abs(estimate - age));
  if (gap === fixed(0)) return t('the same as your age of {age}', { age });
  return estimate < age
    ? t('{gap} years under your age of {age}', { gap, age })
    : t('{gap} years over your age of {age}', { gap, age });
}

function strengthInput(days: number): string {
  if (days === 0) return t('No lifting days in the last 14');
  return t('{days, plural, one{Lifting {days} day a week} other{Lifting {days} days a week}}', {
    days: Number(days.toFixed(1)),
  });
}

/** What went into a factor: "260 min of training a week". */
export function factorInput({ factor, input, expected }: Factor, age: number | null): string {
  const whole = String(Math.round(input));
  switch (factor) {
    case 'sleep':
      return input >= 7 && input <= 9
        ? t('{hours} h a night, between 7 and 9', { hours: fixed(input) })
        : t('{hours} h a night', { hours: fixed(input) });
    case 'nightHr':
      return t('{rate} bpm, 30-day mean', { rate: whole });
    case 'hrv':
      return t('{value} ms against {expected} expected at {age}', {
        value: whole,
        expected: Math.round(expected ?? 0),
        age: age ?? 0,
      });
    case 'activity':
      return t('{minutes} min of training a week', { minutes: whole });
    case 'strength':
      return strengthInput(input);
    case 'stress':
      return t('Check-in average {average}', { average: fixed(input) });
    default:
      return '';
  }
}

const NEEDS: Record<string, string> = {
  sleep: t('Needs 7 nights from a watch or the check-in'),
  nightHr: t('Needs a watch, or a resting heart rate typed into the check-in'),
  hrv: t('Needs a watch, or HRV typed into the check-in'),
  stress: t('Needs the check-in'),
};

/** What a factor left out needs; HRV that is there but has no age to compare with needs that. */
export const factorNeeds = (factor: string, age: AgeDetails): string =>
  factor === 'hrv' && age.missing === 'birthYear' && age.heartDays > 0
    ? t('Needs your birth year')
    : (NEEDS[factor] ?? '');

/** The sum written out: "38 − 1.5 − 1.0 + 0.2", or with the sum held at 12 years "45 + 12.0". */
export function sumText({ age, years, factors }: AgeDetails): string {
  const parts = (values: readonly number[]) =>
    values.map((value) => signed(value).replace(/^./, (sign) => `${sign} `)).join(' ');
  const sum = factors.reduce((total, factor) => total + factor.years, 0);
  const isHeld = Math.abs(sum - (years ?? 0)) > 0.01;
  return `${age} ${parts(isHeld ? [years ?? 0] : factors.map((factor) => factor.years))}`;
}

export const builtFrom = ({ nights, heartDays, checkIns }: AgeDetails): string =>
  t(
    'Built from the last 30 days: {nights, plural, one{{nights} night} other{{nights} nights}}, {heartDays, plural, one{{heartDays} day of heart data} other{{heartDays} days of heart data}}, {checkIns, plural, one{{checkIns} check-in} other{{checkIns} check-ins}}; training from the last 14 days.',
    { nights, heartDays, checkIns },
  );

/** Sleep values the estimate needs. */
const NIGHTS_NEEDED = 7;

export const tooLittle = ({ nights }: AgeDetails): string =>
  nights === 0
    ? t('Not enough to estimate yet: it needs {needed} days with a sleep value.', {
        needed: NIGHTS_NEEDED,
      })
    : t('Not enough to estimate yet: {nights} of {needed} days with a sleep value.', {
        nights,
        needed: NIGHTS_NEEDED,
      });
