import { Link } from 'react-router-dom';
import type { WeekPlan, WeekPlanItem } from '../../api/types';
import { StartButton } from '../../live/start/StartButton';
import { useRunningWorkout } from '../../live/useLiveWorkout';
import { statusText } from '../../programs/plannedStatus';
import { Menu, type MenuItem } from '../../ui/Menu';
import { Status, type StatusTone } from '../../ui/Status';
import { cn } from '../../ui/cn';
import { itemStart, itemText, type PlanWords } from './planText';
import { itemPagePath } from './planWeek';
import { readPathOf } from './readPlan';
import type { ItemDrag } from './useItemDrag';
import { addedText, reasonOf } from './weekText';
import { t, tc } from '../../text/text';

const KIND: Record<WeekPlanItem['kind'], { label: string; tone: StatusTone }> = {
  strength: { label: t('Strength'), tone: 'ac' },
  cardio: { label: t('Cardio'), tone: 'bl' },
  rest: { label: tc('day', 'Rest'), tone: 'quiet' },
};

/** The name of an item and what goes after it; one with no name is called by how it is done. */
function titleOf(item: WeekPlanItem, words: PlanWords): { title: string; more: string } {
  const { what, how } = itemText(item, words);
  if (what) return { title: what, more: how };
  return { title: item.kind === 'rest' ? t('Rest day') : how || KIND[item.kind].label, more: '' };
}

/** What became of an item; one being trained right now is neither done nor missed. */
function useStanding(item: WeekPlanItem): { standing: string | null; isMissed: boolean } {
  const running = useRunningWorkout();
  const isRunning = running !== null && running?.id === item.document.workoutId;
  return {
    standing: isRunning ? t('In progress') : statusText(item),
    isMissed: !isRunning && item.status === 'missed',
  };
}

function ItemWords({
  item,
  week,
  words,
}: {
  item: WeekPlanItem;
  week: WeekPlan;
  words: PlanWords;
}) {
  const { title, more } = titleOf(item, words);
  const reason = [addedText(item), reasonOf(item, week)].filter(Boolean).join(' ');
  return (
    <div className="min-w-0 flex-1 basis-0">
      <p className="text-[15px] leading-snug lg:text-[13.5px]">
        <span
          className={cn(
            'font-medium [overflow-wrap:anywhere]',
            item.kind === 'rest' && 'text-mu',
            item.status === 'skipped' && 'text-mu line-through',
          )}
        >
          {title}
        </span>
        {more && <span className="text-mu"> · {more}</span>}
      </p>
      {reason && <p className="mt-0.5 text-xs text-mu lg:text-[12.5px]">{reason}</p>}
    </div>
  );
}

/** An item of the week: what it is, why it is there and where it stands; its name opens it. */
export function WeekItem({
  item,
  week,
  words,
  menu,
  drag,
  readOnly,
}: {
  item: WeekPlanItem;
  week: WeekPlan;
  words: PlanWords;
  /** What can be done with it from here. */
  menu: readonly MenuItem[];
  drag: ItemDrag;
  readOnly: boolean;
}) {
  const { label, tone } = KIND[item.kind];
  const { standing, isMissed } = useStanding(item);
  const name = titleOf(item, words).title;
  const isOpen = item.status === 'today' && standing === null && !item.is_proposed;
  const start = isOpen ? itemStart(item, words, week.today) : null;
  const page = item.is_proposed ? null : readOnly ? readPathOf(item) : itemPagePath(item);
  return (
    <li
      className={cn(
        'relative flex items-start gap-x-3 rounded-[7px] py-1.5 lg:-mx-2 lg:px-2',
        page && 'lg:hover:bg-hover',
        item.can_move && 'lg:cursor-grab',
      )}
      {...drag.item(item)}
    >
      <Status tone={tone} className="mt-0.5 w-[74px] shrink-0 text-xs lg:mt-px">
        {label}
      </Status>
      <ItemWords item={item} week={week} words={words} />
      {page && (
        <Link
          to={page}
          draggable={false}
          className="absolute inset-0 rounded-[inherit]"
          aria-label={readOnly ? t('Open {name}', { name }) : t('Edit {name}', { name })}
        />
      )}
      <div className="relative flex shrink-0 items-center gap-1.5">
        {standing && (
          <span className={cn('text-xs', isMissed ? 'text-am' : 'text-mu')}>{standing}</span>
        )}
        {start && (
          <StartButton request={start} label={t('Start')} className="btn btn-secondary btn-sm" />
        )}
        {menu.length > 0 && (
          <Menu
            label={t('Change {name}', { name })}
            items={menu}
            className="btn btn-ghost btn-icon -my-1"
          />
        )}
      </div>
    </li>
  );
}
