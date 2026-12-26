import type { ExerciseProgress, ExerciseRow, StatsPeriod } from '../../../api/types';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { Change, Figures, growthTone, type Figure } from '../../../stats/Figures';
import { isComparable } from '../../../stats/period';
import { useUnits } from '../../../stats/useStats';
import {
  amountChange,
  distanceText,
  hoursText,
  paceText,
  percentChange,
  type Units,
} from '../../../stats/words';
import { topSetText } from '../exerciseView';
import { t } from '../../../text/text';

function sessionsDetail({ sessions, sessions_before: before }: ExerciseRow, period: StatsPeriod) {
  if (before === null) return undefined;
  return isComparable(period)
    ? t('{change} · before {before}', {
        change: amountChange(sessions - before),
        before,
      })
    : t('before {before}', { before });
}

function cardioFigures(row: ExerciseRow, units: Units): Figure[] {
  return [
    { key: 'time', label: t('Time'), value: hoursText(row.seconds) },
    ...(row.meters > 0
      ? [
          {
            key: 'distance',
            label: t('Distance'),
            value: distanceText(row.meters, units.distance, 1),
          },
        ]
      : []),
    ...(row.pace !== null
      ? [{ key: 'pace', label: t('Best pace'), value: paceText(row.pace, units.distance) }]
      : []),
  ];
}

function liftFigures(row: ExerciseRow, units: Units): Figure[] {
  const top = topSetText(row, units);
  return [
    ...(top === null ? [] : [{ key: 'top', label: t('Best set'), value: top }]),
    ...(row.one_rep_max === null
      ? []
      : [
          {
            key: 'max',
            label: t('Est. 1RM'),
            value: formatWeightOf(row.one_rep_max, units.weight),
            detail:
              row.change === null ? undefined : (
                <Change tone={growthTone(row.change)}>
                  {t('{change} over the period', {
                    change: percentChange(row.change),
                  })}
                </Change>
              ),
          },
        ]),
    { key: 'sets', label: t('Sets'), value: row.sets },
    ...(row.volume > 0
      ? [
          {
            key: 'volume',
            label: t('Volume'),
            value: formatWeightOf(row.volume, units.weight, 0),
          },
        ]
      : []),
  ];
}

/** The exercise over the period in a few numbers. */
export function ExerciseFigures({ data }: { data: ExerciseProgress }) {
  const units = useUnits();
  const { summary, period } = data;
  if (summary === null) return null;
  if (summary.sessions === 0)
    return (
      <p className="text-sm text-mu">
        {t(
          '{count, plural, one{Not trained in this period. {count} session before it is in the history below.} other{Not trained in this period. {count} sessions before it are in the history below.}}',
          { count: summary.sessions_ever },
        )}
      </p>
    );
  return (
    <Figures
      items={[
        {
          key: 'sessions',
          label: t('Sessions'),
          value: summary.sessions,
          detail: sessionsDetail(summary, period),
        },
        ...(summary.is_cardio ? cardioFigures(summary, units) : liftFigures(summary, units)),
      ]}
    />
  );
}
