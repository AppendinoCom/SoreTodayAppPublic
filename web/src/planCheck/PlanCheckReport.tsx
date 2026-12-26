import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { PlanCheck } from '../api/types';
import { PageColumns } from '../ui/PageColumns';
import { CheckCounts, EMPTY_TEXT } from './CheckHeadline';
import { checkedForText } from './checkText';
import { FindingList, OnTarget } from './FindingList';
import { MuscleSets } from './MuscleSets';
import { MusclesByDay } from './MusclesByDay';
import type { OpenPlace } from './PlaceLink';
import { PlannedFigure } from './PlannedFigure';
import { Balance, Movements, RepRanges, SessionTimes } from './WeekShares';
import { WeekStrip } from './WeekStrip';
import { t } from '../text/text';

/** The counts, who the plan is checked for, and what this check is of or cannot say. */
function Headline({ check, note }: { check: PlanCheck; note?: string | undefined }) {
  const isSession = check.subject.kind === 'routine';
  return (
    <div className="mb-5 space-y-1.5 lg:mb-6">
      {check.is_empty ? <p>{EMPTY_TEXT}</p> : <CheckCounts check={check} />}
      <p className="text-[13px] text-mu">
        {checkedForText(check.checked_for)}.{' '}
        <Link to="/profile/profile" className="link">
          {t('Change goal')}
        </Link>
      </p>
      {note && <p className="text-[13px] text-mu">{note}</p>}
      {isSession && !check.is_empty && (
        <p className="max-w-[80ch] text-[13px] text-mu">
          {t(
            'This is one session. Weekly checks need a whole week: put the routine in your week plan or a program to see them.',
          )}
        </p>
      )}
    </div>
  );
}

/**
 * A plan checked against the lifter's goal in full: what to look at and how to fix it, the checks
 * on target and one week laid out, the first normal one to begin with.
 */
export function PlanCheckReport({
  check,
  opens,
  note,
}: {
  check: PlanCheck;
  opens: OpenPlace;
  note?: string | undefined;
}) {
  const [asked, setAsked] = useState<number | null>(null);
  const { weeks } = check;
  const number = asked ?? check.shown_week;
  const week = weeks.find((each) => each.week_number === number) ?? weeks[0];
  if (check.is_empty || !week) return <Headline check={check} note={note} />;
  const isSession = check.subject.kind === 'routine';
  const about = weeks.length > 1 ? t('week {week}', { week: week.week_number }) : undefined;
  return (
    <>
      <Headline check={check} note={note} />
      <PageColumns
        main={
          <>
            <FindingList check={check} opens={opens} />
            {weeks.length > 1 && (
              <WeekStrip weeks={weeks} picked={week.week_number} onPick={setAsked} />
            )}
            <MuscleSets {...{ week, check, opens, about }} />
            {!isSession && <MusclesByDay {...{ week, check, about }} />}
          </>
        }
        aside={
          <div className="grid items-start gap-4 lg:gap-x-10 lg:gap-y-8 lg:max-wide:grid-cols-2">
            <OnTarget check={check} />
            {!isSession && <PlannedFigure week={week} check={check} />}
            {!isSession && <Balance week={week} />}
            <Movements week={week} />
            {!isSession && <RepRanges week={week} />}
            <SessionTimes week={week} check={check} />
          </div>
        }
      />
    </>
  );
}
