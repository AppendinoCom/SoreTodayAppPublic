import { Link } from 'react-router-dom';
import type { WeekPlanDay } from '../../api/types';
import { StartButton } from '../../live/start/StartButton';
import { programPlanPath } from '../../programs/paths';
import { Status } from '../../ui/Status';
import { t } from '../../text/text';

type ProgramDay = NonNullable<WeekPlanDay['program_day']>;

/** The day of the followed program in a week nobody planned: today's is started from here. */
export function ProgramDayItem({ at, isToday }: { at: ProgramDay; isToday: boolean }) {
  const { program_id: programId, week_number: week, day_id: dayId, name } = at;
  const page = programPlanPath(programId, week, dayId);
  return (
    <li className="flex items-start gap-x-3 py-1.5">
      <Status tone="ac" className="mt-0.5 w-[74px] shrink-0 text-xs lg:mt-px">
        {t('Strength')}
      </Status>
      <div className="min-w-0 flex-1 basis-0">
        <p className="text-[15px] font-medium leading-snug [overflow-wrap:anywhere] lg:text-[13.5px]">
          <Link to={page} className="hover:underline">
            {name}
          </Link>
        </p>
        <p className="mt-0.5 text-xs text-mu lg:text-[12.5px]">
          {isToday ? t('Up next in your program.') : t('Your program trains on this day.')}
        </p>
      </div>
      {isToday && (
        <StartButton
          request={{ from: 'day', programId, week, dayId }}
          label={t('Start')}
          className="btn btn-secondary btn-sm"
        />
      )}
    </li>
  );
}
