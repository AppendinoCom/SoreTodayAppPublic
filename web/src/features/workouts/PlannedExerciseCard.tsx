import { Plus } from 'lucide-react';
import type { ReactNode } from 'react';
import { SectionCard } from '../../ui/States';
import type { PlannedExercise } from './plannedExercises';
import { DayNote } from './summary/DayNote';
import { t } from '../../text/text';

/** An exercise of the plan with nothing logged yet: its target and a way to log the first set. */
export function PlannedExerciseCard({
  planned,
  exerciseName,
  note,
  menu,
  onLogSet,
}: {
  planned: PlannedExercise;
  exerciseName: string;
  note: string | undefined;
  menu: ReactNode;
  /** Null where the workout is only read. */
  onLogSet: (() => void) | null;
}) {
  return (
    <SectionCard
      title={exerciseName}
      description={
        planned.target === '' ? t('Planned') : t('Planned · {target}', { target: planned.target })
      }
      actions={
        onLogSet && (
          <>
            <button type="button" className="btn btn-secondary btn-sm" onClick={onLogSet}>
              <Plus size={14} /> {t('Log set')}
            </button>
            {menu}
          </>
        )
      }
    >
      <p className="text-sm text-mu">
        {onLogSet ? t('No sets logged yet.') : t('No sets logged.')}
      </p>
      <DayNote text={note} />
    </SectionCard>
  );
}
