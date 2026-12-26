import { Link } from 'react-router-dom';
import { formatDay, formatFixed } from '../../../lib/format';
import { displayedWeight, formatWeightOf, type AppPrefsWeb } from '../../../prefs/appPrefs';
import { trendOf } from '../../../wellness/trends';
import { useBodyWeights } from '../../../wellness/useWellness';
import type { TrendProps } from './ScoreTrends';
import { TrendSection } from './TrendLine';
import { t } from '../../../text/text';

/** Body weight over the range; its own page keeps the list, the measurements and the photos. */
export function WeightTrend({
  today,
  span,
  unit,
}: Omit<TrendProps, 'days'> & { unit: AppPrefsWeb['weightUnit'] }) {
  const weighIns = useBodyWeights(200).data?.weigh_ins;
  if (!weighIns) return null;
  const [latest] = [...weighIns].sort((a, b) => b.day.localeCompare(a.day));
  const values = weighIns.map(({ day, kilograms }) => ({
    day,
    value: displayedWeight(kilograms, unit),
  }));
  const amount = (value: number) => `${formatFixed(value, 1)} ${unit}`;
  return (
    <TrendSection
      title={t('Body weight')}
      actions={
        <Link to="/body" className="link text-[13px]">
          {t('All weigh-ins')}
        </Link>
      }
      number={latest ? formatWeightOf(latest.kilograms, unit) : null}
      numberNote={latest ? formatDay(latest.day) : ''}
      trend={trendOf(values, today, span.days)}
      days={span.days}
      name={t('Body weight')}
      none={t('No weigh-ins in this range')}
      color="var(--acd)"
      format={amount}
      unit={unit}
      minSpan={2}
      height={140}
    />
  );
}
