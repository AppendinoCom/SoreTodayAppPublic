import { CalendarCheck, Play } from 'lucide-react';
import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { SmartProposal } from '../../api/types';
import { livePath } from '../../live/types';
import type { PlanNames } from '../../programs/plannedName';
import { NoticeLine } from '../../ui/NoticeLine';
import { adviceText, dayWord, plannedTitle } from './smartText';
import type { Asked } from './smartWish';
import { t } from '../../text/text';

/** A workout is going on: there is nothing to put together until it is over. */
export function InProgress({ workoutId }: { workoutId: string }) {
  return (
    <div>
      <h2 className="text-section-title">{t('Workout in progress')}</h2>
      <p className="mt-1 text-body-sm text-mu">{t('Finish it before you start another one.')}</p>
      <Link to={livePath(workoutId)} className="btn btn-primary mt-4">
        <Play size={15} aria-hidden /> {t('Continue workout')}
      </Link>
    </div>
  );
}

interface DayProps {
  proposal: SmartProposal;
  names: PlanNames;
  /** The workout of a later day is looked at. */
  isShown: boolean;
  onShow: (isShown: boolean) => void;
  onAsk: (change: Partial<Asked>) => void;
}

const quiet = 'btn btn-secondary btn-sm';

/** Today is trained: what comes next, and the two ways on from here. */
export function LaterDay({ proposal, names, isShown, onShow, onAsk }: DayProps) {
  const { advice, today } = proposal;
  const when = dayWord(advice.day, today);
  const next =
    advice.planned &&
    t('Next: {workout} · {when}.', {
      workout: plannedTitle(advice.planned, names),
      when,
    });
  const actions: ReactNode = (
    <>
      <button type="button" className={quiet} onClick={() => onShow(!isShown)}>
        {isShown ? t('Hide it') : t('See the workout for {when}', { when })}
      </button>
      <button type="button" className={quiet} onClick={() => onAsk({ againToday: true })}>
        {t('Train again today')}
      </button>
    </>
  );
  return (
    <NoticeLine icon={CalendarCheck} actions={actions} ruled={isShown}>
      {adviceText(proposal, names.catalogue)} {next}
    </NoticeLine>
  );
}

/** A second session on a day already trained. */
export function AgainToday({ proposal, onAsk }: Pick<DayProps, 'proposal' | 'onAsk'>) {
  const when = dayWord(proposal.advice.day, proposal.today);
  return (
    <NoticeLine
      icon={CalendarCheck}
      ruled
      actions={
        <button type="button" className={quiet} onClick={() => onAsk({ againToday: false })}>
          {t('Plan it for {when} instead', { when })}
        </button>
      }
    >
      <span className="font-medium">{t('Second session today.')}</span>{' '}
      {t('Muscles you trained earlier today give way to the others, unless you pick them.')}
    </NoticeLine>
  );
}
