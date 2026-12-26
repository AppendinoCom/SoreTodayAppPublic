import type { ReactNode } from 'react';
import type { BodyMeasurementTrend, MeasureSeries } from '../../../api/types';
import { formatDay } from '../../../lib/format';
import type { WeightUnit } from '../../../prefs/appPrefs';
import { Figures, type Figure } from '../../../stats/Figures';
import { useUnits } from '../../../stats/useStats';
import { Section } from '../../../ui/Section';
import { LogHistory } from '../LogHistory';
import {
  isSensible,
  measureChange,
  measureName,
  measureText,
  measureUnit,
  shownMeasure,
  storedMeasure,
  type MeasureKind,
} from '../../../stats/measures';
import { useBodyLog } from '../useBodyLog';
import { MeasureChart } from './MeasureChart';
import { t, tc } from '../../../text/text';

/** The other side of a limb, to be read against. */
const otherSide = (kind: MeasureKind) =>
  kind.endsWith('_left')
    ? kind.replace(/_left$/, '_right')
    : kind.endsWith('_right')
      ? kind.replace(/_right$/, '_left')
      : null;

function figuresOf(series: MeasureSeries, unit: WeightUnit): Figure[] {
  const { kind, latest, lowest, highest } = series;
  const change = (key: string, label: string, value: MeasureSeries['since_start']): Figure[] =>
    value === null
      ? []
      : [
          {
            key,
            label,
            value: measureChange(kind, value.change, unit),
            detail: formatDay(value.since),
          },
        ];
  return [
    {
      key: 'latest',
      label: t('Latest'),
      value: measureText(kind, latest.value, unit),
      detail: formatDay(latest.day),
    },
    ...change('previous', t('Since the last'), series.since_previous),
    ...change('period', t('In this period'), series.over_period),
    ...change('start', t('Since the start'), series.since_start),
    ...(series.points.length < 2
      ? []
      : [
          {
            key: 'lowest',
            label: t('Lowest'),
            value: measureText(kind, lowest.value, unit),
            detail: formatDay(lowest.day),
          },
          {
            key: 'highest',
            label: t('Highest'),
            value: measureText(kind, highest.value, unit),
            detail: formatDay(highest.day),
          },
        ]),
  ];
}

/** One measurement: its numbers, its course and every value, which can be changed or deleted. */
export function MeasureDetail({
  data,
  kind,
  action,
}: {
  data: BodyMeasurementTrend;
  kind: MeasureKind;
  action: ReactNode;
}) {
  const unit = useUnits().weight;
  const series = data.series.find((entry) => entry.kind === kind);
  const other = data.series.find((entry) => entry.kind === otherSide(kind));
  if (!series)
    return (
      <Section title={measureName(kind)} actions={action}>
        <p className="py-3 text-sm text-mu">{t('Not measured yet.')}</p>
      </Section>
    );
  return (
    <div className="space-y-8 lg:space-y-10">
      <Figures items={figuresOf(series, unit)} />
      <Section title={tc('chart', 'Course')} actions={action}>
        <div className="pt-3">
          <MeasureChart
            title={measureName(kind)}
            series={other ? [series, other] : [series]}
            from={data.period.from}
            height={240}
          />
        </div>
      </Section>
      <MeasureHistory series={series} />
    </div>
  );
}

function MeasureHistory({ series }: { series: MeasureSeries }) {
  const unit = useUnits().weight;
  const { logMeasures, removeMeasure } = useBodyLog();
  const { kind } = series;
  return (
    <LogHistory
      title={t('History')}
      meta={t('Of the whole log')}
      className="lg:max-w-3xl"
      values={series.points}
      kind={{
        name: measureName(kind),
        entry: 'measurement',
        unit: measureUnit(kind, unit),
        show: (value) => measureText(kind, value, unit),
        showChange: (change) => measureChange(kind, change, unit),
        typedOf: (value) => shownMeasure(kind, value, unit),
        isValid: (typed) => isSensible(kind, typed),
        isBusy: logMeasures.isPending || removeMeasure.isPending,
        onSave: (day, typed, done) =>
          logMeasures.mutate(
            { day, measures: [{ kind, value: storedMeasure(kind, typed, unit) }] },
            { onSuccess: done },
          ),
        onRemove: (id, done) => removeMeasure.mutate(id, { onSettled: done }),
      }}
    />
  );
}
