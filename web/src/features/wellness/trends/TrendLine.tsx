import type { ReactNode } from 'react';
import { Section } from '../../../ui/Section';
import type { Band } from '../../../ui/charts/Plot';
import type { Ticks } from '../../../ui/charts/scale';
import { TrendChart } from '../../../ui/charts/TrendChart';
import { linePoints, missingLine } from '../../../wellness/trendPoints';
import type { Trend } from '../../../wellness/trends';
import { t } from '../../../text/text';

/** A trend's heading number with its quiet words. */
export const TrendNumber = ({ value, children }: { value: string; children: ReactNode }) => (
  <p className="pb-1 pt-3 text-sm">
    <span className="text-[19px] font-semibold tabular-nums lg:text-figure">{value}</span>
    <span className="ml-2 text-mu">{children}</span>
  </p>
);

export interface LineProps {
  trend: Trend;
  /** Days of the range: long ones have a mark a week. */
  days: number;
  name: string;
  color: string;
  format: (value: number) => string;
  tickFormat?: (value: number) => string;
  unit?: string | undefined;
  band?: Band | undefined;
  ticks?: Ticks | undefined;
  minSpan?: number;
  height?: number;
  noteOf?: (day: string) => string | null;
  /** What to say when the range has no value. */
  none?: string;
}

/** The line of a trend, or why there is none yet. */
export function TrendLine({
  trend,
  days,
  name,
  color,
  noteOf,
  none = t('No days in this range'),
  height = 170,
  ...chart
}: LineProps) {
  const missing = missingLine(trend, none);
  if (missing) return <p className="py-2.5 text-sm text-mu">{missing}</p>;
  return (
    <TrendChart
      {...chart}
      label={t('{name} over time', { name })}
      points={linePoints(trend, days, noteOf)}
      series={[{ name, color, shape: 'both' }]}
      height={height}
    />
  );
}

/** A score or a marker over the range: its average, its normal range and the line. */
export function TrendSection({
  title,
  number,
  numberNote,
  meta,
  actions,
  ...line
}: LineProps & {
  title: string;
  number: string | null;
  numberNote: string;
  meta?: ReactNode;
  actions?: ReactNode;
}) {
  return (
    <Section title={title} meta={meta} actions={actions}>
      {number !== null && <TrendNumber value={number}>{numberNote}</TrendNumber>}
      <TrendLine {...line} />
    </Section>
  );
}
