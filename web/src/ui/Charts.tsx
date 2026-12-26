import { useMemo, useRef } from 'react';
import { useNavigate } from 'react-router-dom';
import { changeText, TipRows, type Opens, type TipText } from './charts/ChartParts';
import { ReadingTip } from './charts/ReadingTip';
import { TrendChart } from './charts/TrendChart';
import { markSpot, markUnder, useReading } from './charts/useReading';
import { cn } from './cn';
import { DIAL_TONES } from './Dials';
import { t } from '../text/text';

/** The charts of Wellness: a course of days and a few bars, in the tones of the dials. */

export interface ChartPoint {
  label: string;
  /** When, in full: "Sun, Dec 13, 2026"; the label by default. */
  title?: string;
  value: number | null;
  opens?: Opens | undefined;
}

/** A line over days; one without a value is bridged. */
export function LineChart({
  name,
  points,
  height = 140,
  tone = 'ac',
  isScore = false,
  unit,
  valueFormat = (value: number) => String(Math.round(value)),
}: {
  /** What the values are: "Readiness". */
  name: string;
  points: readonly ChartPoint[];
  height?: number;
  tone?: keyof typeof DIAL_TONES;
  /** On the whole scale of 0 to 100. */
  isScore?: boolean;
  unit?: string;
  valueFormat?: ((value: number) => string) | undefined;
}) {
  const known = useMemo(
    () =>
      points.flatMap(({ label, title = label, value, opens }, index) =>
        value === null
          ? []
          : [{ key: `${index}`, time: index, label, title, values: [value], opens }],
      ),
    [points],
  );
  return (
    <TrendChart
      label={name}
      points={known}
      series={[{ name, color: DIAL_TONES[tone].stroke, shape: 'both' }]}
      format={valueFormat}
      unit={unit}
      height={height}
      {...(isScore ? { ticks: { low: 0, high: 100, values: [0, 50, 100] } } : { minSpan: 1 })}
    />
  );
}

/** Characters of 10 px figures that fit side by side in the narrowest chart (a half column). */
const LABEL_ROOM = 60;

/** Whether every bar has room for its value over it; else the values show in the box only. */
export function valuesFit(labels: readonly string[]): boolean {
  return Math.max(0, ...labels.map((label) => label.length)) * labels.length <= LABEL_ROOM;
}

export interface SeriesBar {
  label: string;
  title?: string;
  value: number;
  tone?: keyof typeof DIAL_TONES;
  /** Not over yet, so it is not measured against the whole one before it. */
  isRunning?: boolean;
  opens?: Opens | undefined;
}

interface BarSeriesProps {
  /** What the bars are: "Asleep". */
  name: string;
  bars: readonly SeriesBar[];
  height?: number;
  tone?: keyof typeof DIAL_TONES;
  valueFormat?: ((value: number) => string) | undefined;
  /** Bars that follow each other in time, so that each is measured against the one before. */
  isOverTime?: boolean;
}

const plain = (value: number) => String(Math.round(value));

function seriesTip(
  { name, bars, tone = 'ac', valueFormat = plain, isOverTime }: BarSeriesProps,
  index: number,
): TipText {
  const bar = bars[index];
  if (!bar) return { title: '', rows: [] };
  const before = isOverTime && !bar.isRunning ? bars[index - 1] : undefined;
  return {
    title: bar.title ?? bar.label,
    rows: [
      {
        name,
        color: DIAL_TONES[bar.tone ?? tone].stroke,
        value: valueFormat(bar.value),
        change: before && changeText(bar.value, before.value, valueFormat),
      },
    ],
    against: before && (before.title ?? before.label),
    note: bar.isRunning ? t('So far') : undefined,
    opens: bar.opens,
  };
}

/** Vertical bars, e.g. sleep hours or cardio minutes per week. */
export function BarSeries(props: BarSeriesProps) {
  const { name, bars, height = 110, tone = 'ac', valueFormat = plain } = props;
  const box = useRef<HTMLDivElement>(null);
  const navigate = useNavigate();
  const reading = useReading({
    box,
    count: bars.length,
    markAt: (spot) => markUnder(box.current, spot),
    spotOf: (index) => markSpot(box.current, index),
    canPick: (index) => bars[index]?.opens !== undefined,
    onPick: (index) => {
      const to = bars[index]?.opens?.to;
      if (to) void navigate(to);
    },
  });
  const max = Math.max(1, ...bars.map((bar) => bar.value));
  const showValues = valuesFit(bars.map((bar) => valueFormat(bar.value)));
  return (
    <div
      ref={box}
      role="group"
      tabIndex={0}
      aria-label={name}
      className="flex touch-pan-y items-stretch rounded-control"
      {...reading.handlers}
      style={{ height, cursor: reading.isOpening ? 'pointer' : undefined }}
    >
      {bars.map((bar, index) => (
        <SeriesColumn
          key={`${bar.label}-${index}`}
          index={index}
          bar={bar}
          text={valueFormat(bar.value)}
          showValue={showValues}
          color={DIAL_TONES[bar.tone ?? tone].stroke}
          tall={Math.max(3, (bar.value / max) * (height - 38))}
          active={reading.active}
        />
      ))}
      <ReadingTip reading={reading}>
        {reading.active !== null && <TipRows {...seriesTip(props, reading.active)} />}
      </ReadingTip>
    </div>
  );
}

function SeriesColumn({
  index,
  bar,
  text,
  showValue,
  color,
  tall,
  active,
}: {
  index: number;
  bar: SeriesBar;
  text: string;
  showValue: boolean;
  color: string;
  tall: number;
  active: number | null;
}) {
  const isDim = active !== null && active !== index;
  return (
    <div
      data-mark={index}
      className="relative flex min-w-0 flex-1 flex-col items-center justify-end gap-1 px-1"
    >
      {active === index && (
        <span className="absolute inset-y-0 left-1/2 bottom-5 w-px bg-mu" aria-hidden />
      )}
      <span
        className={cn(
          'relative whitespace-nowrap bg-page text-[10px] tabular-nums text-mu',
          !showValue && 'sr-only',
        )}
      >
        {text}
      </span>
      <div
        className="relative w-full max-w-7 rounded-t-md"
        style={{ height: tall, background: color, opacity: bar.value === 0 || isDim ? 0.35 : 1 }}
      />
      <span className="w-full truncate text-center text-[10px] text-mu">{bar.label}</span>
    </div>
  );
}

/** Small colored dot line with a label, for sleep stages or check-in lines. */
export function ColorDot({
  tone,
  className,
}: {
  tone: keyof typeof DIAL_TONES;
  className?: string;
}) {
  return (
    <span
      className={cn('inline-block h-2 w-2 rounded-full', className)}
      style={{ background: DIAL_TONES[tone].stroke }}
    />
  );
}
