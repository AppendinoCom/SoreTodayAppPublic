import type { EnergyDetails } from '../api/types';
import { dayString, formatNumber, formatTime } from '../lib/format';
import { t } from '../text/text';

/**
 * The estimate of what is left in the tank at `now`, read from the course the phone wrote for the
 * day: the last number at or before that minute. `null` before waking and once the day is over,
 * because the course says nothing of another day.
 */
export function energyAt(energy: EnergyDetails, now: Date): number | null {
  const woke = new Date(energy.wokeAt);
  const minutes = Math.floor((now.getTime() - woke.getTime()) / 60_000);
  if (minutes < 0 || dayString(woke) !== dayString(now)) return null;
  return energy.course.findLast(({ after }) => after <= minutes)?.value ?? null;
}

/** What the number starts at and what "by tonight" counts, as the app says it. */
export function energyCaption(
  { bedtime, tonight }: EnergyDetails,
  readiness: number,
  countsPlan: boolean,
): string {
  const start = t('Starts at Readiness {readiness}.', { readiness });
  if (tonight == null || bedtime == null) {
    return `${start} ${t('By tonight appears once 3 nights give a usual bedtime.')}`;
  }
  const time = formatTime(bedtime);
  const then = countsPlan
    ? t(
        'By tonight: with the training done and any still planned, at your usual bedtime, {time}.',
        { time },
      )
    : t("By tonight: with today's activity so far, at your usual bedtime, {time}.", { time });
  return `${start} ${then}`;
}

/** The app's rule (`EnergyRules`): the first hours awake cost nothing, then so much each. */
const FREE_HOURS = 8;
const POINTS_AN_HOUR = 2.5;

export interface EnergyPart {
  name: string;
  /** Where the points come from. */
  why: string;
  points: number;
}

/** What has taken energy off since waking, with the points the phone worked out. */
export function energyParts(energy: EnergyDetails, now: Date): EnergyPart[] {
  const { strain, trainingPoints, stress, stressPoints, wokeAt } = energy;
  const hours = Math.max(0, now.getTime() - Date.parse(wokeAt)) / 3_600_000;
  return [
    {
      name: t('Training so far'),
      why: t('Strain {strain} × 0.45', { strain: formatNumber(strain, 0) }),
      points: trainingPoints,
    },
    {
      name: t('Stress'),
      why:
        stress == null
          ? t('No check-in today: nothing taken')
          : t('Answer {stress}: only 3 and up take points', { stress }),
      points: stressPoints,
    },
    {
      name: t('Hours awake'),
      why: t('{hours} h: 2.5 an hour after the first 8', { hours: formatNumber(hours, 1) }),
      points: POINTS_AN_HOUR * Math.max(0, hours - FREE_HOURS),
    },
  ];
}

/** How "by tonight" is worked out. */
export function energyTonight(
  { bedtime, tonight, tonightStrain }: EnergyDetails,
  countsPlan: boolean,
): string {
  if (tonight == null || bedtime == null || tonightStrain == null)
    return t(
      'By tonight is the same sum at your usual bedtime. It needs at least 3 nights with a bedtime.',
    );
  const sum = {
    time: formatTime(bedtime),
    strain: formatNumber(tonightStrain, 0),
    energy: tonight,
  };
  return countsPlan
    ? t(
        'By tonight is the same sum at your usual bedtime, {time}, with the Strain of what you trained and what is still planned: Strain {strain}, so {energy}.',
        sum,
      )
    : t(
        "By tonight is the same sum at your usual bedtime, {time}, with the Strain of today's activity so far: Strain {strain}, so {energy}.",
        sum,
      );
}
