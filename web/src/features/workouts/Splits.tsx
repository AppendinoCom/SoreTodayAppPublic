import type { WorkoutExercise } from '../../api/types';
import { splitsOf } from '../../cardio/splits';
import { cn } from '../../ui/cn';
import { t } from '../../text/text';

/** From so many on they stand in two columns where there is room. */
const LONG = 8;

/** Time and pace of every kilometre or mile, for an outing recorded with GPS on the phone. */
export function Splits({ row }: { row: Pick<WorkoutExercise, 'sets'> }) {
  const splits = splitsOf(row.sets);
  if (splits.length === 0) return null;
  return (
    <div className="mt-4 text-[13px] tabular-nums">
      <h4 className="border-b border-line pb-1 text-xs text-mu">{t('Splits')}</h4>
      <ul className={cn('max-w-md', splits.length > LONG && 'gap-x-10 lg:max-w-3xl lg:columns-2')}>
        {splits.map(({ label, time, pace }) => (
          <li
            key={label}
            className="flex break-inside-avoid items-baseline border-b border-line py-1.5"
          >
            <span className="flex-1 text-mu">{label}</span>
            <span className="font-medium">{time}</span>
            <span className="w-28 text-right text-mu">{pace}</span>
          </li>
        ))}
      </ul>
    </div>
  );
}
