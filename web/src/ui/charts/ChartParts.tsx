import type { ReactNode } from 'react';
import { cn } from '../cn';
import { t, tc } from '../../text/text';

/**
 * The colours of series, in the order they are given out: the brand's accents, checked for colour
 * blindness side by side on both themes. A chart never needs a fifth.
 */
export const SERIES_COLORS = ['var(--ac)', 'var(--pu)', 'var(--am)', 'var(--bl)'] as const;

export interface LegendItem {
  name: string;
  color: string;
  shape: 'box' | 'line' | 'dot' | 'band' | 'dash';
}

function LegendMark({ color, shape }: Omit<LegendItem, 'name'>) {
  if (shape === 'band') return <span className="chart-band-key h-2.5 w-3.5" />;
  if (shape === 'dash')
    return <span className="w-3.5 border-t-[1.5px] border-dashed border-current" />;
  const size = { box: 'h-2.5 w-2.5 rounded-[3px]', line: 'h-[2px] w-3.5', dot: 'h-2 w-2' }[shape];
  return (
    <span className={cn(size, shape === 'dot' && 'rounded-full')} style={{ background: color }} />
  );
}

/** What the colours of a chart mean, above it. */
export function ChartLegend({ items }: { items: readonly LegendItem[] }) {
  return (
    <ul className="mb-1.5 flex flex-wrap gap-x-4 gap-y-1 text-xs text-mu">
      {items.map((item) => (
        <li key={item.name} className="flex items-center gap-1.5">
          <LegendMark color={item.color} shape={item.shape} />
          {item.name}
        </li>
      ))}
    </ul>
  );
}

/**
 * What lies behind a mark: where a click leads or what it does, and what the box says of it.
 * With neither the click is that of the row the mark lies in.
 */
export interface Opens {
  to?: string | undefined;
  run?: (() => void) | undefined;
  /** "Opens the workout". */
  text: string;
}

export interface TipRow {
  name: string;
  /** Empty for a row that stands for no series, like a total. */
  color: string;
  value: string;
  /** Against the mark before: "+2 sets". */
  change?: string | null | undefined;
}

/** What the box of a chart says of a mark. */
export interface TipText {
  /** When, or of what: "Dec 7 – Dec 13". */
  title: string;
  rows: readonly TipRow[];
  /** What the changes are measured against: "Dec 7". */
  against?: string | undefined;
  note?: string | undefined;
  opens?: Opens | undefined;
}

/** The value box of a chart: when, each series with its colour, and what a click opens. */
export function TipRows({ title, rows, against, note, opens }: TipText) {
  const hasChange = rows.some((row) => row.change);
  return (
    <>
      <p className="text-mu">{title}</p>
      <div className="grid grid-cols-[auto_minmax(0,1fr)_auto_auto] items-baseline">
        {rows.map((row) => (
          <div key={row.name} className="contents">
            <span
              className={cn('mr-1.5 h-2 w-2 rounded-[2px]', !row.color && 'invisible')}
              style={{ background: row.color || undefined }}
            />
            <span className="text-mu">{row.name}</span>
            <span className="pl-4 text-right font-semibold text-tx">{row.value}</span>
            <span className={cn('text-right text-mu', hasChange && 'pl-2.5')}>{row.change}</span>
          </div>
        ))}
      </div>
      {hasChange && against && (
        <p className="text-mu">{t('Change against {earlier}', { earlier: against })}</p>
      )}
      {note && <p className="max-w-64 whitespace-normal text-mu">{note}</p>}
      {opens && <p className="chart-tip-opens">{opens.text}</p>}
    </>
  );
}

/** The same in one sentence, for a screen reader. */
export function tipSentence({ title, rows, note, opens }: TipText): string {
  const values = rows.map(({ name, value, change }) =>
    [rows.length > 1 ? `${name} ${value}` : value, change && `(${change})`]
      .filter(Boolean)
      .join(' '),
  );
  return [
    `${title}: ${values.join(', ')}`,
    note,
    opens && tc('key', 'Enter: {action}', { action: opens.text }),
  ]
    .filter(Boolean)
    .join('. ');
}

/** "+2 sets", "\u22120.4 kg": an amount against the one before, in the words of the value. */
export function changeText(
  now: number | null | undefined,
  before: number | null | undefined,
  format: (value: number) => string,
): string | null {
  if (now === null || now === undefined || before === null || before === undefined) return null;
  const text = format(Math.abs(now - before));
  if (text === format(0)) return '\u00b10';
  return `${now > before ? '+' : '\u2212'}${text}`;
}

/** In place of a chart that has nothing to draw: one line where it would begin. */
export function ChartEmpty({ children }: { children: ReactNode }) {
  return <p className="py-3 text-sm text-mu">{children}</p>;
}
