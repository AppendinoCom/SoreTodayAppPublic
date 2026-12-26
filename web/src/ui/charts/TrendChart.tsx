import { useMemo } from 'react';
import { ChartLegend, changeText, type Opens, type TipText } from './ChartParts';
import { Plot, type Band, type Reference, type Space } from './Plot';
import { axisNumber, niceTicks, timePositions, type Ticks } from './scale';

export interface TrendPoint {
  key: string;
  /** Milliseconds: points lie as far apart as they are in time. */
  time: number;
  label: string;
  title: string;
  /** One value of each of `series`; null where it has none. */
  values: readonly (number | null)[];
  /** A best: drawn as a full dot. */
  isMarked?: boolean;
  note?: string | undefined;
  /** What a click on the point leads to. */
  opens?: Opens | undefined;
}

export interface TrendSeries {
  name: string;
  color: string;
  /** `dots` for single readings, `line` for the course, `both` for few points of one series. */
  shape: 'line' | 'dots' | 'both' | 'steps';
}

interface TrendChartProps {
  label: string;
  points: readonly TrendPoint[];
  series: readonly TrendSeries[];
  format: (value: number) => string;
  tickFormat?: (value: number) => string;
  unit?: string | undefined;
  /** Exact ticks, e.g. the loads of an exercise that is picked by name. */
  ticks?: Ticks | undefined;
  whole?: boolean;
  /** The least the axis spans, so that a small change looks small. */
  minSpan?: number;
  height?: number;
  reference?: Reference | undefined;
  band?: Band | undefined;
}

const known = (values: readonly (number | null)[]) =>
  values.filter((value): value is number => value !== null);

function ticksOf(props: TrendChartProps, height: number): Ticks {
  const { points, reference, band, whole, minSpan } = props;
  const all = points.flatMap((point) => known(point.values));
  if (reference) all.push(reference.value);
  // A band cut off at the edge would look like a range that ends there.
  if (band) all.push(band.low, band.high);
  return niceTicks(all, {
    whole: whole ?? false,
    minSpan: minSpan ?? 0,
    count: height < 130 ? 2 : 4,
  });
}

/**
 * What the box says of a point: each series with a value there, and how it moved since the last
 * point that has all of them.
 */
export function trendTip(
  points: readonly TrendPoint[],
  series: readonly TrendSeries[],
  format: (value: number) => string,
  index: number,
): TipText {
  const point = points[index];
  const shown = series.flatMap(({ name, color }, at) => {
    const value = point?.values[at] ?? null;
    return value === null ? [] : [{ name, color, at, value }];
  });
  const before = points
    .slice(0, index)
    .findLast((earlier) => shown.every(({ at }) => (earlier.values[at] ?? null) !== null));
  return {
    title: point?.title ?? '',
    rows: shown.map(({ name, color, at, value }) => ({
      name,
      color,
      value: format(value),
      change: changeText(value, before?.values[at], format),
    })),
    against: before?.label,
    note: point?.note,
    opens: point?.opens,
  };
}

/** A line, or readings with the line of their average, over true time. */
export function TrendChart(props: TrendChartProps) {
  const { points, series, format, tickFormat = axisNumber, height = 200, reference } = props;
  const positions = useMemo(() => timePositions(points.map((point) => point.time)), [points]);
  const ticks = props.ticks ?? ticksOf(props, height);
  return (
    <div className="min-w-0">
      {series.length > 1 && (
        <ChartLegend
          items={series.map((entry) => ({
            ...entry,
            shape: entry.shape === 'dots' ? 'dot' : 'line',
          }))}
        />
      )}
      <Plot
        label={props.label}
        positions={positions}
        ticks={ticks}
        tickFormat={tickFormat}
        unit={props.unit}
        xTicks={points.map((point, index) => ({ at: positions[index] ?? 0, label: point.label }))}
        height={height}
        reference={reference}
        band={props.band}
        tipOf={(index) => trendTip(points, series, format, index)}
      >
        {(space) => <Lines points={points} series={series} positions={positions} space={space} />}
      </Plot>
    </div>
  );
}

/** Every series. */
function Lines({
  points,
  series,
  positions,
  space,
}: Pick<TrendChartProps, 'points' | 'series'> & {
  positions: readonly number[];
  space: Space;
}) {
  return (
    <g>
      {series.map((entry, index) => (
        <Series
          key={entry.name}
          info={entry}
          values={points.map((point) => point.values[index] ?? null)}
          marked={points.map((point) => point.isMarked ?? false)}
          positions={positions}
          space={space}
        />
      ))}
    </g>
  );
}

/** The line through the points that have a value; days without one are bridged. */
function linePath(spots: readonly { x: number; y: number }[], isStepped: boolean): string {
  return spots
    .map(({ x, y }, index) => {
      if (index === 0) return `M${x.toFixed(1)},${y.toFixed(1)}`;
      return isStepped ? `H${x.toFixed(1)}V${y.toFixed(1)}` : `L${x.toFixed(1)},${y.toFixed(1)}`;
    })
    .join('');
}

function Series({
  info,
  values,
  marked,
  positions,
  space,
}: {
  info: TrendSeries;
  values: readonly (number | null)[];
  marked: readonly boolean[];
  positions: readonly number[];
  space: Space;
}) {
  const spots = values.flatMap((value, index) =>
    value === null
      ? []
      : [{ index, x: space.x(positions[index] ?? 0), y: space.y(value), isMarked: marked[index] }],
  );
  const isAlone = spots.length === 1;
  // A year of daily readings stays a cloud of small dots; a line loses its own past a season.
  const isCloud = info.shape === 'dots' && spots.length > 100;
  const showsDots = info.shape === 'dots' || (info.shape !== 'line' && spots.length <= 80);
  return (
    <g style={{ color: info.color }}>
      {info.shape !== 'dots' && !isAlone && (
        <path d={linePath(spots, info.shape === 'steps')} className="chart-line" />
      )}
      {spots.map((spot) => {
        const isActive = spot.index === space.active;
        if (!showsDots && !isActive && !isAlone && !spot.isMarked) return null;
        const isFull = info.shape !== 'both' || Boolean(spot.isMarked) || isActive || isAlone;
        return (
          <circle
            key={spot.index}
            cx={spot.x}
            cy={spot.y}
            r={isActive ? 5.5 : info.shape === 'dots' ? (isCloud ? 2.5 : 4) : isFull ? 5 : 3.5}
            className={isFull ? 'chart-dot chart-dot-full' : 'chart-dot'}
          />
        );
      })}
    </g>
  );
}
