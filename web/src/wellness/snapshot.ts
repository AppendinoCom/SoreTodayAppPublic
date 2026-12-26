import type { WellnessDay } from '../api/types';
import type { DIAL_TONES } from '../ui/Dials';
import { formatLongDay, formatTime } from '../lib/format';
import { t } from '../text/text';

export type Tone = keyof typeof DIAL_TONES;

/** Whether the health store said anything of the day. */
export const hasSignals = (day: WellnessDay): boolean =>
  Object.values(day.values).some((value) => value !== null && value !== undefined);

export const hasData = (day: WellnessDay): boolean =>
  day.scores !== null || day.check_in !== null || hasSignals(day);

/** The newest day the phone sent numbers or signals of; the API lists the newest first. */
export const latestSent = (days: readonly WellnessDay[] | undefined): WellnessDay | undefined =>
  days?.find((day) => day.scores !== null || hasSignals(day));

/** The colour of a Readiness by its band, as on the app's dial. */
export function bandTone(band: string | null | undefined): Tone {
  if (band === 'high') return 'ac';
  if (band === 'moderate') return 'am';
  return band === 'low' ? 'rd' : 'mu';
}

/**
 * What to know before reading the numbers of a day: that today's are not here yet and which day
 * these are from. `null` when they are of the day asked for.
 */
export const fromDayLine = (shown: string, today: string): string | null =>
  shown === today
    ? null
    : t('Your phone has not sent today yet. These numbers are from {day}.', {
        day: formatLongDay(shown),
      });

/** "As of 14:05": when the phone last changed today's numbers. */
export const sentAt = (day: WellnessDay): string | null =>
  day.scores?.at ? t('As of {time}', { time: formatTime(day.scores.at) }) : null;

/** From this version on a snapshot says which check-in it counts. */
const NAMES_CHECK_IN = 3;

/**
 * Whether the day has a check-in the phone's numbers do not count yet, because it was given or
 * changed after they were worked out. The web never fills the score in itself.
 */
export function isCheckInPending({ check_in: answers, scores }: WellnessDay): boolean {
  if (answers === null) return false;
  if (scores !== null && scores.algorithm < NAMES_CHECK_IN) return false;
  if (!scores?.checkInAt) return true;
  return Date.parse(answers.answeredAt) > Date.parse(scores.checkInAt);
}
