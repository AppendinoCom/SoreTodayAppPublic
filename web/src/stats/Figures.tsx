import type { ReactNode } from 'react';
import { cn } from '../ui/cn';

/** How a change is meant: good or bad only where that is known, else plain; `ink` as the text. */
export type ChangeTone = 'good' | 'bad' | 'plain' | 'ink';

const TONE: Record<ChangeTone, string> = {
  good: 'text-gr',
  bad: 'text-am',
  plain: 'text-mu',
  ink: '',
};

export function Change({ tone = 'plain', children }: { tone?: ChangeTone; children: ReactNode }) {
  return <span className={cn('whitespace-nowrap tabular-nums', TONE[tone])}>{children}</span>;
}

/** Green for a change up, amber for one down: for what is better when it grows. */
export const growthTone = (change: number, still = 0.005): ChangeTone =>
  Math.abs(change) < still ? 'plain' : change > 0 ? 'good' : 'bad';

export interface Figure {
  key: string;
  label: string;
  value: ReactNode;
  /** Under the value: the change, a date, what it is of. */
  detail?: ReactNode;
}

/** The main numbers of a page in one row: what, how much, and one quiet line. */
export function Figures({ items, className }: { items: readonly Figure[]; className?: string }) {
  return (
    <dl
      className={cn(
        'grid grid-cols-2 gap-x-6 gap-y-5 sm:grid-cols-3 lg:flex lg:flex-wrap lg:gap-x-12',
        className,
      )}
    >
      {items.map((item) => (
        <div key={item.key} className="min-w-0">
          <dt className="truncate text-xs text-mu">{item.label}</dt>
          <dd className="text-[19px] font-semibold leading-snug tabular-nums lg:text-figure">
            {item.value}
          </dd>
          {item.detail && <dd className="mt-0.5 truncate text-xs text-mu">{item.detail}</dd>}
        </div>
      ))}
    </dl>
  );
}
