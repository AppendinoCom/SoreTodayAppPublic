import { useId, useRef, type ReactNode } from 'react';
import { TipRows, tipSentence, type TipText } from './ChartParts';
import { ReadingTip } from './ReadingTip';
import { fittingTicks, nearestIndex, textWidth, type Ticks, type XTick } from './scale';
import { canOpen, useOpen } from './useOpen';
import { useReading } from './useReading';
import { useWidth } from './useWidth';
import { t } from '../../text/text';

const TOP = 14;
const BOTTOM = 24;

/** The drawing space the marks of a chart get: pixels of a value and of a point. */
export interface Space {
  x: (at: number) => number;
  y: (value: number) => number;
  width: number;
  base: number;
  active: number | null;
}

/** A dashed line across the plot with its name: a goal, an average. */
export interface Reference {
  value: number;
  label: string;
}

/** A shaded range of values with its name in the legend. */
export interface Band {
  low: number;
  high: number;
}

interface PlotProps {
  /** What the chart shows, for a screen reader. */
  label: string;
  positions: readonly number[];
  ticks: Ticks;
  tickFormat: (value: number) => string;
  /** The unit, written after the highest tick. */
  unit?: string | undefined;
  xTicks: readonly XTick[];
  height: number;
  band?: Band | undefined;
  reference?: Reference | undefined;
  /** What the box says of a point: what the pointer or the arrows are on. */
  tipOf: (index: number) => TipText;
  children: (space: Space) => ReactNode;
}

/**
 * The frame every chart over time shares: the axes with their units, hairlines, a line down the
 * point the pointer or the arrow keys are on, and its value in a box beside the pointer. A click
 * or Enter opens what lies behind the point. The marks come as children.
 */
export function Plot(props: PlotProps) {
  const { label, positions, ticks, tickFormat, unit, height, tipOf } = props;
  const box = useRef<HTMLDivElement>(null);
  const hint = useId();
  const full = useWidth(box);
  const open = useOpen();
  const names = ticks.values.map((value, index) =>
    index === ticks.values.length - 1 && unit ? `${tickFormat(value)} ${unit}` : tickFormat(value),
  );
  const left = Math.ceil(Math.max(...names.map(textWidth))) + 8;
  const width = Math.max(40, full - left - 8);
  const base = height - BOTTOM;
  const x = (at: number) => left + at * width;
  const edges = () => box.current?.getBoundingClientRect() ?? { left: 0, top: 0 };
  const reading = useReading({
    box,
    count: positions.length,
    markAt: (spot) => nearestIndex(positions, (spot.x - edges().left - left) / width),
    spotOf: (index) => ({
      x: edges().left + x(positions[index] ?? 0),
      y: edges().top + TOP,
    }),
    canPick: (index) => canOpen(tipOf(index).opens),
    onPick: (index) => open(tipOf(index).opens),
  });
  const { active } = reading;
  const space: Space = {
    x,
    y: (value) => TOP + (1 - (value - ticks.low) / (ticks.high - ticks.low)) * (base - TOP),
    width,
    base,
    active,
  };
  const at = active === null ? null : x(positions[active] ?? 0);
  return (
    <div
      ref={box}
      className="chart relative min-w-0 touch-pan-y rounded-control"
      role="group"
      tabIndex={0}
      aria-label={label}
      aria-describedby={hint}
      {...reading.handlers}
      style={reading.isOpening ? { cursor: 'pointer' } : undefined}
    >
      <svg width={full} height={height} aria-hidden className="block max-w-full">
        <Axes {...props} space={space} names={names} left={left} />
        {at !== null && <line className="chart-cursor" x1={at} x2={at} y1={TOP} y2={base} />}
        {props.children(space)}
      </svg>
      <span id={hint} className="sr-only" aria-live="polite">
        {active === null ? t('Use the arrow keys to read the values.') : tipSentence(tipOf(active))}
      </span>
      <ReadingTip reading={reading}>{active !== null && <TipRows {...tipOf(active)} />}</ReadingTip>
    </div>
  );
}

function Axes({
  ticks,
  xTicks,
  band,
  reference,
  space,
  names,
  left,
}: PlotProps & { space: Space; names: string[]; left: number }) {
  const { x, y, width, base } = space;
  const right = left + width;
  return (
    <g className="chart-axis">
      {band && (
        <rect
          x={left}
          width={width}
          y={y(Math.min(band.high, ticks.high))}
          height={Math.max(0, y(band.low) - y(Math.min(band.high, ticks.high)))}
          className="chart-band"
        />
      )}
      {ticks.values.map((value, index) => (
        <g key={value}>
          <line x1={left} x2={right} y1={y(value)} y2={y(value)} />
          <text x={left - 8} y={y(value) + 4} textAnchor="end">
            {names[index]}
          </text>
        </g>
      ))}
      {fittingTicks(xTicks, width).map((tick) => {
        const half = textWidth(tick.label) / 2;
        const middle = Math.min(Math.max(x(tick.at), left + half - 4), right - half + 8);
        return (
          <text key={`${tick.at}-${tick.label}`} x={middle} y={base + 17} textAnchor="middle">
            {tick.label}
          </text>
        );
      })}
      {reference && (
        <g className="chart-reference">
          <line x1={left} x2={right} y1={y(reference.value)} y2={y(reference.value)} />
          <text x={left + 4} y={y(reference.value) - 5}>
            {reference.label}
          </text>
        </g>
      )}
    </g>
  );
}
