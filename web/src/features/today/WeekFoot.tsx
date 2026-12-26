import { Link } from 'react-router-dom';
import type { BodyRecovery } from '../../api/types';
import { todayString } from '../../lib/format';
import { musclePath } from '../../stats/opens';
import { useStats } from '../../stats/useStats';
import { cn } from '../../ui/cn';
import { recoveringOf } from './weekNotes';
import { t } from '../../text/text';

/** The muscles that still recover; nothing while every one is ready. */
function Recovering() {
  const recovery = useStats<BodyRecovery>('/v1/stats/recovery');
  const muscles = recovery.data ? recoveringOf(recovery.data, todayString()) : [];
  if (muscles.length === 0) return null;
  return (
    <p>
      {t('Recovering:')}{' '}
      {muscles.map(({ muscle, name, ready }, index) => (
        <span key={muscle}>
          {index > 0 && ', '}
          <Link to={musclePath(muscle)} className="text-tx hover:underline">
            {name}
          </Link>{' '}
          ({ready})
        </span>
      ))}
    </p>
  );
}

/** Under the days of the week: what they add up to, and which muscles still recover. */
export function WeekFoot({ sum, className }: { sum: string | null; className?: string }) {
  return (
    <div
      className={cn(
        'flex flex-wrap justify-between gap-x-6 gap-y-1 text-[13px] text-mu',
        className,
      )}
    >
      {sum && <p className="tabular-nums">{sum}</p>}
      <Recovering />
    </div>
  );
}
