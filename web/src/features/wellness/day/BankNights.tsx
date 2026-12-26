import { formatMonthDay } from '../../../lib/format';
import { cn } from '../../../ui/cn';
import type { BankNight } from '../../../wellness/sleepText';
import { t } from '../../../text/text';

/** A night over the goal goes up from the line, one under it down. */
function Bar({ night }: { night: BankNight }) {
  const { minutes, share, opacity } = night;
  if (minutes === null) return null;
  const isOver = minutes >= 0;
  return (
    <span
      className={cn(
        'absolute inset-x-[18%] min-h-[2px]',
        isOver ? 'bottom-1/2 rounded-t-[3px] bg-pu' : 'top-1/2 rounded-b-[3px] bg-am',
      )}
      style={{ height: `${50 * share}%`, opacity }}
    />
  );
}

/** Each night of the sleep bank against the goal, newest on the right, fainter as it counts less. */
export function BankNights({ nights }: { nights: readonly BankNight[] }) {
  if (nights.length === 0) return null;
  return (
    <div className="max-w-md pb-3" data-testid="bank-nights">
      <div className="relative flex h-16" aria-hidden>
        <span className="absolute inset-x-0 top-1/2 border-t border-line" />
        {nights.map((night) => (
          <span key={night.day} className="relative flex-1">
            <Bar night={night} />
          </span>
        ))}
      </div>
      <ol className="flex pt-1 text-center text-xs tabular-nums text-mu">
        {nights.map(({ day, text }) => (
          <li key={day} className="flex-1" title={formatMonthDay(day)}>
            <span className="sr-only">{formatMonthDay(day)}: </span>
            {text}
          </li>
        ))}
      </ol>
      <p className="pt-1.5 text-xs text-mu">
        {t(
          'Minutes against your goal, newest on the right. Recent nights count most; a debt is paid back over several nights.',
        )}
      </p>
    </div>
  );
}
