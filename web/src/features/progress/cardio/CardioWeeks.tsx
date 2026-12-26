import type { CardioOverTime } from '../../../api/types';
import { ZONES, zoneColor } from '../../../cardio/zones';
import { formatNumber } from '../../../lib/format';
import { bucketPoints, useOpens, type OpensOf } from '../../../stats/opens';
import { isMonthly } from '../../../stats/period';
import { useUnits } from '../../../stats/useStats';
import { distanceText, hoursText } from '../../../stats/words';
import { BarChart } from '../../../ui/charts/BarChart';
import { ChartEmpty } from '../../../ui/charts/ChartParts';
import { Section } from '../../../ui/Section';
import { activitySeries, withoutZones } from './cardioSeries';
import { t } from '../../../text/text';

type Week = CardioOverTime['series'][number];

/** The weeks as columns of `valuesOf`; a week with cardio opens its workouts. */
const pointsOf = (data: CardioOverTime, opens: OpensOf, valuesOf: (week: Week) => number[]) =>
  bucketPoints(data.series, data.period.to, valuesOf, (week, isMonth) =>
    week.sessions > 0 ? opens.history(week, isMonth) : undefined,
  );

/** Time and distance per week or month, split by activity. */
export function CardioWeeks({
  data,
  colors,
}: {
  data: CardioOverTime;
  colors: ReadonlyMap<string, string>;
}) {
  const units = useUnits();
  const opens = useOpens();
  const perUnit = units.distance === 'mi' ? 1609.344 : 1000;
  const { series, valuesOf } = activitySeries(data, colors);
  const each = isMonthly(data.series) ? 'month' : 'week';
  return (
    <div className="grid gap-x-12 gap-y-8 lg:grid-cols-2 [&>*]:min-w-0">
      <Section title={t('{each, select, month{Time per month} other{Time per week}}', { each })}>
        <div className="pt-3">
          <BarChart
            label={t('{each, select, month{Cardio time per month} other{Cardio time per week}}', {
              each,
            })}
            points={pointsOf(data, opens, (week) =>
              valuesOf(week.modalities, 'seconds').map((seconds) => seconds / 60),
            )}
            series={series}
            format={(minutes) => hoursText(minutes * 60)}
            unit="min"
            height={210}
          />
        </div>
      </Section>
      <Section
        title={t('{each, select, month{Distance per month} other{Distance per week}}', { each })}
      >
        <div className="pt-3">
          <BarChart
            label={t(
              '{each, select, month{Cardio distance per month} other{Cardio distance per week}}',
              { each },
            )}
            points={pointsOf(data, opens, (week) =>
              valuesOf(week.modalities, 'meters').map((meters) => meters / perUnit),
            )}
            series={series}
            format={(distance) => distanceText(distance * perUnit, units.distance, 1)}
            tickFormat={(value) => formatNumber(value, 0)}
            unit={units.distance}
            height={210}
          />
        </div>
      </Section>
    </div>
  );
}

const ZONE_SERIES = ZONES.map((zone) => ({
  name: t('Zone {zone}', { zone }),
  color: zoneColor(zone),
}));

/** Time in each heart-rate zone per week, of the sessions a heart rate was recorded in. */
export function ZoneWeeks({ data }: { data: CardioOverTime }) {
  const opens = useOpens();
  const total = data.now.zone_seconds.reduce((sum, seconds) => sum + seconds, 0);
  if (total === 0)
    return (
      <Section title={t('Heart-rate zones')}>
        <ChartEmpty>{withoutZones(data.modalities)}</ChartEmpty>
      </Section>
    );
  const each = isMonthly(data.series) ? 'month' : 'week';
  return (
    <Section
      title={t(
        '{each, select, month{Heart-rate zones per month} other{Heart-rate zones per week}}',
        { each },
      )}
      meta={t('Of the time with a heart rate')}
    >
      <div className="grid gap-x-12 gap-y-6 pt-3 lg:grid-cols-[minmax(0,1fr)_280px]">
        <BarChart
          label={t(
            '{each, select, month{Time in heart-rate zones per month} other{Time in heart-rate zones per week}}',
            { each },
          )}
          points={pointsOf(data, opens, (week) => week.zone_seconds.map((seconds) => seconds / 60))}
          series={ZONE_SERIES}
          format={(minutes) => hoursText(minutes * 60)}
          unit="min"
          height={210}
        />
        <ul>
          {ZONE_SERIES.map(({ name, color }, index) => {
            const seconds = data.now.zone_seconds[index] ?? 0;
            return (
              <li
                key={name}
                className="flex items-center gap-2 border-b border-line py-2 text-sm tabular-nums"
              >
                <span className="h-2.5 w-2.5 rounded-[3px]" style={{ background: color }} />
                {name}
                <span className="ml-auto">{hoursText(seconds)}</span>
                <span className="w-10 text-right text-mu">
                  {Math.round((seconds / total) * 100)}%
                </span>
              </li>
            );
          })}
        </ul>
      </div>
    </Section>
  );
}
