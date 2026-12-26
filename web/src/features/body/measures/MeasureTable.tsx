import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { BodyMeasurementTrend, MeasureSeries } from '../../../api/types';
import { formatDay, formatMonthDay, formatNumber } from '../../../lib/format';
import type { WeightUnit } from '../../../prefs/appPrefs';
import { useOpens, type OpensOf } from '../../../stats/opens';
import { usePeriod, useUnits } from '../../../stats/useStats';
import { Sparkline } from '../../../ui/charts/Small';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import {
  MEASURE_KINDS,
  measureChange,
  measureName,
  measurePath,
  measureText,
  measureUnit,
  shownMeasure,
} from '../../../stats/measures';
import { t, tc } from '../../../text/text';

type Change = MeasureSeries['since_start'];

function changeColumn(
  key: string,
  header: string,
  of: (series: MeasureSeries) => Change,
  unit: WeightUnit,
): Column<MeasureSeries> {
  return {
    key,
    header,
    numeric: true,
    className: 'whitespace-nowrap',
    cell: (series) => {
      const value = of(series);
      return value === null ? (
        <span className="text-mu">–</span>
      ) : (
        <>
          {measureChange(series.kind, value.change, unit)}
          <span className="block text-xs text-mu">{formatMonthDay(value.since)}</span>
        </>
      );
    },
  };
}

/** Its values as the marks of a small chart; each shows itself in the list of the measurement. */
const sparkOf = ({ kind, points }: MeasureSeries, unit: WeightUnit, opens: OpensOf) => ({
  name: t('Value'),
  of: measureName(kind),
  points: points.map(({ day, value }) => ({
    value: shownMeasure(kind, value, unit),
    title: formatDay(day),
    label: formatMonthDay(day),
    opens: opens.measurement(kind, day),
  })),
  format: (value: number) => `${formatNumber(value)} ${measureUnit(kind, unit)}`,
});

function columnsOf(unit: WeightUnit, opens: OpensOf): Column<MeasureSeries>[] {
  return [
    {
      key: 'name',
      header: t('Measurement'),
      className: 'whitespace-nowrap font-medium',
      cell: (series) => measureName(series.kind),
    },
    {
      key: 'latest',
      header: t('Latest'),
      numeric: true,
      className: 'whitespace-nowrap',
      cell: ({ kind, latest }) => (
        <>
          <span className="font-medium">{measureText(kind, latest.value, unit)}</span>
          <span className="block text-xs text-mu">{formatMonthDay(latest.day)}</span>
        </>
      ),
    },
    changeColumn('previous', t('Since the last'), (series) => series.since_previous, unit),
    changeColumn('period', t('In this period'), (series) => series.over_period, unit),
    changeColumn('start', t('Since the start'), (series) => series.since_start, unit),
    {
      key: 'range',
      header: t('Lowest and highest'),
      numeric: true,
      width: 'hidden wide:table-cell',
      className: 'whitespace-nowrap text-mu',
      cell: ({ kind, lowest, highest, points }) =>
        points.length < 2
          ? '–'
          : `${formatNumber(shownMeasure(kind, lowest.value, unit))} – ${measureText(kind, highest.value, unit)}`,
    },
    {
      key: 'course',
      header: tc('chart', 'Course'),
      width: 'pl-3 w-28',
      cell: (series) => <Sparkline {...sparkOf(series, unit, opens)} />,
    },
  ];
}

/** Every measurement with its latest value and how it changed; a row opens its own page. */
export function MeasureTable({ data, action }: { data: BodyMeasurementTrend; action: ReactNode }) {
  const unit = useUnits().weight;
  const { link } = usePeriod();
  const opens = useOpens();
  const measured = new Set(data.series.map((series) => series.kind));
  const missing = MEASURE_KINDS.filter((kind) => !measured.has(kind)).map(measureName);
  return (
    <Section title={t('Measurements')} actions={action}>
      <DataTable
        label={t('Measurements')}
        columns={columnsOf(unit, opens)}
        rows={data.series}
        rowKey={(series) => series.kind}
        rowHref={(series) => link(measurePath(series.kind))}
      />
      <ul className="lg:hidden">
        {data.series.map((series) => {
          const { kind, latest, over_period: change } = series;
          return (
            <li key={kind} className="border-b border-line">
              <Link to={link(measurePath(kind))} className="flex items-center gap-3 py-2.5 text-sm">
                <span className="min-w-0 flex-1">
                  <span className="block truncate font-medium">{measureName(kind)}</span>
                  <span className="text-xs text-mu">{formatDay(latest.day)}</span>
                </span>
                <Sparkline {...sparkOf(series, unit, opens)} width={56} isInLink />
                <span className="w-20 text-right tabular-nums">
                  <span className="block font-medium">{measureText(kind, latest.value, unit)}</span>
                  <span className="block text-xs text-mu">
                    {change && measureChange(kind, change.change, unit)}
                  </span>
                </span>
              </Link>
            </li>
          );
        })}
      </ul>
      {missing.length > 0 && (
        <p className="pt-2.5 text-[13px] text-mu">
          {t('Not measured: {measurements}.', { measurements: missing.join(', ') })}
        </p>
      )}
    </Section>
  );
}
