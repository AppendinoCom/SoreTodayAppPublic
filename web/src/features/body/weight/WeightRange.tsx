import type { BodyWeightTrend } from '../../../api/types';
import { formatDay } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { useUnits } from '../../../stats/useStats';
import { Section } from '../../../ui/Section';
import { weightChange } from '../weightText';
import { t } from '../../../text/text';

type Range = NonNullable<BodyWeightTrend['range']>;

/** The highest, the lowest and the mean: of the period, of the one before it and ever. */
export function WeightRange({ data }: { data: BodyWeightTrend }) {
  const ranges = [
    { title: t('In this period'), range: data.range, isEver: false },
    { title: t('The period before'), range: data.range_before, isEver: false },
    { title: t('Ever'), range: data.range_ever, isEver: true },
  ];
  // The whole log is the period, or the period is the whole log: the same numbers twice.
  const isWhole = data.range?.weigh_ins === data.range_ever?.weigh_ins;
  return (
    <>
      {ranges.map(
        ({ title, range, isEver }) =>
          range !== null &&
          !(isWhole && isEver) && <RangeRows key={title} title={title} range={range} />,
      )}
    </>
  );
}

function RangeRows({ title, range }: { title: string; range: Range }) {
  const unit = useUnits().weight;
  const rows = [
    { label: t('Average'), value: formatWeightOf(range.average, unit), day: null },
    {
      label: t('Lowest'),
      value: formatWeightOf(range.lowest.kilograms, unit),
      day: range.lowest.day,
    },
    {
      label: t('Highest'),
      value: formatWeightOf(range.highest.kilograms, unit),
      day: range.highest.day,
    },
    ...(range.change === null
      ? []
      : [
          {
            label: t('First to last'),
            value: weightChange(range.change, unit) ?? '',
            day: null,
          },
        ]),
  ];
  return (
    <Section
      title={title}
      meta={t('{count, plural, one{{count} weigh-in} other{{count} weigh-ins}}', {
        count: range.weigh_ins,
      })}
    >
      <dl>
        {rows.map((row) => (
          <div
            key={row.label}
            className="flex items-baseline gap-3 border-b border-line py-2 text-sm tabular-nums"
          >
            <dt>{row.label}</dt>
            <dd className="ml-auto text-xs text-mu">{row.day && formatDay(row.day)}</dd>
            <dd className="w-20 text-right font-medium">{row.value}</dd>
          </div>
        ))}
      </dl>
    </Section>
  );
}
