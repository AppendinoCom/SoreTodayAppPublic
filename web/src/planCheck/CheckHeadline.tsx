import type { PlanCheck } from '../api/types';
import { cn } from '../ui/cn';
import { Status } from '../ui/Status';
import { countWords } from './checkText';
import { t } from '../text/text';

export const EMPTY_TEXT = t('Add exercises to see how this plan measures up.');

/** How many checks are how: a dot and words for each. */
export function CheckCounts({ check, className }: { check: PlanCheck; className?: string }) {
  if (check.findings.length === 0)
    return (
      <p className={className}>
        <Status tone="ok">{t('Every check is on target.')}</Status>
      </p>
    );
  return (
    <ul className={cn('flex flex-wrap gap-x-4 gap-y-0.5', className)}>
      {countWords(check.counts).map(({ status, text, tone }) => (
        <li key={status}>
          <Status tone={tone}>{text}</Status>
        </li>
      ))}
    </ul>
  );
}
