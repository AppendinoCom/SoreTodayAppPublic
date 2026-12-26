import type { LastTime, Workout } from '../api/types';
import { formatDay, formatMinutes } from '../lib/format';
import { dayOf } from '../stats/moment';
import { isWarmup, setsLine } from '../stats/setText';
import type { Units } from '../stats/words';
import { t } from '../text/text';

/** What the log says about a day of a program, as the app's page of the day does. */

type Logged = Pick<Workout, 'started_at' | 'completed_at' | 'totals' | 'exercises'>;

/** Sets logged in the slot of the plan, warm-ups left out. */
export const loggedIn = (workout: Pick<Logged, 'exercises'>, slotId: string): number =>
  doneIn(workout, slotId).reduce((count, { sets }) => count + sets.length, 0);

/** The working sets of the slot, by the exercise they were done of: another one may have stood in. */
export const doneIn = ({ exercises }: Pick<Logged, 'exercises'>, slotId: string) =>
  exercises
    .filter((row) => row.slot_id === slotId)
    .map(({ exercise_id, sets }) => ({ exercise_id, sets: sets.filter((set) => !isWarmup(set)) }))
    .filter(({ sets }) => sets.length > 0);

/** `Finished Mon, Dec 22` and `14 sets logged · 52 min`: the workout of the day. */
export function workoutOfDay(workout: Logged): { title: string; facts: string } {
  const { completed_at: end, started_at: start, totals } = workout;
  const sets = workout.exercises.flatMap((row) => row.sets).filter((set) => !isWarmup(set)).length;
  const minutes = Math.floor((totals.duration_seconds ?? 0) / 60);
  return {
    title:
      end === null
        ? t('Started {day}', { day: formatDay(dayOf(start)) })
        : t('Finished {day}', { day: formatDay(dayOf(end)) }),
    facts: [
      t('{count, plural, one{{count} set logged} other{{count} sets logged}}', { count: sets }),
      end !== null && minutes >= 5 && formatMinutes(minutes),
    ]
      .filter(Boolean)
      .join(' · '),
  };
}

export interface LastTimeText {
  /** `Last time · Mon, Dec 15 · week 2`. */
  when: string;
  /** `2 × 8 · 60 kg · RIR 2, 60 kg × 7 · RIR 1`. */
  sets: string;
}

/** What was done of an exercise the last time; null when only warm-ups were. */
export function lastTimeText(
  { started_at, week_number: week, sets }: LastTime,
  units: Units,
): LastTimeText | null {
  const done = sets.filter((set) => !isWarmup(set));
  if (done.length === 0) return null;
  return {
    when: [
      t('Last time'),
      formatDay(dayOf(started_at)),
      week !== null && t('week {week}', { week }),
    ]
      .filter(Boolean)
      .join(' · '),
    sets: setsLine(done, units),
  };
}
