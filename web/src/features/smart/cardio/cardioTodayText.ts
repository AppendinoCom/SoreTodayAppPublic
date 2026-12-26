import { activityName } from '../../../cardio/activityName';
import type { CardioToday, SuggestedCardio } from '../../../api/types';
import { TYPE_LABEL } from '../../../cardio/labels';
import type { CardioActivity, CardioCatalogue } from '../../../cardio/types';
import { formatMinutes } from '../../../lib/format';
import { amountText, partLabel } from '../../../live/cardio/guideText';
import type { GuidePart } from '../../../live/cardio/partClock';
import type { DistanceUnit } from '../../../prefs/appPrefs';
import { dayWord, doneNames } from '../smartText';
import { asStart, inSentence, t } from '../../../text/text';

/** The words of today's cardio, the app's own (app/lib/l10n/app_en.arb). */

const REASON: Record<SuggestedCardio['reason'], string> = {
  hardDue: t('A hard session is due this week.'),
  easyDue: t('Easy aerobic work builds your base.'),
  afterLifting: t("A short easy block after today's lifting: no warm-up, straight into zone 2."),
  legsTired: t('Your legs are still tired from lifting, so today is easy and spares them.'),
  afterHardDay: t('Yesterday was hard, so today is easy.'),
  weekDone: t("This week's cardio is done. This one is extra."),
  runWalkStep: t('The next step of your run/walk plan.'),
  easyAfterToday: t('Easy, after a hard or long session earlier today.'),
  easyForReadiness: t('Easy, because Readiness is low today.'),
  beforeKey: t('An activity that matters is coming up, so today is easy and spares your legs.'),
  planned: t("It's in your plan for today."),
};
export const reasonText = ({ reason }: SuggestedCardio): string => REASON[reason];

/** Whether cardio is still needed today and why. */
export function cardioAdviceText(
  { advice, today }: Pick<CardioToday, 'advice' | 'today'>,
  catalogue: CardioCatalogue | undefined,
): string {
  const when = dayWord(advice.day, today);
  const done = (kind: 'lifting' | 'cardio') =>
    doneNames(
      advice.done_today.filter((each) => each.kind === kind),
      catalogue,
    );
  switch (advice.reason) {
    case 'inProgress':
      return t('A workout is in progress. Finish it before you start another one.');
    case 'nothingYet':
      return t('For today: no cardio yet today.');
    case 'plannedToday':
      return t("For today: it's on today's plan.");
    case 'weekNeedsToday':
      return t("For today: this week's cardio won't fit into the days left otherwise.");
    case 'afterLifting':
      return t('Your easy block after lifting is still to do.');
    case 'trainedToday': {
      const workouts = done('lifting');
      return workouts
        ? t('For {when}: you trained {workouts} today and no cardio is planned for today.', {
            when,
            workouts,
          })
        : t('For {when}: you trained today and no cardio is planned for today.', { when });
    }
    case 'doneToday':
      return t("For {when}: today's {activities} already covers today's cardio.", {
        when,
        activities: done('cardio') || inSentence(t('Cardio')),
      });
  }
}

/** Where the paces of a session come from; null for one that goes by effort alone. */
export function pacesText({ paces, activity, parts }: SuggestedCardio): string | null {
  if (paces !== null && parts.every(({ pace }) => pace === null)) return null;
  if (paces === 'own') return t('Paces from your recent results');
  if (paces === null) return t('Go by effort: log a session with a distance to get paces');
  return activity === 'swim'
    ? t('Beginner paces until you log a swim')
    : t('Beginner paces until you log a run');
}

/** `Intervals · Run outside`: what a session is called here and as a workout. */
export const sessionName = (
  { type }: Pick<SuggestedCardio, 'type'>,
  activity: Pick<CardioActivity, 'id' | 'name'>,
): string => `${TYPE_LABEL[type]} · ${activityName(activity)}`;

/** `35 min`, `20 min · Optional`, `Friday · 30 min` for the session of another day. */
export const lengthText = (session: SuggestedCardio, today: string): string =>
  [
    session.day !== today && asStart(dayWord(session.day, today)),
    formatMinutes(session.minutes),
    session.is_optional && t('Optional'),
  ]
    .filter(Boolean)
    .join(' · ');

/** What a block of a session asks for: its work and its rest each in a line of their own. */
export interface PartRow {
  key: string;
  kind: GuidePart['kind'];
  label: string;
  /** `10:00`, `6 × 400 m`. */
  amount: string;
  part: GuidePart;
}

export function partRows(
  { parts, run_walk: isRunWalk }: Pick<SuggestedCardio, 'parts' | 'run_walk'>,
  unit: DistanceUnit,
): PartRow[] {
  const rows = new Map<string, { part: GuidePart; count: number }>();
  for (const part of parts) {
    const key = `${part.block.at}-${part.kind}`;
    const row = rows.get(key);
    if (row) row.count += 1;
    else rows.set(key, { part, count: 1 });
  }
  return [...rows].map(([key, { part, count }]) => ({
    ...{ key, part, kind: part.kind, label: partLabel(part.kind, isRunWalk) },
    amount: `${count > 1 ? `${count} × ` : ''}${amountText(part, unit)}`,
  }));
}
