import { useEffect, useId, useMemo, useRef, type RefObject } from 'react';
import { addDays, formatDay, parseDay } from '../../lib/format';
import { TipRows, tipSentence, type Opens, type TipRow, type TipText } from './ChartParts';
import { ReadingTip } from './ReadingTip';
import { useOpen } from './useOpen';
import { useReading, type Spot } from './useReading';
import { locale, t } from '../../text/text';

export interface YearDay {
  day: string;
  /** 0 nothing, 1 to 4 ever more. */
  level: number;
  /** What was done. */
  rows: readonly TipRow[];
  opens: Opens;
}

const CELL = 15;
const GAP = 3;
const LEFT = 30;
const TOP = 18;
const STEP = CELL + GAP;

const monthName = new Intl.DateTimeFormat(locale(), { month: 'short' });
const weekdayName = new Intl.DateTimeFormat(locale(), { weekday: 'short' });

const shade = (level: number) =>
  level === 0
    ? 'var(--line)'
    : `color-mix(in srgb, var(--ac) ${[0, 32, 55, 78, 100][level] ?? 100}%, var(--page))`;

/** The first column of each month, for its name over the map. */
function monthColumns(weekStarts: readonly string[], year: number) {
  const columns: { at: number; name: string }[] = [];
  weekStarts.forEach((start, at) => {
    const first = Array.from({ length: 7 }, (_, i) => addDays(start, i)).find(
      (day) => day.endsWith('-01') && parseDay(day).getFullYear() === year,
    );
    if (first) columns.push({ at, name: monthName.format(parseDay(first)) });
  });
  return columns;
}

const MOVES: Record<string, number> = {
  ArrowLeft: -7,
  ArrowRight: 7,
  ArrowUp: -1,
  ArrowDown: 1,
};

interface YearMapProps {
  label: string;
  year: number;
  /** The first day of each column. */
  weekStarts: readonly string[];
  days: readonly YearDay[];
  /** Days after it are left empty. */
  today: string;
}

/** The running year opens at its latest weeks where the map is wider than the screen. */
function useLatestInView(
  scroller: RefObject<HTMLDivElement | null>,
  weekStarts: readonly string[],
  today: string,
) {
  useEffect(() => {
    const box = scroller.current;
    if (!box) return;
    const at = weekStarts.findIndex((start) => addDays(start, 6) >= today);
    box.scrollLeft = at === -1 ? 0 : Math.max(0, LEFT + (at + 2) * STEP - box.clientWidth);
  }, [scroller, weekStarts, today]);
}

/** The months over the map and every other weekday beside it. */
function YearNames({ weekStarts, year }: Pick<YearMapProps, 'weekStarts' | 'year'>) {
  const first = weekStarts[0];
  return (
    <>
      {monthColumns(weekStarts, year).map(({ at, name }) => (
        <text key={name} x={LEFT + at * STEP} y={11}>
          {name}
        </text>
      ))}
      {first !== undefined &&
        [0, 2, 4, 6].map((row) => (
          <text key={row} x={0} y={TOP + row * STEP + 11}>
            {weekdayName.format(parseDay(addDays(first, row)))}
          </text>
        ))}
    </>
  );
}

function Week({
  start,
  x,
  levelOf,
  active,
}: {
  start: string;
  x: number;
  /** Null for a day that is not of the year or did not come yet. */
  levelOf: (day: string) => number | null;
  active: string | null;
}) {
  return Array.from({ length: 7 }, (_, row) => {
    const day = addDays(start, row);
    const level = levelOf(day);
    if (level === null) return null;
    return (
      <rect
        key={day}
        x={x}
        y={TOP + row * STEP}
        width={CELL}
        height={CELL}
        rx={3}
        fill={shade(level)}
        stroke={day === active ? 'var(--tx)' : 'none'}
        strokeWidth={1.5}
      />
    );
  });
}

function ShadeKey() {
  return (
    <p className="flex items-center gap-1">
      {t('Fewer')}
      {[0, 1, 2, 3, 4].map((level) => (
        <span key={level} className="h-3 w-3 rounded-[3px]" style={{ background: shade(level) }} />
      ))}
      {t('More')}
    </p>
  );
}

const DAY_MS = 86_400_000;
const daysFrom = (first: string, day: string) =>
  Math.round((parseDay(day).getTime() - parseDay(first).getTime()) / DAY_MS);

/** Reads the days of the year by their number in it, 0 for the first of January. */
function useYearReading(
  { year, weekStarts, today }: YearMapProps,
  map: RefObject<HTMLDivElement | null>,
  known: ReadonlyMap<string, YearDay>,
) {
  const open = useOpen();
  const first = `${year}-01-01`;
  const end = `${year}-12-31`;
  const last = today < end ? today : end;
  const dayOf = (index: number) => addDays(first, index);
  const edges = () => map.current?.getBoundingClientRect() ?? { left: 0, top: 0 };
  const columnOf = (day: string) => Math.floor(daysFrom(weekStarts[0] ?? first, day) / 7);
  const markAt = ({ x, y }: Spot) => {
    const { left, top } = edges();
    const start = weekStarts[Math.floor((x - left - LEFT) / STEP)];
    const row = Math.floor((y - top - TOP) / STEP);
    if (start === undefined || row < 0 || row > 6) return null;
    const day = addDays(start, row);
    return day >= first && day <= last ? daysFrom(first, day) : null;
  };
  const reading = useReading({
    box: map,
    count: daysFrom(first, last) + 1,
    markAt,
    spotOf: (index) => {
      const day = dayOf(index);
      const column = columnOf(day);
      const row = daysFrom(weekStarts[column] ?? day, day);
      return {
        x: edges().left + LEFT + (column + 0.5) * STEP,
        y: edges().top + TOP + (row + 0.5) * STEP,
      };
    },
    step: (key, now, count) => {
      const move = MOVES[key];
      if (move === undefined) return undefined;
      const next = now === null ? count - 1 : now + move;
      return next >= 0 && next < count ? next : (now ?? undefined);
    },
    canPick: (index) => known.has(dayOf(index)),
    onPick: (index) => open(known.get(dayOf(index))?.opens),
  });
  return { reading, day: reading.active === null ? null : dayOf(reading.active), last };
}

function dayTip(day: string | null, known: ReadonlyMap<string, YearDay>): TipText {
  if (day === null) return { title: '', rows: [] };
  const { rows = [], opens } = known.get(day) ?? {};
  return { title: formatDay(day), rows, note: known.has(day) ? undefined : t('No workout'), opens };
}

/** A year as a map of days, a column a week, darker with more work. */
export function YearMap(props: YearMapProps) {
  const { label, year, weekStarts, days, today } = props;
  const known = useMemo(() => new Map(days.map((entry) => [entry.day, entry])), [days]);
  const scroller = useRef<HTMLDivElement>(null);
  const map = useRef<HTMLDivElement>(null);
  const hint = useId();
  const { reading, day, last } = useYearReading(props, map, known);
  const isIn = (some: string) => some.startsWith(`${year}-`) && some <= last;
  useLatestInView(scroller, weekStarts, today);
  const tip = dayTip(day, known);
  return (
    <div className="min-w-0">
      <div ref={scroller} className="scrollbar-thin overflow-x-auto pb-1">
        <div
          ref={map}
          role="group"
          tabIndex={0}
          aria-label={label}
          aria-describedby={hint}
          className="w-max rounded-control"
          {...reading.handlers}
          style={reading.isOpening ? { cursor: 'pointer' } : undefined}
        >
          <svg
            width={LEFT + weekStarts.length * STEP}
            height={TOP + 7 * STEP}
            aria-hidden
            className="chart-axis block"
          >
            <YearNames weekStarts={weekStarts} year={year} />
            {weekStarts.map((start, column) => (
              <Week
                key={start}
                start={start}
                x={LEFT + column * STEP}
                levelOf={(some) => (isIn(some) ? (known.get(some)?.level ?? 0) : null)}
                active={day}
              />
            ))}
          </svg>
          <span id={hint} className="sr-only" aria-live="polite">
            {day === null ? t('Use the arrow keys to move over the days.') : tipSentence(tip)}
          </span>
          <ReadingTip reading={reading}>
            <TipRows {...tip} />
          </ReadingTip>
        </div>
      </div>
      <div className="mt-2 flex flex-wrap items-center justify-between gap-x-6 gap-y-1 text-xs text-mu">
        <p>{t('Shaded by work sets')}</p>
        <ShadeKey />
      </div>
    </div>
  );
}
