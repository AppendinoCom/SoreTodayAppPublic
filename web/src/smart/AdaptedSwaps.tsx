import { ArrowRight } from 'lucide-react';
import type { AdaptedDay } from '../api/types';
import { ExerciseThumb } from '../catalog/ExercisePicture';
import { swapReason } from './adaptedDay';
import { t } from '../text/text';

/** What changes in the day: each exercise the gym cannot do, what stands in and why. */
export function AdaptedSwaps({ day }: { day: AdaptedDay }) {
  return (
    <ul className="divide-y divide-line border-y border-line" aria-label={t('What changes')}>
      {day.swaps.map((swap) => (
        <li key={swap.slot_id} className="flex items-center gap-3 py-2.5">
          <ExerciseThumb exercise={swap.to ?? swap.from} />
          <span className="min-w-0 flex-1 text-sm">
            <span className="flex flex-wrap items-center gap-x-1.5">
              <span className="text-mu">{swap.from.name}</span>
              {swap.to && (
                <>
                  <ArrowRight size={14} className="shrink-0 text-mu" aria-label={t('becomes')} />
                  <span className="font-medium">{swap.to.name}</span>
                </>
              )}
            </span>
            <span className="block text-xs text-mu">
              {swapReason(day, swap)}
              {swap.to === null && ` ${t('Nothing like it here, so it stays as planned.')}`}
            </span>
          </span>
        </li>
      ))}
    </ul>
  );
}
