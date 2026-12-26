import type { PlanCheck, PlanCheckWeek, PlanFinding } from '../api/types';
import { GOAL_LABEL } from '../cardio/settings';
import { formatNumber } from '../lib/format';
import type { StatusTone } from '../ui/Status';
import { planText } from '../text/planTexts';
import { t } from '../text/text';

/** The words of the plan check the web adds to those of the server, as in the app. */

export type CheckStatus = PlanFinding['status'];

export const STATUS_WORD: Record<CheckStatus, { word: string; tone: StatusTone }> = {
  holding_back: { word: t('Holding you back'), tone: 'bad' },
  worth_a_look: { word: t('Worth a look'), tone: 'warn' },
  on_target: { word: t('On target'), tone: 'ok' },
};

const COUNTED: Record<CheckStatus, (count: number) => string> = {
  holding_back: (count) => t('{count} holding you back', { count }),
  worth_a_look: (count) => t('{count} worth a look', { count }),
  on_target: (count) => t('{count} on target', { count }),
};

const LEVEL_LABEL: Record<PlanCheck['checked_for']['level'], string> = {
  beginner: t('Beginner'),
  intermediate: t('Intermediate'),
  advanced: t('Advanced'),
};

/** `Checked for Build muscle · Intermediate`. */
export const checkedForText = ({ goal, level }: PlanCheck['checked_for']): string =>
  t('Checked for {goal} · {level}', {
    goal: GOAL_LABEL[goal],
    level: LEVEL_LABEL[level],
  });

/** `1 holding you back`, worst first; what there is none of is left out. */
export function countWords(
  counts: PlanCheck['counts'],
): { status: CheckStatus; text: string; tone: StatusTone }[] {
  return (['holding_back', 'worth_a_look', 'on_target'] as const)
    .filter((status) => counts[status] > 0)
    .map((status) => ({
      ...{ status, tone: STATUS_WORD[status].tone },
      text: COUNTED[status](counts[status]),
    }));
}

export const setsText = (sets: number): string =>
  t('{sets, plural, one{{number} set} other{{number} sets}}', { number: formatNumber(sets), sets });

export const minutesText = (minutes: number): string =>
  t('{minutes} min', { minutes: formatNumber(minutes, 0) });

const WEEKDAYS = [t('Mon'), t('Tue'), t('Wed'), t('Thu'), t('Fri'), t('Sat'), t('Sun')];

type Kind = PlanCheck['subject']['kind'];
type Day = PlanCheckWeek['days'][number];

/** `Mon`; null for a program's day, which has no weekday. */
export const weekdayOf = (kind: Kind, day: Day): string | null =>
  kind === 'week' ? (WEEKDAYS[day.position % 7] ?? null) : null;

/** The days over the muscles: weekdays of a week of routines, the names or numbers of a program. */
export function dayLabels(kind: Kind, days: readonly Day[], hasRoom: boolean): string[] {
  if (kind === 'week') return days.map((day) => weekdayOf(kind, day) ?? '');
  return days.map((day, index) => (hasRoom ? planText(day.name) : String(index + 1)));
}
