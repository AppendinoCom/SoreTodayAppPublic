import type { SleepDetails, WellnessDay } from '../api/types';
import { addDays, formatNumber, formatTime } from '../lib/format';
import type { PartRow } from './readinessText';
import { clockText, durationText, fixed, pointsText } from './words';
import { t } from '../text/text';

/** What the Sleep page of the app says of a night (sleep_contributors.dart, sleep_need_card). */

const NAMES: Record<string, string> = {
  timeAsleep: t('Time asleep'),
  efficiency: t('Efficiency'),
  continuity: t('Continuity'),
  deep: t('Deep sleep'),
  rem: t('REM sleep'),
  heartRateDip: t('Heart rate dip'),
  bedtime: t('Bedtime consistency'),
  quality: t('Quality'),
};

type Night = NonNullable<WellnessDay['values']['sleep']>;

const HALF_DAY = 12 * 60;
const DAY = 24 * 60;

/** "Asleep at 23:24, 20 min after your usual 23:04". */
export function bedtimeLine(details: SleepDetails): string {
  const { bedtime, usualBedtime: usual, logged } = details;
  const said = {
    from: logged ? 'bed' : 'sleep',
    time: clockText(bedtime ?? 0),
    usual: clockText(usual ?? 0),
  };
  if (usual == null || bedtime == null)
    return t(
      '{from, select, bed{In bed} other{Asleep}} at {time}. A usual bedtime needs 3 nights in a week',
      said,
    );
  const after = (((bedtime - usual) % DAY) + DAY) % DAY;
  if (after === 0)
    return t('{from, select, bed{In bed} other{Asleep}} at {time}, your usual {usual}', said);
  return after < HALF_DAY
    ? t(
        '{from, select, bed{In bed} other{Asleep}} at {time}, {minutes} min after your usual {usual}',
        { ...said, minutes: after },
      )
    : t(
        '{from, select, bed{In bed} other{Asleep}} at {time}, {minutes} min before your usual {usual}',
        { ...said, minutes: DAY - after },
      );
}

const awakenings = (count: number): string =>
  count === 0
    ? t('No awakenings')
    : t('{count, plural, one{{count} awakening} other{{count} awakenings}}', { count });

/** How far the heart rate fell asleep, from the two stored rates. */
function dipLine({ dayHr, nightHr }: WellnessDay['values']): string {
  if (!dayHr || nightHr == null) return '';
  const percent = Math.round((100 * (dayHr - nightHr)) / dayHr);
  return t('{percent} %: {dayHr} bpm by day, {nightHr} at night', {
    percent,
    dayHr: Math.round(dayHr),
    nightHr: Math.round(nightHr),
  });
}

function efficiencyLine({ asleepMinutes: asleep, inBedMinutes: inBed }: Night): string {
  if (asleep === undefined || !inBed) return '';
  return t('{percent} % of your time in bed', { percent: Math.round((100 * asleep) / inBed) });
}

const stageLine = (minutes: number | undefined, target: number | null | undefined) =>
  t('{time} of {target}', {
    time: durationText(minutes ?? 0),
    target: durationText(target ?? 0),
  });

/** What each contributor was measured as. */
const VALUES: Record<string, (details: SleepDetails, day: WellnessDay, night: Night) => string> = {
  timeAsleep: ({ asleep, needed, logged }) => {
    const times = { time: durationText(asleep ?? 0), needed: durationText(needed ?? 0) };
    return logged
      ? t('{time} in bed of {needed} needed', times)
      : t('{time} of {needed} needed', times);
  },
  efficiency: (_, __, night) => efficiencyLine(night),
  continuity: (_, __, { awakenings: count }) => (count === undefined ? '' : awakenings(count)),
  deep: ({ deepTarget }, _, { deepMinutes }) => stageLine(deepMinutes, deepTarget),
  rem: ({ remTarget }, _, { remMinutes }) => stageLine(remMinutes, remTarget),
  heartRateDip: (_, { values }) => dipLine(values),
  quality: (_, { check_in: answers }) =>
    t('You said {answer} of 5', { answer: answers?.sleepQuality ?? 0 }),
  bedtime: (details) => bedtimeLine(details),
};

export function sleepParts(details: SleepDetails, day: WellnessDay): PartRow[] {
  return (details.parts ?? []).map((part) => ({
    key: part.part,
    name:
      details.logged && part.part === 'bedtime' ? t('Bedtime') : (NAMES[part.part] ?? part.part),
    weight: `${formatNumber(part.weight)}%`,
    value: VALUES[part.part]?.(details, day, day.values.sleep ?? {}) ?? '',
    points: part.points,
    adds: (part.points * part.weight) / 100,
  }));
}

/** The shares written out: "17.7 + 13.9 + …". */
export const sleepSum = (details: SleepDetails): string =>
  (details.parts ?? [])
    .map((part) => fixed((part.points * part.weight) / 100, details.logged ? 2 : 1))
    .join(' + ');

const MISSING: Record<string, string> = {
  noStages: t('No stages were recorded for this night, so deep and REM sleep are left out.'),
  noDayHeartRate: t('Without your heart rate of the day before, the heart rate dip is left out.'),
  fewNights: t('Bedtime consistency starts once 3 of the last 7 nights are in.'),
};

/** Why parts of a measured night were left out; `null` when it has them all. */
export function missingParts(details: SleepDetails): string | null {
  const reasons = new Set((details.missing ?? []).map(({ why }) => why));
  if (reasons.size === 0) return null;
  const said = Object.entries(MISSING).flatMap(([why, text]) => (reasons.has(why) ? [text] : []));
  return [...said, t('The other parts count for more.')].join(' ');
}

/** "1 h 40 min short over the last 7 nights". */
export function bankLine(bank: number): string {
  if (bank === 0) return t('Even over the last 7 nights');
  const duration = durationText(Math.abs(bank));
  return bank < 0
    ? t('{duration} short over the last 7 nights', { duration })
    : t('{duration} ahead over the last 7 nights', { duration });
}

export interface BankNight {
  day: string;
  /** Minutes against the goal; null for a night without data. */
  minutes: number | null;
  /** "+12", "−35", "±0", "–". */
  text: string;
  /** The bar's height as a share of the largest one, 0 to 1. */
  share: number;
  /** How plainly it is drawn: the less a night counts, the fainter. */
  opacity: number;
}

/** A night this far off the goal, or further, fills the height. */
const LEAST_FULL = 30;

/** Minutes against the goal: "+12", "−35", "±0". */
const against = (minutes: number): string =>
  minutes === 0 ? '±0' : `${minutes > 0 ? '+' : '\u2212'}${Math.abs(minutes)}`;

/** The nights the bank of `day` is made of, oldest first; none from an app that does not say them. */
export function bankNightsOf({ bankNights }: SleepDetails, day: string): BankNight[] {
  const nights = (bankNights ?? []).map(({ minutes, weight }) => ({
    minutes: minutes == null ? null : Math.round(minutes),
    weight,
  }));
  const most = Math.max(LEAST_FULL, ...nights.map(({ minutes }) => Math.abs(minutes ?? 0)));
  return nights
    .map(({ minutes, weight }, back) => ({
      day: addDays(day, -back),
      minutes,
      text: minutes === null ? '–' : against(minutes),
      share: Math.abs(minutes ?? 0) / most,
      opacity: 0.35 + 0.65 * Math.min(1, Math.max(0, weight)),
    }))
    .reverse();
}

/** "Bank 1 h 40 min short", in a line of facts. */
export function bankFact(bank: number): string {
  if (bank === 0) return t('Bank even');
  const duration = durationText(Math.abs(bank));
  return bank < 0
    ? t('Bank {duration} short', { duration })
    : t('Bank {duration} ahead', { duration });
}

export interface NeedRow {
  key: string;
  name: string;
  note?: string | undefined;
  value: string;
}

/** What the sleep needed for the night after is made of. */
export function neededRows({ tonight }: SleepDetails): NeedRow[] {
  return [
    { key: 'goal', name: t('Your goal'), value: durationText(tonight.goal) },
    {
      key: 'training',
      name: t("For the day's training"),
      note: pointsText(tonight.trainingPoints),
      value: `+ ${durationText(tonight.training)}`,
    },
    {
      key: 'payback',
      name: t('Paying back debt'),
      note:
        tonight.debt > 0
          ? t('a quarter of {debt}', { debt: durationText(tonight.debt) })
          : undefined,
      value: `+ ${durationText(tonight.payback)}`,
    },
  ];
}

/** "23:14 – 06:11 · Apple Watch": the span of the night and who recorded it. */
export function nightSpan(day: WellnessDay): string | null {
  const night = day.values.sleep;
  if (night?.start && night.end) {
    return [`${formatTime(night.start)} – ${formatTime(night.end)}`, night.source]
      .filter(Boolean)
      .join(' · ');
  }
  const { bedtime, wakeTime } = day.check_in ?? {};
  return bedtime && wakeTime
    ? t('{bedtime} – {wakeTime} · Logged by you', { bedtime, wakeTime })
    : null;
}
