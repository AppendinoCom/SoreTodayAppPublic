import { Trophy } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { WorkoutSummary } from '../../../api/types';
import { useClientPlace } from '../../../coaching/clientPlace';
import { formatNumber } from '../../../lib/format';
import { useUnits } from '../../../stats/useStats';
import { muscleName } from '../../../stats/words';
import { SectionCard } from '../../../ui/States';
import { newBests } from './summaryView';
import { t } from '../../../text/text';

/** The bests the workout beat, with what they were. */
export function NewBests({ records }: { records: WorkoutSummary['records'] }) {
  const bests = newBests(records, useUnits());
  // The coach's own progress is no place to look at a client's best.
  const isClient = useClientPlace() !== null;
  if (bests.length === 0) return null;
  return (
    <SectionCard title={t('New bests')}>
      <ul className="-my-2 divide-y divide-line" data-testid="new-bests">
        {bests.map((best) => (
          <li key={best.exerciseId} className="flex gap-2.5 py-2 text-sm">
            <Trophy size={15} className="mt-0.5 shrink-0 text-am" aria-hidden />
            <div className="min-w-0 flex-1">
              {isClient ? (
                <p className="truncate font-medium">{best.name}</p>
              ) : (
                <Link
                  to={`/progress/exercises/${encodeURIComponent(best.exerciseId)}`}
                  className="block truncate font-medium hover:underline"
                >
                  {best.name}
                </Link>
              )}
              <dl className="mt-0.5 text-[13px]">
                {best.records.map(({ kind, label, value, before }) => (
                  <div key={kind} className="flex justify-between gap-3">
                    <dt className="text-mu">{label}</dt>
                    <dd className="text-right tabular-nums">
                      {value}{' '}
                      {before && <span className="text-mu">{t('was {before}', { before })}</span>}
                    </dd>
                  </div>
                ))}
              </dl>
            </div>
          </li>
        ))}
      </ul>
    </SectionCard>
  );
}

/** How many sets each muscle got, those that only helped at their share. */
export function MuscleSets({ muscles }: { muscles: WorkoutSummary['muscles'] }) {
  if (muscles.length === 0) return null;
  return (
    <SectionCard title={t('Sets by muscle')}>
      <ul className="-my-2 divide-y divide-line" data-testid="muscle-sets">
        {muscles.map(({ muscle, sets, direct_sets: direct, indirect_sets: indirect }) => (
          <li key={muscle} className="flex items-baseline gap-3 py-1.5 text-sm">
            <span className="min-w-0 flex-1 truncate">{muscleName(muscle)}</span>
            <span className="text-xs text-mu">
              {[
                direct > 0 && t('{direct} direct', { direct }),
                indirect > 0 && t('{indirect} indirect', { indirect }),
              ]
                .filter(Boolean)
                .join(' · ')}
            </span>
            <span className="w-8 text-right font-medium tabular-nums">{formatNumber(sets)}</span>
          </li>
        ))}
      </ul>
    </SectionCard>
  );
}
