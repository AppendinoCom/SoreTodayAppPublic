import { locale, t, tc } from '../text/text';

/** Times and small numbers as the app writes them on Wellness (wellness_text.dart). */

/** "7 h 05 min"; "45 min" under an hour. */
export function durationText(minutes: number): string {
  const whole = Math.round(minutes);
  if (whole < 60) return t('{minutes} min', { minutes: whole });
  return t('{hours} h {minutes} min', {
    hours: Math.floor(whole / 60),
    minutes: String(whole % 60).padStart(2, '0'),
  });
}

const DAY = 24 * 60;

/** Minutes after midnight on the lifter's clock: "23:24". */
export function clockText(minute: number): string {
  const whole = ((Math.round(minute) % DAY) + DAY) % DAY;
  return `${String(Math.floor(whole / 60)).padStart(2, '0')}:${String(whole % 60).padStart(2, '0')}`;
}

/** Exactly `digits` decimals: "34.0"; what rounds to nothing has no sign, never "-0.0". */
export const fixed = (value: number, digits = 1): string =>
  new Intl.NumberFormat(locale(), {
    minimumFractionDigits: digits,
    maximumFractionDigits: digits,
    signDisplay: 'negative',
  }).format(value);

/** "+0.1", "−0.2". */
export const signed = (value: number, digits = 1): string =>
  `${value >= 0 ? '+' : '\u2212'}${fixed(Math.abs(value), digits)}`;

/** Load points, whole: "1 point", "84 points". */
export const pointsText = (points: number): string =>
  t('{count, plural, one{{count} point} other{{count} points}}', { count: Math.round(points) });

/** The bands of Readiness and of the Sleep score as the phone names them. */
const BANDS: Readonly<Record<string, string>> = {
  low: tc('readiness', 'Low'),
  moderate: tc('readiness', 'Moderate'),
  high: tc('readiness', 'High'),
  great: tc('sleep', 'Great'),
  good: tc('sleep', 'Good'),
  fair: tc('sleep', 'Fair'),
  poor: tc('sleep', 'Poor'),
};

export const bandName = (band: string): string =>
  BANDS[band] ?? band.charAt(0).toUpperCase() + band.slice(1);
