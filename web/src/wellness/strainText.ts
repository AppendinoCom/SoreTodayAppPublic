import type { LoadDetails, StrainDetails, Workout } from '../api/types';
import { formatNumber } from '../lib/format';
import type { StatusTone } from '../ui/Status';
import { fixed } from './words';
import { locale, t, tc } from '../text/text';

/** What the app's Strain and load page says (strain_load_screen.dart, load_sessions_card.dart). */

/** The range the day's Readiness sets for Strain; `null` without a Readiness. */
export function targetLine({ target }: StrainDetails, isToday: boolean): string | null {
  if (target?.high == null) return null;
  const [low, high] = [Math.round(target.low ?? 0), Math.round(target.high)];
  if (low <= 0)
    return isToday
      ? t("Today's range up to {high}", { high })
      : t("The day's range up to {high}", { high });
  return isToday
    ? t("Today's range {low}–{high}", { low, high })
    : t("The day's range {low}–{high}", { low, high });
}

/** Where today's plan would bring Strain; `isAbove` when that is over the range. */
export function planLine(strain: StrainDetails): { text: string; isAbove: boolean } | null {
  const { planned, target } = strain;
  if (planned == null) return null;
  if (target?.high == null)
    return { text: t("Today's plan: about {planned}", { planned }), isAbove: false };
  if (planned > target.high)
    return { text: t("Plan: about {planned} · above today's range", { planned }), isAbove: true };
  const text =
    planned < (target.low ?? 0)
      ? t('Plan: about {planned} · under range', { planned })
      : t('Plan: about {planned} · in range', { planned });
  return { text, isAbove: false };
}

export const scaleLine = ({ usualDay, usualDayReads }: StrainDetails): string =>
  usualDay == null || usualDayReads == null
    ? t(
        'Until there are 6 training days in 6 weeks, Strain uses a scale of 75: a day of 75 points reads as 63.',
      )
    : t(
        '{points, plural, one{Your usual training day is {points} point, so a day like it reads as {strain}.} other{Your usual training day is {points} points, so a day like it reads as {strain}.}}',
        { points: Math.round(usualDay), strain: usualDayReads },
      );

type Session = NonNullable<StrainDetails['sessions']>[number];
type Cardio = NonNullable<Session['cardio']>[number];

/** Load points of a minute in each heart-rate zone (cardio_intensity.dart), written out in a row. */
export const ZONE_WEIGHTS = [0.4, 0.6, 1, 1.6, 2.2];

/** Load points of a set. */
const HARD_SET = 3;
const EASY_SET = 1.5;

const weightText = (weight: number) =>
  new Intl.NumberFormat(locale(), { minimumFractionDigits: 1, maximumFractionDigits: 2 }).format(
    weight,
  );

function cardioDetail({ zones, minutes, weight }: Cardio): string {
  if (!zones)
    return t('{minutes} min × {weight}', {
      minutes: Math.round(minutes),
      weight: weightText(weight ?? 1),
    });
  return zones
    .flatMap((spent, zone) =>
      Math.round(spent) > 0
        ? [
            t('{minutes} min in zone {zone} × {weight}', {
              minutes: Math.round(spent),
              zone: zone + 1,
              weight: weightText(ZONE_WEIGHTS[zone] ?? 1),
            }),
          ]
        : [],
    )
    .join(' · ');
}

function liftingDetail({ hardSets, easySets }: Session): string {
  return [
    hardSets &&
      t('{count, plural, one{{count} hard set × {points}} other{{count} hard sets × {points}}}', {
        count: hardSets,
        points: formatNumber(HARD_SET),
      }),
    easySets &&
      t('{count, plural, one{{count} easy set × {points}} other{{count} easy sets × {points}}}', {
        count: easySets,
        points: formatNumber(EASY_SET),
      }),
  ]
    .filter(Boolean)
    .join(' · ');
}

export interface SessionRow {
  key: string;
  kind: 'lifting' | 'cardio';
  title: string;
  /** The workout it is a part of; absent when the log no longer has it. */
  workout?: Workout | undefined;
  detail: string;
  points: number;
}

/** A row for the sets of each workout and one for each of its cardio, with their load points. */
export function sessionRows(
  strain: StrainDetails,
  workouts: readonly Workout[],
  names: { workout: (workout: Workout) => string; exercise: (id: string) => string },
): SessionRow[] {
  return (strain.sessions ?? []).flatMap((session): SessionRow[] => {
    const workout = workouts.find(({ id }) => id === session.workout);
    const lifting: SessionRow[] = session.lifting
      ? [
          {
            key: `${session.workout}:sets`,
            kind: 'lifting',
            title: workout ? names.workout(workout) : t('Workout'),
            workout,
            detail: liftingDetail(session),
            points: session.lifting,
          },
        ]
      : [];
    const cardio = (session.cardio ?? []).map((part, index) => ({
      key: `${session.workout}:${index}`,
      kind: 'cardio' as const,
      title: names.exercise(part.exercise),
      workout,
      detail: cardioDetail(part),
      points: part.points,
    }));
    return [...lifting, ...cardio];
  });
}

/** Finished workouts of the day the phone has not counted into Strain yet. */
export const uncounted = (
  strain: StrainDetails | null | undefined,
  workouts: readonly Workout[],
): Workout[] => {
  const counted = new Set((strain?.sessions ?? []).map(({ workout }) => workout));
  return workouts.filter(({ id, completed_at: done }) => done !== null && !counted.has(id));
};

interface LoadWord {
  name: string;
  tone: StatusTone;
  line: string;
  notRecovering?: string;
}

const LOAD: Record<string, LoadWord> = {
  calibrating: {
    name: t('Calibrating'),
    tone: 'quiet',
    line: t('Learning your usual week: it takes 4 weeks and 8 training days.'),
  },
  below: { name: t('Below usual'), tone: 'quiet', line: t('Less than your usual week.') },
  steady: { name: tc('load', 'Steady'), tone: 'ok', line: t('Holding your level.') },
  building: {
    name: t('Building'),
    tone: 'ok',
    line: t('A little more than usual: where progress comes from.'),
  },
  pushing: {
    name: t('Pushing'),
    tone: 'warn',
    line: t('A big week; watch your sleep and Readiness.'),
    notRecovering: t('A big week, and you are not recovering well.'),
  },
  overreaching: {
    name: t('Overreaching'),
    tone: 'bad',
    line: t('Far above your usual week.'),
    notRecovering: t('Far above your usual week, and you are not recovering well.'),
  },
};

/** The status of the week as a word and the line that says what it means. */
export function loadWords(load: LoadDetails): Omit<LoadWord, 'notRecovering'> {
  const word = LOAD[load.status];
  if (!word) return { name: load.status, tone: 'quiet', line: '' };
  const line = load.notRecovering ? (word.notRecovering ?? word.line) : word.line;
  return { name: word.name, tone: word.tone, line };
}

/** What follows the points of the week: "points in 7 days · ×1.08 your usual week". */
export const loadRest = ({ ratio, lifting, cardio }: LoadDetails): string => {
  const points = t('{count, plural, one{point in 7 days} other{points in 7 days}}', {
    count: Math.round(lifting + cardio),
  });
  return ratio == null
    ? points
    : `${points} · ${t('×{ratio} your usual week', { ratio: fixed(ratio, 2) })}`;
};
