import type { ReadinessDetails, WellnessDay } from '../api/types';
import { durationText } from './words';
import { t } from '../text/text';

/** The one line of advice of a day in the app's words (readiness_text.dart). */
const LINES: Record<string, (name: string, debt: number) => string> = {
  bodySignalsOff: () => t('Several signals are outside your normal range. An easy day may help.'),
  lowHardSession: (name) => t('Readiness is low and {name} is a hard session.', { name }),
  low: () => t('Readiness is low today. An easy day may suit you.'),
  overreaching: () => t('A very big training week: far above your usual.'),
  sleepDebt: (_, debt) =>
    t('You are {duration} short on sleep this week.', { duration: durationText(debt) }),
  bouncedBack: () => t('Back to High after two lower days.'),
  moderateHold: () => t('Readiness is a little low. Keeping your weights today may suit it.'),
  moderate: (name) => t('Readiness is moderate. {name} as planned.', { name }),
  moderateCardio: () => t('Readiness is moderate. Your cardio as planned.'),
  moderateFree: () => t('Readiness is moderate. A normal day.'),
  high: (name) => t('Readiness is high. A good day for {name}.', { name }),
  highFree: () => t('Readiness is high. Enjoy the day.'),
};

/** Lines that name a session say nothing without its name. */
const NAMES_SESSION = ['lowHardSession', 'moderate', 'high'];

function lineOf(details: ReadinessDetails, debt: number): string | null {
  const { line, lineFor } = details;
  if (NAMES_SESSION.includes(line) && !lineFor) return null;
  return LINES[line]?.(lineFor ?? '', debt) ?? null;
}

/**
 * What the app says of the day, by the name of its line in the snapshot; `null` for a day without
 * one, also one from an app that does not send it yet. Never worded here from the score alone.
 */
export function adviceLineOf(day: WellnessDay | undefined): string | null {
  const scores = day?.scores;
  if (!scores?.readinessDetails) return null;
  return lineOf(scores.readinessDetails, scores.sleepDetails?.tonight.debt ?? 0);
}

/** The same line as the Today of the Wellness focus words it (day_text.dart). */
export function focusLineOf(day: WellnessDay | undefined, bedtime: string | null): string | null {
  switch (day?.scores?.readinessDetails?.line) {
    case 'bodySignalsOff':
      return t('Your body is signalling strain. Keep today easy and sleep early.');
    case 'low':
    case 'lowHardSession':
      return t('Low readiness. A light day and an early night help most.');
    case 'overreaching':
      return t('A big week behind you. Recovery is the priority today.');
    case 'sleepDebt':
      return bedtime === null
        ? t("You're short on sleep. An early night helps most.")
        : t("You're short on sleep. Aim for bed by {bedtime}.", { bedtime });
    case 'bouncedBack':
      return t('Back to high. A good day for a harder effort.');
    default:
      return null;
  }
}
