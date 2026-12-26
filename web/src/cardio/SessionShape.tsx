import { formatClock } from '../lib/format';
import { cn } from '../ui/cn';
import { PART_COLOR, PART_LABEL, zoneLabel } from './labels';
import type { CardioSession } from './types';
import { t } from '../text/text';

/**
 * The shape of a session: a bar per part, as wide as it is long and as high as its zone, in the
 * colour of what it is.
 */
export function SessionShape({
  parts,
  height = 56,
  at,
  className,
}: {
  parts: readonly Omit<CardioSession['parts'][number], 'block'>[];
  height?: number;
  /** The part being done: those after it stand back. */
  at?: number;
  className?: string;
}) {
  if (parts.length === 0) return null;
  const gap = parts.length > 40 ? 'gap-px' : 'gap-0.5';
  return (
    <div
      role="img"
      aria-label={t('{count, plural, one{{count} parts} other{{count} parts}} of the session', {
        count: parts.length,
      })}
      className={cn('flex items-end overflow-hidden', gap, className)}
      style={{ height }}
    >
      {parts.map((part, index) => (
        <span
          key={index}
          title={`${PART_LABEL[part.kind]} · ${formatClock(part.seconds)} · ${zoneLabel(part.zone_from, part.zone_to)}`}
          className={cn('min-w-px rounded-[2px]', PART_COLOR[part.kind])}
          style={{
            flex: `${Math.max(1, part.seconds)} 1 0`,
            opacity: at === undefined || index < at ? 1 : index === at ? 0.6 : 0.22,
            height: `${(0.3 + (0.7 * part.zone_to) / 5) * 100}%`,
          }}
        />
      ))}
    </div>
  );
}
