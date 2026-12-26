import { StartButton } from '../../live/start/StartButton';
import { adaptedStart, isSameTraining } from '../../live/start/startRequest';
import { useRunningWorkout } from '../../live/useLiveWorkout';
import { adaptedText, useAdaptedDay } from '../../smart/adaptedDay';
import { AdaptedSwaps } from '../../smart/AdaptedSwaps';
import type { AdaptedDay } from '../../api/types';
import { HomeLinks } from './HomeLinks';
import type { ProgramToday, UpNext } from './homeView';
import { ResumeButton } from '../../programs/ResumeButtons';
import { NextCycleButton } from '../../programs/RunControls';
import { SkipDayButton } from './LeftoverQuestion';
import { SomethingElse } from './SomethingElse';
import { t } from '../../text/text';

/** The program day made fit for the gym the lifter is in, for today only. */
function AdaptedOffer({ day, isMain }: { day: AdaptedDay; isMain: boolean }) {
  // A program that waits has its day offered too, also where the gym can do all of it.
  const isAdapted = day.swaps.length > 0;
  return (
    <section aria-label={t('Adapted day')} className="mt-6">
      <h3 className="text-sm font-semibold">
        {isAdapted ? t('Today’s program day, adapted to this gym') : t('Only this day')}
      </h3>
      <p className="mb-3 mt-0.5 text-sm text-mu">{adaptedText(day)}</p>
      {isAdapted && <AdaptedSwaps day={day} />}
      <div className="mt-3">
        <StartButton
          request={adaptedStart(day)}
          label={isAdapted ? t('Start adapted day') : t('Start only this day')}
          className={isMain ? 'btn btn-primary' : 'btn btn-secondary'}
        />
      </div>
    </section>
  );
}

/** Setting a program that waits going again, or running one that is done once more. */
function RunLead({ waiting, done, start }: Pick<UpNext, 'waiting' | 'done' | 'start'>) {
  return (
    <>
      {waiting && start === null && <ResumeButton {...waiting} />}
      {done && <NextCycleButton {...done} />}
    </>
  );
}

/** What can be done with the training Home leads with, and the same day for another gym. */
export function LeadActions({ next, program }: { next: UpNext; program: ProgramToday | null }) {
  const offered = useAdaptedDay(next.programDay);
  const running = useRunningWorkout();
  const { start } = next;
  // Once begun, the day is only to be gone on with.
  const isBegun = Boolean(start && running && isSameTraining(start, running));
  const day = isBegun ? null : offered;
  // With the offer in sight Start means the day as it is planned; nothing is left to ask.
  const request = start?.from === 'day' && day ? { ...start, asPlanned: true } : start;
  return (
    <>
      <div className="mt-4 flex flex-wrap items-center gap-2">
        {request && <StartButton request={request} />}
        <RunLead {...next} />
        <HomeLinks links={next.links} />
        {next.skippable && program && <SkipDayButton program={program} />}
        {!isBegun && (
          <SomethingElse instead={start === null ? null : next.title} isRest={next.rest !== null} />
        )}
      </div>
      {day && <AdaptedOffer day={day} isMain={start === null && !next.waiting} />}
    </>
  );
}
