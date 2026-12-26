import { useState } from 'react';
import type { BodyWeightTrend } from '../../../api/types';
import { parseDay } from '../../../lib/format';
import { formatWeightOf, type WeightUnit } from '../../../prefs/appPrefs';
import { spanText } from '../../../stats/period';
import { useUnits } from '../../../stats/useStats';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import { Segmented } from '../../../ui/Segmented';
import { useCut } from '../../../ui/useCut';
import { weightChange } from '../weightText';
import { locale, t, tc } from '../../../text/text';

type Averaged = BodyWeightTrend['weeks'][number];

const monthName = new Intl.DateTimeFormat(locale(), { month: 'long', year: 'numeric' });
const SHOWN = 8;

type By = 'weeks' | 'months';

const nameOf = (span: Averaged, by: By) =>
  by === 'months' ? monthName.format(parseDay(span.from)) : spanText(span);

function columnsOf(by: By, unit: WeightUnit): Column<Averaged>[] {
  return [
    {
      key: 'span',
      header: by === 'weeks' ? t('Week') : t('Month'),
      className: 'whitespace-nowrap font-medium',
      cell: (span) => nameOf(span, by),
    },
    {
      key: 'count',
      header: t('Weigh-ins'),
      numeric: true,
      className: 'text-mu',
      cell: (span) => span.weigh_ins,
    },
    {
      key: 'average',
      header: t('Average'),
      numeric: true,
      className: 'font-medium',
      cell: (span) => formatWeightOf(span.average, unit),
    },
    {
      key: 'change',
      header: tc('amount', 'Change'),
      numeric: true,
      className: 'text-mu',
      cell: (span) => weightChange(span.change, unit) ?? '–',
    },
  ];
}

/** The mean of each week or month and what it did against the one before. */
export function WeightAverages({ data }: { data: BodyWeightTrend }) {
  const unit = useUnits().weight;
  const [by, setBy] = useState<By>('weeks');
  const { rows, more } = useCut([...data[by]].reverse(), SHOWN);
  if (data.weeks.length === 0) return null;
  return (
    <Section
      title={t('Averages')}
      actions={
        <Segmented
          options={[
            { value: 'weeks', label: t('Weeks') },
            { value: 'months', label: t('Months') },
          ]}
          value={by}
          onChange={setBy}
          className="w-40 lg:w-auto"
        />
      }
    >
      <DataTable
        label={t('Averages')}
        columns={columnsOf(by, unit)}
        rows={rows}
        rowKey={(span) => span.from}
      />
      <ul className="lg:hidden">
        {rows.map((span) => (
          <li
            key={span.from}
            className="flex items-baseline justify-between gap-3 border-b border-line py-2 text-sm tabular-nums"
          >
            <span>{nameOf(span, by)}</span>
            <span className="text-right">
              <span className="font-medium">{formatWeightOf(span.average, unit)}</span>
              <span className="block text-xs text-mu">{weightChange(span.change, unit)}</span>
            </span>
          </li>
        ))}
      </ul>
      {more}
    </Section>
  );
}
