import { useState } from 'react';
import type { RunDay, RunDays } from '../../api/types';
import { lowerUnit } from '../../editor/planUnit';
import { StartButton } from '../../live/start/StartButton';
import { ResumeAndStart } from '../../programs/ResumeButtons';
import { dayNameOf, type useRunSkips } from '../../programs/runSkips';
import { isWaiting } from '../../programs/runWaits';
import { Menu, type MenuItem } from '../../ui/Menu';
import type { StatusTone } from '../../ui/Status';
import { t } from '../../text/text';

export const DAY_STATUS: Record<RunDay['status'], { label: string; tone: StatusTone }> = {
  rest: { label: t('Rest day'), tone: 'quiet' },
  planned: { label: t('Planned'), tone: 'quiet' },
  up_next: { label: t('Up next'), tone: 'ac' },
  in_progress: { label: t('In progress'), tone: 'warn' },
  done: { label: t('Done'), tone: 'ok' },
  skipped: { label: t('Skipped'), tone: 'quiet' },
};

const isOpen = (day: RunDay) =>
  day.status === 'planned' || day.status === 'up_next' || day.status === 'in_progress';

/** Starts the day; a program that waits is set going first, but for a day begun already. */
function StartDay({ run, day }: { run: RunDays; day: RunDay }) {
  const programId = run.program_id;
  const request = {
    ...{ from: 'day' as const, programId, week: day.week_number, dayId: day.day_id },
  };
  if (isWaiting(run) && day.status !== 'in_progress')
    return <ResumeAndStart {...{ programId, request }} startsOn={run.starts_on} />;
  return <StartButton request={request} label={t('Start')} className="btn btn-secondary btn-sm" />;
}

type Skips = ReturnType<typeof useRunSkips>;

/** What the menu of an open day offers besides Start. */
function dayMenu(day: RunDay, week: RunDay[], skips: Skips, run: Work): MenuItem[] {
  // "The rest of the week" is offered once, on its first open day.
  const restOpen = week.slice(week.indexOf(day)).filter(isOpen);
  const offersRest = week.find(isOpen) === day && restOpen.length > 1;
  return [
    ...(day.status === 'planned'
      ? [{ label: t('Train this day next'), onSelect: () => run(() => skips.moveNext(day)) }]
      : []),
    { label: t('Skip'), onSelect: () => run(() => skips.skip(day, 'day')) },
    ...(offersRest
      ? [
          {
            label: t('Skip the rest of the {word, select, cycle{cycle} other{week}}', {
              word: lowerUnit(skips.unit),
            }),
            onSelect: () => run(() => skips.skip(day, 'rest_of_week')),
          },
        ]
      : []),
  ];
}

type Work = (work: () => Promise<unknown>) => void;

interface DayActionsProps {
  run: RunDays;
  day: RunDay;
  week: RunDay[];
  skips: Skips;
}

/** Starting an open day and what else can be done with it; a skipped one can be taken back. */
export function DayActions({ run, day, week, skips }: DayActionsProps) {
  const [busy, setBusy] = useState(false);
  const work: Work = (job) => {
    setBusy(true);
    void job().finally(() => setBusy(false));
  };
  if (day.status === 'skipped') {
    return (
      <button
        type="button"
        className="btn btn-secondary btn-sm"
        disabled={busy}
        onClick={() => work(() => skips.moveNext(day))}
      >
        {t('Do it anyway')}
      </button>
    );
  }
  if (!isOpen(day)) return null;
  return (
    <span className="flex items-center gap-1">
      <StartDay run={run} day={day} />
      {day.status !== 'in_progress' && (
        <Menu
          label={t('Options of {name}', { name: dayNameOf(day) })}
          items={dayMenu(day, week, skips, work)}
        />
      )}
    </span>
  );
}
