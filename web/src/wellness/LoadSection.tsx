import type { LoadDetails } from '../api/types';
import { addDays, formatMonthDay } from '../lib/format';
import { spanText } from '../stats/period';
import { BarChart, type BarPoint } from '../ui/charts/BarChart';
import { Section } from '../ui/Section';
import { Status } from '../ui/Status';
import { loadRest, loadWords } from './strainText';
import { WhatIsThis } from './WhatIsThis';
import { pointsText } from './words';
import { t } from '../text/text';

const SERIES = [
  { name: t('Lifting'), color: 'var(--ac)' },
  { name: t('Cardio'), color: 'var(--bl)' },
];

/** The six blocks of 7 days that end on `day`, oldest first. */
function blocks({ weeks }: LoadDetails, day: string): BarPoint[] {
  return weeks.map((week, index) => {
    const to = addDays(day, -7 * (weeks.length - 1 - index));
    const from = addDays(to, -6);
    return {
      key: to,
      label: formatMonthDay(to),
      title: spanText({ from, to }),
      values: [week.lifting, week.cardio],
    };
  });
}

/** The training load: the last 7 days against the usual week, and the six blocks before. */
export function LoadSection({ load, day }: { load: LoadDetails; day: string }) {
  const { name, tone, line } = loadWords(load);
  return (
    <Section title={t('Training load')} actions={<Status tone={tone}>{name}</Status>}>
      <p className="pt-3 text-sm">
        <span className="text-[19px] font-semibold tabular-nums lg:text-figure">
          {Math.round(load.lifting + load.cardio)}
        </span>
        <span className="ml-2 text-mu">{loadRest(load)}</span>
      </p>
      <p className="mt-0.5 text-sm">{line}</p>
      <div className="pt-3">
        <BarChart
          label={t('Load points of each 7 days')}
          points={blocks(load, day)}
          series={SERIES}
          format={pointsText}
          height={150}
          reference={
            load.usual == null
              ? undefined
              : {
                  value: load.usual,
                  label: t('Usual week, {points}', { points: Math.round(load.usual) }),
                }
          }
        />
      </div>
      <WhatIsThis of="load" />
    </Section>
  );
}
