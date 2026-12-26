import type { MuscleRow } from '../api/types';
import { formatNumber } from '../lib/format';
import { liftLine } from '../stats/lifts';
import type { Units } from '../stats/words';
import { t } from '../text/text';

type Progress = NonNullable<MuscleRow['progress']>;

/** Why there is nothing to compare. */
const NOTHING: Record<NonNullable<Progress['no_trend_reason']>, string> = {
  notTrainedRecently: t('Not trained in the last 4 weeks'),
  tooFewSessions: t('Too few sessions of the same exercise to compare'),
  noLoads: t('No weights logged to compare'),
};

const namesOf = (lifts: Progress['lifts'], direction: 'up' | 'down') =>
  lifts
    .filter((lift) => lift.direction === direction)
    .map((lift) => lift.exercise_name ?? lift.exercise_id)
    .join(', ');

/** Strength that held: some lifts up and some down, or the same numbers on fewer sets. */
function heldBy({ lifts, ...sets }: Progress): string {
  const [up, down] = [namesOf(lifts, 'up'), namesOf(lifts, 'down')];
  if (up && down) return t('{up} up, {down} down', { up, down });
  const [before, after] = [sets.earlier_sets_per_week, sets.recent_sets_per_week];
  return t('Strength held on fewer sets ({before} → {after} a week)', {
    before: formatNumber(before),
    after: formatNumber(after),
  });
}

/** Why the lifts of a muscle stand where they do, in one line, as the app has it (`muscleReason`). */
export function strengthReason(progress: MuscleRow['progress'], units: Units): string | undefined {
  if (progress === null) return undefined;
  const { status, lifts } = progress;
  if (status === 'notEnoughData') return NOTHING[progress.no_trend_reason ?? 'tooFewSessions'];
  if (status === 'holding') return heldBy(progress);
  if (status === 'stagnating')
    return t(
      '{count, plural, one{Same numbers on {sets} set a week} other{Same numbers on {sets} sets a week}}',
      {
        count: progress.recent_sets_per_week,
        sets: formatNumber(progress.recent_sets_per_week),
      },
    );
  const lift = status === 'progressing' ? lifts[0] : lifts.at(-1);
  return lift && liftLine(lift, units);
}
