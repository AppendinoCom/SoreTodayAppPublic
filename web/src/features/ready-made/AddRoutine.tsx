import { Link } from 'react-router-dom';
import type { PlanDayView } from '../../planView/planDay';
import { Status } from '../../ui/Status';
import { addedLink } from './addWords';
import type { Added } from './useCatalogPlan';
import { t } from '../../text/text';

/** Adding routines of a folder one at a time. */
interface RoutineAdding {
  /** What is being added now; every button waits for it. */
  adding: string | null;
  added: Added | null;
  /** Adds the routine alone. */
  onAdd: (routineId: string) => void;
}

/** Adds one routine, and says in its place that it was added and where it is. */
export function AddRoutine({ day, adding, added, onAdd }: RoutineAdding & { day: PlanDayView }) {
  const link = added?.routineId === day.id ? addedLink(added.result) : null;
  return (
    <>
      <span role="status" className="flex items-baseline gap-3 text-[13px]">
        {link && (
          <>
            <Status tone="ac">{t('Added')}</Status>
            <Link to={link.to} className="link">
              {link.label}
            </Link>
          </>
        )}
      </span>
      <button
        type="button"
        className="btn btn-secondary btn-sm"
        aria-label={
          link ? t('Add again: {name}', { name: day.name }) : t('Add: {name}', { name: day.name })
        }
        disabled={adding !== null}
        onClick={() => onAdd(day.id)}
      >
        {adding === day.id ? t('Adding…') : link ? t('Add again') : t('Add')}
      </button>
    </>
  );
}
