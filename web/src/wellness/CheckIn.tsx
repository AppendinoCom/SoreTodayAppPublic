import { useState } from 'react';
import type { WellnessDay } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { todayString } from '../lib/format';
import { cn } from '../ui/cn';
import { CheckInAnswers } from './CheckInAnswers';
import { askText, questionsOf } from './checkInDraft';
import { CheckInDialog } from './CheckInDialog';
import { useCheckInAsk } from './useCheckIn';
import { t } from '../text/text';

interface CheckInProps {
  date: string;
  day: WellnessDay | undefined;
  /** Room above the words, in a section whose rows start right at its line. */
  isSpaced?: boolean;
}

/** The question of a morning with nothing answered, and putting it away for that day. */
function Question({
  date,
  day,
  isSpaced,
  onOpen,
  onSkip,
}: CheckInProps & { onOpen: () => void; onSkip: () => void }) {
  const today = todayString();
  const isToday = date === today;
  return (
    <div className={cn(isSpaced && 'pt-2.5')}>
      <p className="text-sm font-medium">{askText(date, today)}</p>
      <p className="mt-0.5 text-[13px] text-mu">
        {questionsOf(day).night
          ? t('How sore, how rested and how stressed you feel, and when you slept.')
          : t('How sore, how rested and how stressed you feel.')}
      </p>
      <div className="mt-3 flex flex-wrap gap-2">
        <button type="button" className="btn btn-secondary" onClick={onOpen}>
          {isToday ? t('Check in') : t('Add check-in')}
        </button>
        <button type="button" className="btn btn-ghost" onClick={onSkip}>
          {isToday ? t('Not today') : t('Leave empty')}
        </button>
      </div>
    </div>
  );
}

const noneText = (date: string): string =>
  date === todayString() ? t('No check-in yet today.') : t('No check-in for this day.');

/** The answers, or that there are none, with the way to change either. */
function Answers({ date, day, isSpaced, onOpen }: CheckInProps & { onOpen: () => void }) {
  const { activeClient } = useAuth();
  const answers = day?.check_in;
  return (
    <>
      {answers ? (
        <CheckInAnswers answers={answers} />
      ) : (
        <p className={cn('text-sm text-mu', isSpaced && 'pt-2.5')}>{noneText(date)}</p>
      )}
      {activeClient === null && (
        <button type="button" className="link mt-2.5 text-[13px]" onClick={onOpen}>
          {answers ? t('Change') : t('Add check-in')}
        </button>
      )}
    </>
  );
}

/**
 * The check-in of a day: its answers with *Change*, or the question. A day it is not asked for
 * says that there is none, and can still be answered.
 */
export function CheckIn(props: CheckInProps) {
  const { date, day } = props;
  const [isOpen, setIsOpen] = useState(false);
  const { isAsked, skip } = useCheckInAsk(date);
  const open = () => setIsOpen(true);
  return (
    <>
      {isAsked && !day?.check_in ? (
        <Question {...props} onOpen={open} onSkip={skip} />
      ) : (
        <Answers {...props} onOpen={open} />
      )}
      {isOpen && <CheckInDialog {...{ date, day }} onClose={() => setIsOpen(false)} />}
    </>
  );
}
