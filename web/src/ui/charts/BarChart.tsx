import { useMemo } from 'react';
import {
  ChartLegend,
  changeText,
  type LegendItem,
  type Opens,
  type TipRow,
  type TipText,
} from './ChartParts';
import { Plot, type Band, type Reference, type Space } from './Plot';
import { axisNumber, bandPositions, niceTicks } from './scale';
import { t } from '../../text/text';

export interface BarPoint {
  key: string;
  /** Under the axis: "Dec 14". */
  label: string;
  /** Over the value: "Week of Dec 14". */
  title: string;
  /** One value of each of `series`. */
  values: readonly number[];
  /** The stretch still runs: drawn lighter. */
  isOpen?: boolean;
  /** A quiet line under the values. */
  note?: string | undefined;
  /** A colour of its own, in place of the series'. */
  color?: string | undefined;
  /** What a click on the column leads to. */
  opens?: Opens | undefined;
}

export interface BarSeriesInfo {
  name: string;
  color: string;
}

interface BarChartProps {
  label: string;
  points: readonly BarPoint[];
  series: readonly BarSeriesInfo[];
  /** A value in words: "12.5 sets". */
  format: (value: number) => string;
  tickFormat?: (value: number) => string;
  unit?: string | undefined;
  /** Counts keep whole steps. */
  whole?: boolean;
  height?: number;
  band?: (Band & { name: string }) | undefined;
  reference?: Reference | undefined;
  /** The highest value of the axis when charts side by side share it. */
  top?: number | undefined;
  legend?: boolean;
  /** The column the page is narrowed to, by its key: the others recede. */
  picked?: string | undefined;
  /** Columns that follow each other in time, so that each has one before it; true by default. */
  isOverTime?: boolean;
}

const sum = (values: readonly number[]) => values.reduce((total, value) => total + value, 0);

/** A row for each part of a column, the top one first, and one for the whole. */
function partRows(
  { series, format }: Pick<BarChartProps, 'series' | 'format'>,
  { values, color }: BarPoint,
  total: Pick<TipRow, 'value' | 'change'>,
): TipRow[] {
  const [first] = series;
  if (series.length <= 1)
    return [{ name: first?.name ?? '', color: color ?? first?.color ?? '', ...total }];
  const parts = series.map((part, at) => ({
    name: part.name,
    color: part.color,
    value: format(values[at] ?? 0),
  }));
  return [...parts.reverse(), { name: t('Total'), color: '', ...total }];
}

/**
 * What the box says of a column: each part and their total, and how the total moved since the
 * column before. A stretch that still runs is not measured against a whole one.
 */
export function barTip(
  { points, series, format, isOverTime = true }: Omit<BarChartProps, 'label'>,
  index: number,
): TipText {
  const point = points[index];
  if (!point) return { title: '', rows: [] };
  const before = isOverTime && !point.isOpen ? points[index - 1] : undefined;
  const all = sum(point.values);
  return {
    title: point.title,
    rows: partRows({ series, format }, point, {
      value: format(all),
      change: before && changeText(all, sum(before.values), format),
    }),
    against: before?.label,
    note: point.note,
    opens: point.opens,
  };
}

/** The parts of a stack, the band and the line across; nothing for columns of one kind alone. */
function legendOf({ series, band, reference }: BarChartProps): LegendItem[] {
  return [
    ...(series.length > 1 ? series.map((entry) => ({ ...entry, shape: 'box' as const })) : []),
    ...(band ? [{ name: band.name, color: '', shape: 'band' as const }] : []),
    // Named here: on the line itself the name would lie over the first column.
    ...(reference ? [{ name: reference.label, color: '', shape: 'dash' as const }] : []),
  ];
}

/** Columns over time or over kinds, stacked when there are more series. */
export function BarChart(props: BarChartProps) {
  const { points, series, tickFormat = axisNumber, height = 200, band, reference } = props;
  const positions = useMemo(() => bandPositions(points.length), [points.length]);
  const ticks = niceTicks(
    [...points.map((point) => sum(point.values)), band?.high ?? 0, reference?.value ?? 0].concat(
      props.top ?? 0,
    ),
    { fromZero: true, whole: props.whole ?? false, count: height < 130 ? 2 : 4 },
  );
  const legend = legendOf(props);
  return (
    <div className="min-w-0">
      {props.legend !== false && legend.length > 0 && <ChartLegend items={legend} />}
      <Plot
        label={props.label}
        positions={positions}
        ticks={ticks}
        tickFormat={tickFormat}
        unit={props.unit}
        xTicks={points.map((point, index) => ({ at: positions[index] ?? 0, label: point.label }))}
        height={height}
        band={band}
        reference={reference && { ...reference, label: '' }}
        tipOf={(index) => barTip(props, index)}
      >
        {(space) => <Columns points={points} series={series} space={space} picked={props.picked} />}
      </Plot>
    </div>
  );
}

/** A column with rounded top corners; square at the base and between the parts of a stack. */
function columnPath(x: number, y: number, width: number, height: number, round: boolean): string {
  const r = round ? Math.min(4, width / 2, height) : 0;
  return `M${x},${y + height}V${y + r}Q${x},${y} ${x + r},${y}H${x + width - r}Q${x + width},${y} ${x + width},${y + r}V${y + height}Z`;
}

function Columns({
  points,
  series,
  space,
  picked,
}: Pick<BarChartProps, 'points' | 'series' | 'picked'> & { space: Space }) {
  const pickedAt = points.findIndex(({ key }) => key === picked);
  const lit = space.active ?? (pickedAt === -1 ? null : pickedAt);
  const slot = space.width / Math.max(1, points.length);
  const thick = Math.max(2, Math.min(24, slot - Math.max(2, slot * 0.3)));
  return (
    <g>
      {points.map((point, index) => {
        const middle = space.x((index + 0.5) / points.length);
        const isDim = lit !== null && lit !== index;
        const last = point.values.reduce((top, value, at) => (value > 0 ? at : top), -1);
        let below = 0;
        return (
          <g key={point.key} opacity={isDim ? 0.45 : point.isOpen ? 0.6 : 1}>
            {point.values.map((value, at) => {
              if (value <= 0) return null;
              const bottom = space.y(below);
              below += value;
              const gap = at === last ? 0 : Math.min(1.5, (bottom - space.y(below)) / 2);
              const top = space.y(below) + gap;
              return (
                <path
                  key={series[at]?.name ?? at}
                  d={columnPath(middle - thick / 2, top, thick, bottom - top, at === last)}
                  fill={point.color ?? series[at]?.color}
                />
              );
            })}
          </g>
        );
      })}
    </g>
  );
}
