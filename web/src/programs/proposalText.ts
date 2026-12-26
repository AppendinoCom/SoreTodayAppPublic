import type { WeekPlanProposal } from '../api/types';
import { OTHER_NAME, plannedActivityOf } from '../cardio/plannedActivity';
import type { CardioCatalogue } from '../cardio/types';
import { formatWeekday, parseDay } from '../lib/format';
import { inSentence, t } from '../text/text';

/** What an activity that matters asks of a day of the program, in the app's words. */

/** `ride`, `rowing machine`, or the lifter's own name for it. */
function whatOf(
  { document }: WeekPlanProposal['activity'],
  catalogue: CardioCatalogue | undefined,
): string {
  if (document.title) return document.title;
  const { type = 'sport', modality } = document.activity ?? {};
  // Outside there is nothing more to say than run or ride; a machine has its name.
  const machine = modality && catalogue && plannedActivityOf(document, catalogue)?.name;
  const kinds: Record<string, string> = OTHER_NAME;
  return inSentence(machine || (kinds[type] ?? type));
}

/** `Your ride is tomorrow.`, `Your ride is on Wednesday.` */
function whenText(what: string, day: string, today: string): string {
  const days = Math.round((parseDay(day).getTime() - parseDay(today).getTime()) / 86_400_000);
  if (days <= 0) return t('Your {what} is today.', { what });
  if (days === 1) return t('Your {what} is tomorrow.', { what });
  if (days <= 6) return t('Your {what} is on {weekday}.', { what, weekday: formatWeekday(day) });
  return t(
    '{days, plural, one{Your {what} is in {days} day.} other{Your {what} is in {days} days.}}',
    { what, days },
  );
}

/** Two days of the program trade places, or one moves to a free day. */
function moveText(day: string, to: string, title: string | null, what: string): string {
  return title === null
    ? t('Move {day} to {to}: keeps 48 hours before your {what} free.', { day, to, what })
    : t('Swap {day} with {other}: keeps 48 hours before your {what} free.', {
        ...{ day, what },
        other: `${to} ${title}`,
      });
}

/** What the day is made lighter by. */
function lighterText({ kind, part, fewer_sets_percent }: WeekPlanProposal, day: string): string {
  if (kind === 'taper')
    return t('Lighter {day} before your race: {percent}% fewer sets, same weights.', {
      day,
      percent: fewer_sets_percent,
    });
  return part === 'legs'
    ? t('Lighter {day}: one set fewer on each leg lift, each stopped a rep further from failure.', {
        day,
      })
    : t(
        'Lighter {day}: one set fewer on each back and shoulder lift, each stopped a rep further from failure.',
        { day },
      );
}

export function proposalText(
  proposal: WeekPlanProposal,
  today: string,
  catalogue: CardioCatalogue | undefined,
): string {
  const { title, activity, with: other } = proposal;
  const day = `${formatWeekday(proposal.day)} ${title}`;
  const what = whatOf(activity, catalogue);
  if (other) return moveText(day, formatWeekday(other.day), other.title, what);
  return `${lighterText(proposal, day)} ${whenText(what, activity.day, today)}`;
}
