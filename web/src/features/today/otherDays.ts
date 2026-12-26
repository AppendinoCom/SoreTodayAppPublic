import type { RunDays } from '../../api/types';
import type { StartRequest } from '../../live/start/startRequest';
import { isWaiting } from '../../programs/runWaits';
import { t, tc } from '../../text/text';

/** A day of the program's week that could be trained instead of the one up next. */
export interface OtherDay {
  id: string;
  title: string;
  /** Where it stands: "done", "skipped", "planned". */
  state: string;
  /** Null for a day behind the lifter. */
  start: StartRequest | null;
}

type Day = RunDays['weeks'][number]['days'][number];

const STATE: Record<Day['status'], string> = {
  ...{ rest: tc('day', 'rest'), planned: t('planned'), up_next: t('up next') },
  ...{ in_progress: t('in progress'), done: t('done'), skipped: t('skipped') },
};

/**
 * The training days of the week the program is in, but for the one Home leads with: `leading` is
 * its name, null once the day's training is done and any of them may be next.
 */
export function otherDaysOf(run: RunDays, leading: string | null): OtherDay[] {
  const { next } = run;
  const week = run.weeks.find(({ week_number: number }) => number === next?.week_number);
  if (!week || isWaiting(run)) return [];
  const isLeading = (day: Day) =>
    leading !== null && day.day_id === next?.day_id && (day.day_name ?? day.day_id) === leading;
  return week.days
    .filter((day) => day.status !== 'rest' && !isLeading(day))
    .map((day) => ({
      id: day.day_id,
      title: day.day_name ?? day.day_id,
      state: STATE[day.status],
      start:
        day.status === 'done'
          ? null
          : {
              from: 'day',
              programId: run.program_id,
              week: day.week_number,
              dayId: day.day_id,
            },
    }));
}
