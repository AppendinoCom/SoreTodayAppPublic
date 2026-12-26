import { ChevronLeft, ChevronRight, Plus } from 'lucide-react';
import { Link } from 'react-router-dom';
import { addDays, formatMonthDay } from '../../lib/format';
import { PageHeader } from '../../ui/States';
import { newItemPath } from './planWeek';
import { t } from '../../text/text';

interface HeaderProps {
  /** The day a new item starts on; null while a coach manages the plan. */
  newDay: string | null;
  /** Whether planning an activity is what the page is for now, not the planner's proposal. */
  isMain: boolean;
  onShift: (days: number) => void;
  onToday: () => void;
}

function WeekControls({ newDay, isMain, onShift, onToday }: HeaderProps) {
  return (
    <>
      <div className="flex items-center gap-1 rounded-2xl border border-bd bg-card p-1 lg:border-0 lg:bg-transparent lg:p-0">
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Previous week')}
          onClick={() => onShift(-7)}
        >
          <ChevronLeft size={16} />
        </button>
        <button type="button" className="btn btn-ghost btn-sm" onClick={onToday}>
          {t('This week')}
        </button>
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Next week')}
          onClick={() => onShift(7)}
        >
          <ChevronRight size={16} />
        </button>
      </div>
      {newDay && (
        <Link className={isMain ? 'btn btn-primary' : 'btn btn-secondary'} to={newItemPath(newDay)}>
          <Plus size={15} /> {t('Plan an activity')}
        </Link>
      )}
    </>
  );
}

export function WeekPlanHeader({ weekStart, ...controls }: HeaderProps & { weekStart: string }) {
  return (
    <PageHeader
      overline={`${formatMonthDay(weekStart)} – ${formatMonthDay(addDays(weekStart, 6))}`}
      title={t('Weekly plan')}
      actions={<WeekControls {...controls} />}
    />
  );
}
