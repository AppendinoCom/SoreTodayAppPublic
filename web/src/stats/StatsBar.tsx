import type { ReactNode } from 'react';
import type { StatsPeriod } from '../api/types';
import { Segmented } from '../ui/Segmented';
import { cn } from '../ui/cn';
import { useDesktop } from '../ui/useDesktop';
import { periodOptions, periodText } from './period';
import { ProgressTabs } from './ProgressTabs';
import { usePeriod } from './useStats';

/**
 * Over every page of statistics: the parts of Progress on the left, the period of the whole page
 * on the right, and under them the dates it means and what it is compared with.
 */
export function StatsBar({
  dates,
  isLoading = false,
  tabs = 'always',
  start,
  periods,
}: {
  dates: StatsPeriod | undefined;
  /** The next answer is on its way: what the page shows is still the one before. */
  isLoading?: boolean;
  /** `desktop`: the phone has another way to the parts on this page. */
  tabs?: 'always' | 'desktop' | 'none';
  /** The parts of a page outside Progress, in place of its tabs. */
  start?: ReactNode;
  /** A choice of periods of the page's own. */
  periods?: ReactNode;
}) {
  const { period, setPeriod } = usePeriod();
  const desktop = useDesktop();
  return (
    <div className="mb-5 lg:mb-6">
      <div className="flex flex-wrap items-end gap-x-8 gap-y-3 lg:border-b lg:border-line">
        {tabs !== 'none' && <ProgressTabs className={cn(tabs === 'desktop' && 'max-lg:hidden')} />}
        {start}
        {periods ?? (
          <Segmented
            options={periodOptions(!desktop)}
            value={period}
            onChange={setPeriod}
            className={cn(
              'w-full max-w-md lg:-mb-px lg:w-auto',
              (tabs !== 'none' || start !== undefined) && 'lg:ml-auto',
            )}
          />
        )}
      </div>
      <p
        className={cn(
          'mt-2 min-h-[1.45em] text-[13px] tabular-nums text-mu',
          isLoading && 'opacity-50',
        )}
        aria-live="polite"
      >
        {dates && periodText(dates)}
      </p>
    </div>
  );
}
