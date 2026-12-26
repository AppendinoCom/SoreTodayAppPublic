import type { PartRow } from '../../../wellness/readinessText';
import { fixed } from '../../../wellness/words';
import { t } from '../../../text/text';

/**
 * What a score is made of: each part with its share, what it was measured as, a bar of its points
 * and what it adds, and the sum below.
 */
export function PartRows({
  parts,
  color,
  sum,
  score,
}: {
  parts: readonly PartRow[];
  color: (part: PartRow) => string;
  sum: string;
  score: number;
}) {
  return (
    <>
      <ul>
        {parts.map((part) => (
          <li
            key={part.key}
            className="grid grid-cols-[minmax(0,1fr)_2.5rem] items-center gap-x-4 gap-y-1.5 border-b border-line py-2.5 text-sm sm:grid-cols-[minmax(0,1fr)_8rem_2.5rem_4.5rem]"
          >
            <span className="min-w-0">
              <span className="font-medium">{part.name}</span>
              <span className="ml-2 text-xs text-mu">× {part.weight}</span>
              {part.value && <span className="block text-[13px] text-mu">{part.value}</span>}
            </span>
            <span className="order-last col-span-2 h-1.5 overflow-hidden rounded-full bg-seg sm:order-none sm:col-span-1">
              <span
                className="block h-full rounded-full"
                style={{
                  width: `${Math.min(100, Math.max(0, part.points))}%`,
                  background: color(part),
                }}
              />
            </span>
            <span className="text-right font-semibold tabular-nums">{Math.round(part.points)}</span>
            <span className="hidden text-right text-xs tabular-nums text-mu sm:block">
              {t('adds {points}', { points: fixed(part.adds) })}
            </span>
          </li>
        ))}
      </ul>
      <p className="flex items-baseline justify-between gap-4 py-2.5 text-sm">
        <span className="text-mu tabular-nums">{sum}</span>
        <span className="font-semibold tabular-nums">= {score}</span>
      </p>
    </>
  );
}
