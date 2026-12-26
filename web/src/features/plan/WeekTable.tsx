import { ArrowUpDown, Plus } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { DayNote, WeekPlan, WeekPlanDay } from '../../api/types';
import { DayNoteLine } from '../../coaching/DayNoteCard';
import { formatDay } from '../../lib/format';
import { DayProposal } from '../../programs/DayProposal';
import { Menu } from '../../ui/Menu';
import { cn } from '../../ui/cn';
import { useDesktop } from '../../ui/useDesktop';
import { ProgramDayItem } from './ProgramDayItem';
import { WeekItem } from './WeekItem';
import { itemMenu, swapMenu, type WeekMenuActions } from './itemMenu';
import type { PlanWords } from './planText';
import { newItemPath } from './planWeek';
import { useItemDrag, type ItemDrag } from './useItemDrag';
import { didText, forecastText } from './weekText';
import { t } from '../../text/text';

interface TableProps {
  week: WeekPlan;
  notes: readonly DayNote[];
  words: PlanWords;
  /** Null for who only reads the plan. */
  actions: WeekMenuActions | null;
}

function DayName({ day, isToday }: { day: string; isToday: boolean }) {
  return (
    <h3
      className={cn(
        'py-1.5 text-[15px] font-semibold lg:text-[13.5px] lg:font-normal',
        isToday && 'text-acd lg:font-medium',
      )}
    >
      {formatDay(day)}
      {isToday && <span className="font-normal"> · {t('Today')}</span>}
    </h3>
  );
}

/** Planning on the day and trading it for another one. */
function DayActions({
  day,
  week,
  actions,
}: {
  day: string;
  week: WeekPlan;
  actions: WeekMenuActions;
}) {
  const swaps = swapMenu(day, week, actions);
  return (
    <div className="col-start-2 row-start-1 flex items-start justify-end lg:col-start-3 wide:col-start-4">
      {swaps.length > 0 && (
        <Menu label={t('Swap {day} with another day', { day: formatDay(day) })} items={swaps}>
          <ArrowUpDown size={15} />
        </Menu>
      )}
      {day >= week.today && (
        <Link
          to={newItemPath(day)}
          className="btn btn-ghost btn-icon"
          aria-label={t('Plan an activity on {day}', { day: formatDay(day) })}
          title={t('Plan an activity')}
        >
          <Plus size={15} />
        </Link>
      )}
    </div>
  );
}

/** What the day holds, item by item; what was done on a day that had no plan. */
function DayPlan({
  plan,
  week,
  notes,
  words,
  actions,
  drag,
}: TableProps & { plan: WeekPlanDay; drag: ItemDrag }) {
  const { program_day: programDay } = plan;
  const isEmpty = plan.items.length === 0 && programDay === null && didText(plan) === null;
  // One at a time, as the app asks: an answer can change what the others say.
  const [proposal] = week.proposals;
  return (
    <div className="col-span-2 min-w-0 lg:col-span-1 lg:col-start-2 lg:row-start-1">
      {notes.map((note) => (
        <DayNoteLine key={note.id} note={note} />
      ))}
      {actions && proposal?.day === plan.day && (
        <DayProposal proposal={proposal} today={week.today} className="py-1.5" />
      )}
      <ul>
        {programDay && <ProgramDayItem at={programDay} isToday={plan.day === week.today} />}
        {plan.items.map((item) => (
          <WeekItem
            key={item.id}
            item={item}
            week={week}
            words={words}
            menu={actions ? itemMenu(item, week, actions) : []}
            drag={drag}
            readOnly={actions === null}
          />
        ))}
      </ul>
      {isEmpty && <p className="py-1.5 text-[13px] text-mu">{t('Nothing planned')}</p>}
    </div>
  );
}

function DayRow({ plan, ...props }: TableProps & { plan: WeekPlanDay; drag: ItemDrag }) {
  const { week, actions, drag } = props;
  const { day } = plan;
  const desktop = useDesktop();
  const body = didText(plan) ?? forecastText(plan);
  return (
    <section
      aria-label={formatDay(day)}
      className={cn(
        'grid grid-cols-[minmax(0,1fr)_auto] gap-x-3',
        desktop ? 'border-b border-line py-1.5' : 'card p-3.5',
        'lg:grid-cols-[124px_minmax(0,1fr)_64px] lg:gap-x-5 wide:grid-cols-[124px_minmax(0,1fr)_216px_64px]',
        drag.over === day && 'bg-seg lg:bg-hover',
      )}
      {...drag.day(day)}
    >
      <DayName day={day} isToday={day === week.today} />
      <DayPlan plan={plan} {...props} />
      {body && (
        <p className="col-span-2 pb-1 pt-0.5 text-xs text-mu lg:col-span-1 lg:col-start-2 lg:text-[12.5px] wide:col-start-3 wide:row-start-1 wide:py-1.5">
          {body}
        </p>
      )}
      {actions && <DayActions day={day} week={week} actions={actions} />}
    </section>
  );
}

/** The week as a table of its days: what each holds and why, and how the body will be for it. */
export function WeekTable({ notes, ...props }: TableProps) {
  const { week, actions } = props;
  const drag = useItemDrag(week, (id, to) => actions?.change({ type: 'move', id, to }));
  return (
    <div className="space-y-3 lg:space-y-0 lg:border-t lg:border-line">
      {week.days.map((plan) => (
        <DayRow
          key={plan.day}
          plan={plan}
          notes={notes.filter((note) => note.day === plan.day)}
          drag={drag}
          {...props}
        />
      ))}
    </div>
  );
}
