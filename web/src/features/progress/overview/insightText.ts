import { muscleWord } from '../../../catalog/shownWords';
import type { TrainingInsight } from '../../../api/types';
import { formatDay, formatNumber } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { trendText } from '../../../stats/lifts';
import {
  percentChange,
  recordPhrase,
  recordValue,
  shareChange,
  type Units,
} from '../../../stats/words';
import { dayOf } from '../../../stats/moment';
import { inSentence, t } from '../../../text/text';
import { countOfDays, countOfRecords, countOfWeeks } from '../../../text/counts';

/** What stands out, as a number, a sentence and the page that shows it. */
export interface InsightLine {
  key: string;
  figure: string;
  text: string;
  to: string;
}

const day = (iso: string) => formatDay(dayOf(iso));
const exercisePath = (id: string) => `/progress/exercises/${encodeURIComponent(id)}`;
const musclePath = (muscle: string) => `/progress/muscles/${encodeURIComponent(muscle)}`;

type Of<K extends TrainingInsight['kind']> = Extract<TrainingInsight, { kind: K }>;

function liftLine(
  { kind, trend }: Of<'biggest_gain'> | Of<'biggest_loss'>,
  units: Units,
): InsightLine {
  const name = trend.exercise_name ?? trend.exercise_id;
  const values = { exercise: name, sets: trendText(trend, units) };
  return {
    key: kind,
    figure: percentChange(trend.change),
    text:
      kind === 'biggest_gain'
        ? t('{exercise} improved the most: {sets}', values)
        : t('{exercise} fell the most: {sets}', values),
    to: exercisePath(trend.exercise_id),
  };
}

function recordsLine({ records, exercises, top }: Of<'new_records'>, units: Units): InsightLine {
  const name = top.exercise_name ?? top.exercise_id;
  const best = `${recordPhrase(top.kind)} ${recordValue(top.kind, top.value, units)}`;
  return {
    key: 'new_records',
    figure: countOfRecords(records),
    text: t(
      'On {count, plural, one{{count} exercise} other{{count} exercises}}. The biggest: {exercise}, {record}, before {before}',
      {
        count: exercises,
        exercise: name,
        record: best,
        before: recordValue(top.kind, top.previous, units),
      },
    ),
    to: '/progress/records',
  };
}

/** A lift that has stood still. */
function stalledLine(
  insight: Extract<TrainingInsight, { kind: 'stalled' }>,
  units: Units,
): InsightLine {
  return {
    key: `stalled:${insight.exercise_id}`,
    figure: countOfWeeks(insight.weeks),
    text: t(
      '{exercise} has not beaten its best estimated 1RM of {weight} in {count, plural, one{{count} session} other{{count} sessions}} since {day}',
      {
        exercise: insight.exercise_name ?? insight.exercise_id,
        weight: formatWeightOf(insight.best, units.weight),
        count: insight.sessions_since,
        day: day(insight.since),
      },
    ),
    to: exercisePath(insight.exercise_id),
  };
}

/** A muscle that gets fewer sets than before. */
function dropLine(insight: Extract<TrainingInsight, { kind: 'muscle_drop' }>): InsightLine {
  return {
    key: `drop:${insight.muscle}`,
    figure: percentChange(shareChange(insight.sets_per_week, insight.before) ?? 0),
    text: t(
      '{muscle} got {count, plural, one{{sets} set} other{{sets} sets}} a week, down from {before}',
      {
        muscle: muscleWord(insight.muscle),
        count: insight.sets_per_week,
        sets: formatNumber(insight.sets_per_week),
        before: formatNumber(insight.before),
      },
    ),
    to: musclePath(insight.muscle),
  };
}

/** The line of one insight. Every number in it comes from the API. */
export function insightLine(insight: TrainingInsight, units: Units): InsightLine {
  switch (insight.kind) {
    case 'biggest_gain':
    case 'biggest_loss':
      return liftLine(insight, units);
    case 'stalled':
      return stalledLine(insight, units);
    case 'new_records':
      return recordsLine(insight, units);
    case 'muscle_drop':
      return dropLine(insight);
    case 'muscle_idle':
      return {
        key: `idle:${insight.muscle}`,
        figure: countOfDays(insight.days),
        text: t('No sets for {muscle} since {day}', {
          muscle: inSentence(muscleWord(insight.muscle)),
          day: formatDay(insight.last_trained_on),
        }),
        to: musclePath(insight.muscle),
      };
    case 'longest_run':
      return {
        key: 'longest_run',
        figure: countOfWeeks(insight.weeks),
        text: insight.is_running
          ? t('In a row with a workout, your longest run, and it is still going')
          : t('In a row with a workout, your longest run. It ended with the week of {day}', {
              day: formatDay(insight.ends_with),
            }),
        to: '/progress/activity',
      };
    case 'record_week':
      return {
        key: 'record_week',
        figure: formatWeightOf(insight.volume, units.weight, 0),
        text: t('The week of {day} had your highest volume. The best before it was {weight}', {
          day: formatDay(insight.week_start),
          weight: formatWeightOf(insight.previous, units.weight, 0),
        }),
        to: '/progress/activity',
      };
  }
}
