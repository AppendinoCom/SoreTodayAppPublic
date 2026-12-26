import { useId, useRef, type ReactNode } from 'react';
import { cn } from '../cn';
import { changeText, TipRows, tipSentence, type Opens, type TipText } from './ChartParts';
import { ReadingTip } from './ReadingTip';
import { RowMark } from './RowMark';
import { bandPositions, nearestIndex } from './scale';
import { canOpen, useOpen } from './useOpen';
import { useReading } from './useReading';

/**
 * Pictures small enough for a table row. They read like the big charts: the value beside the
 * pointer, the arrows from mark to mark, a click to what lies behind.
 */

export interface SmallPoint {
  value: number;
  /** When: "Sun, Dec 13". */
  title: string;
  /** The same shorter, for what the next one is measured against. */
  label: string;
  note?: string | undefined;
  opens?: Opens | undefined;
}

interface SmallProps {
  /** What the values are: "Est. 1RM". */
  name: string;
  /** Whose: "Leg extension", for a screen reader. */
  of: string;
  points: readonly SmallPoint[];
  format: (value: number) => string;
  width?: number;
  height?: number;
  className?: string;
  /** Inside a link, which the keyboard already stops at. */
  isInLink?: boolean;
}

const COLOR = 'var(--ac)';

function smallTip({ name, points, format }: SmallProps, index: number): TipText {
  const point = points[index];
  const before = points[index - 1];
  return {
    title: point?.title ?? '',
    rows: point
      ? [
          {
            name,
            color: COLOR,
            value: format(point.value),
            change: changeText(point.value, before?.value, format),
          },
        ]
      : [],
    against: before?.label,
    note: point?.note,
    opens: point?.opens,
  };
}

/** The frame of a small chart: what the pointer or the arrows are on and its value. */
function SmallFrame({
  props,
  positions,
  children,
}: {
  props: SmallProps;
  /** Where the marks lie across, 0 to 1. */
  positions: readonly number[];
  children: (active: number | null) => ReactNode;
}) {
  const { name, of, points, className, width = 88, isInLink = false } = props;
  const box = useRef<HTMLSpanElement>(null);
  const hint = useId();
  const open = useOpen();
  const edges = () => box.current?.getBoundingClientRect() ?? new DOMRect();
  const reading = useReading({
    box,
    count: points.length,
    markAt: ({ x }) => nearestIndex(positions, (x - edges().left) / width),
    spotOf: (index) => ({
      x: edges().left + (positions[index] ?? 0) * width,
      y: edges().bottom,
    }),
    canPick: (index) => canOpen(points[index]?.opens),
    onPick: (index) => open(points[index]?.opens),
  });
  const { active } = reading;
  return (
    <span
      ref={box}
      className={cn('chart-small', className)}
      {...(isInLink
        ? { 'aria-hidden': true }
        : { role: 'group', tabIndex: 0, 'aria-label': `${of}, ${name}`, 'aria-describedby': hint })}
      {...reading.handlers}
      style={active !== null && points[active]?.opens ? { cursor: 'pointer' } : undefined}
    >
      {children(active)}
      {!isInLink && (
        <span id={hint} className="sr-only" aria-live="polite">
          {active === null ? '' : tipSentence(smallTip(props, active))}
        </span>
      )}
      <ReadingTip reading={reading}>
        {active !== null && <TipRows {...smallTip(props, active)} />}
      </ReadingTip>
    </span>
  );
}

/** The course of a value in a row. */
export function Sparkline(props: SmallProps) {
  const { points, width = 88, height = 24 } = props;
  if (points.length === 0) return null;
  const values = points.map((point) => point.value);
  const low = Math.min(...values);
  const span = Math.max(...values) - low;
  const last = values.length - 1;
  const x = (index: number) => (last === 0 ? width / 2 : 3 + (index / last) * (width - 6));
  const y = (value: number) =>
    span === 0 ? height / 2 : 4 + (1 - (value - low) / span) * (height - 8);
  return (
    <SmallFrame props={props} positions={values.map((_, index) => x(index) / width)}>
      {(active) => (
        <svg width={width} height={height} aria-hidden className="block" style={{ color: COLOR }}>
          {active !== null && (
            <line className="chart-cursor" x1={x(active)} x2={x(active)} y1={0} y2={height} />
          )}
          {last > 0 && (
            <polyline
              points={values
                .map((value, i) => `${x(i).toFixed(1)},${y(value).toFixed(1)}`)
                .join(' ')}
              className="chart-line chart-line-thin"
            />
          )}
          <circle
            cx={x(active ?? last)}
            cy={y(values[active ?? last] ?? 0)}
            r={active === null ? 2.5 : 3.5}
            fill="currentColor"
          />
        </svg>
      )}
    </SmallFrame>
  );
}

/** Amounts per week in a row; an empty week is a hairline. */
export function SparkBars({
  top,
  ...props
}: SmallProps & {
  /** The value of a full column; rows of one table share it. */
  top?: number | undefined;
}) {
  const { points, width = 88, height = 24 } = props;
  if (points.length === 0) return null;
  const most = Math.max(top ?? 0, ...points.map((point) => point.value)) || 1;
  const slot = width / points.length;
  const thick = Math.max(1, Math.min(10, slot - Math.max(1, slot * 0.25)));
  return (
    <SmallFrame props={props} positions={bandPositions(points.length)}>
      {(active) => (
        <svg width={width} height={height} aria-hidden className="block">
          {points.map(({ value }, index) => {
            const tall = value > 0 ? Math.max(1.5, (value / most) * height) : 1;
            return (
              <rect
                key={index}
                x={index * slot + (slot - thick) / 2}
                y={height - tall}
                width={thick}
                height={tall}
                rx={value > 0 ? Math.min(1.5, thick / 2) : 0}
                fill={value > 0 ? COLOR : 'var(--line-strong)'}
                opacity={active === null || active === index ? 1 : 0.4}
              />
            );
          })}
        </svg>
      )}
    </SmallFrame>
  );
}

/**
 * An amount on a scale shared by the rows: the bar for now, a tick for before or for what was
 * planned, and the range it is compared with shaded behind. It reads as one mark, also while the
 * keyboard is on its row; the click is the row's.
 */
export function RangeBar({
  value,
  before,
  range,
  top,
  tip,
  className,
}: {
  value: number;
  before?: number | null | undefined;
  range?: readonly [number, number] | undefined;
  top: number;
  /** What the bar says in words. */
  tip: TipText;
  className?: string;
}) {
  const share = (amount: number) => Math.min(1, amount / (top || 1));
  const at = (amount: number) => `${share(amount) * 100}%`;
  return (
    <RowMark
      tip={<TipRows {...tip} />}
      opens={tip.opens}
      at={share(value)}
      className={cn('!block h-4 min-w-0', className)}
    >
      {(isRead) => (
        <>
          <span className="absolute inset-x-0 top-1/2 h-px bg-line" />
          {range && (
            <span
              className="chart-band-key absolute inset-y-0"
              style={{ left: at(range[0]), width: at(range[1] - range[0]) }}
            />
          )}
          {value > 0 && (
            <span
              className={cn(
                'absolute left-0 top-1/2 -translate-y-1/2 rounded-r-[3px] bg-ac',
                isRead ? 'h-3' : 'h-2',
              )}
              style={{ width: at(value) }}
            />
          )}
          {before !== undefined && before !== null && before > 0 && (
            <span className="absolute inset-y-0 w-[2px] bg-tx" style={{ left: at(before) }} />
          )}
        </>
      )}
    </RowMark>
  );
}
