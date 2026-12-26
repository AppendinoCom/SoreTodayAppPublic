import type { WeekPlan, WeekPlanDay, WeekPlanItem, WeekPlanTotals } from '../../api/types';
import type { CardioMinutes } from '../../cardio/CardioWeek';
import { t } from '../../text/text';

/** The words of the week planner, the app's own (`app/lib/l10n/app_en.arb`, `wp…`). */

const REASON: Record<string, string> = {
  programSchedule: t('Your program trains on this day.'),
  programNext: t('Next day of your program, spaced from the last one.'),
  routinePlan: t('Your week plan has this routine on this day.'),
  splitRotation: t('Next day of your split, away from the same muscles.'),
  easyWeek: t('An easy week of your program: keep it light.'),
  zone2Base: t('Easy zone 2 builds the base your goal needs.'),
  zone2Support: t('Short and easy: helps recovery without taking from your lifting.'),
  hardSession: t('Your hard session, kept away from leg days.'),
  longSession: t("The week's long easy session, on a day without lifting."),
  afterLifting: t('An easy cool-down after lifting: you are already warm, so no warm-up.'),
  restAfterHard: t('Rest after a hard day.'),
  restBeforeHard: t('Rest so you are fresh for tomorrow.'),
  restDay: t('Rest: recovery is part of training.'),
  added: t('You added this.'),
  yourPlan: t('Your plan. The rest of the week is planned around it.'),
};

/** Whether the planner has a part in the week: it offers one, or its plan was accepted. */
export const isPlanned = (week: WeekPlan): boolean => week.is_accepted || isOffered(week);

/** Whether the week shows a proposal not kept yet. */
export const isOffered = (week: WeekPlan): boolean =>
  week.days.some(({ items }) => items.some((item) => item.is_proposed));

/** Why an item is where it is; a plan of the lifter's own has none where nothing is planned around it. */
export function reasonOf(item: WeekPlanItem, week: WeekPlan): string | null {
  const reason = REASON[item.document.reason ?? ''] ?? null;
  return item.is_own && !isPlanned(week) ? null : reason;
}

/** `10 min more, for cardio missed this week.`: what the item took over since the week was accepted. */
export const addedText = ({ added_minutes }: WeekPlanItem): string | null =>
  added_minutes > 0
    ? t('{minutes} min more, for cardio missed this week.', { minutes: added_minutes })
    : null;

const liftedText = (sets: number): string =>
  sets > 0
    ? t('lifting ({sets, plural, one{{sets} set} other{{sets} sets}})', { sets })
    : t('lifting');

/** `You trained: lifting (14 sets), 20 min cardio`. */
export function didText({ did }: WeekPlanDay): string | null {
  if (did === null) return null;
  const parts = [
    did.lifting && liftedText(did.work_sets),
    did.cardio_minutes > 0 && t('{minutes} min cardio', { minutes: did.cardio_minutes }),
  ].filter(Boolean);
  return parts.length === 0 ? null : t('You trained: {what}', { what: parts.join(', ') });
}

/** `Legs recovering · Upper body fresh`: how the body will be on the morning of a day ahead. */
export const forecastText = ({ forecast }: WeekPlanDay): string | null =>
  forecast &&
  t(
    'Legs {legs, select, fresh{fresh} recovering{recovering} other{tired}} · Upper body {upper, select, fresh{fresh} recovering{recovering} other{tired}}',
    { legs: forecast.legs, upper: forecast.upper },
  );

function liftingDaysText({ lifting_days: all, lifting_days_done: done }: WeekPlanTotals): string {
  if (all === 0) return t('None planned');
  return done === all
    ? t('{days, plural, one{{days} day} other{{days} days}} done', { days: done })
    : t('{done} of {all, plural, other{{all} days}}', { done, all });
}

/** `2 of 4 days · 38 working sets`. */
export const liftingText = (totals: WeekPlanTotals): string =>
  [
    liftingDaysText(totals),
    totals.work_sets > 0 &&
      t('{count, plural, one{{count} working set} other{{count} working sets}}', {
        count: totals.work_sets,
      }),
  ]
    .filter(Boolean)
    .join(' · ');

/** The time in the zones a watch recorded, else what is planned in zone 2; null for neither. */
export function zonesText(totals: WeekPlanTotals): string | null {
  const { zone_minutes_done: zones, zone2_minutes_planned: planned } = totals;
  if (zones !== null)
    return t('{zones} min', {
      zones: zones.map((minutes, index) => `Z${index + 1} ${minutes}`).join(' · '),
    });
  return planned > 0 ? t('{minutes} min of zone 2 planned', { minutes: planned }) : null;
}

export const cardioMinutesOf = (totals: WeekPlanTotals): CardioMinutes => ({
  done_minutes: totals.cardio_minutes_done,
  planned_minutes: totals.cardio_minutes_ahead,
  left_minutes: totals.cardio_minutes_left,
  target_minutes: totals.cardio_minutes_target,
});
