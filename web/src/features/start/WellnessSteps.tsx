import { Minus, Plus } from 'lucide-react';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { formatMinutes } from '../../lib/format';
import { KEY } from '../../prefs/appPrefs';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { placeOf } from './QuestionSteps';
import { StepPage } from './SetupFrame';
import type { Setup } from './useSetup';
import { t } from '../../text/text';

/** The morning check-in: with no watch it is how Sore Today learns about the night. */
export function CheckInStep({ setup }: { setup: Setup }) {
  const answer = (on: boolean) => setup.next?.({ [KEY.dailyCheckIn]: on });
  const isWellness = setup.focus?.focus === 'wellness';
  return (
    <StepPage
      {...placeOf(setup)}
      title={t('Check in each morning')}
      onSkip={null}
      action={
        <>
          <button type="button" className="btn btn-secondary" onClick={() => answer(false)}>
            {t('Not now')}
          </button>
          <button type="button" className="btn btn-primary" onClick={() => answer(true)}>
            {t('Turn on')}
          </button>
        </>
      }
    >
      <p className="text-[15px]">
        {isWellness
          ? t(
              'Three quick questions. Without a watch, add your bedtime too: the check-in is how Sore Today knows your night.',
            )
          : t(
              'How sore, how rested, how stressed: three quick questions. Your watch cannot feel that.',
            )}
      </p>
      <p className="mt-3 text-[13px] text-mu">
        {t('Sleep and heart data of a watch come in through the phone app.')}
      </p>
    </StepPage>
  );
}

const GOAL = { min: 360, max: 600, step: 15 };

/** 6 to 10 hours in steps of 15 minutes, as in the app. */
export function SleepGoalStep({ setup }: { setup: Setup }) {
  const { prefs } = usePreferences();
  const navigate = useNavigate();
  const [minutes, setMinutes] = useState(prefs.sleepGoalMinutes);
  const by = (change: number) =>
    setMinutes((old) => Math.min(GOAL.max, Math.max(GOAL.min, old + change)));
  const finish = () => {
    void setup.finish({ [KEY.sleepGoalMinutes]: minutes });
    navigate('/', { replace: true });
  };
  return (
    <StepPage
      {...placeOf(setup)}
      title={t('Your sleep goal')}
      hint={t('Sets how much sleep you need and your bedtime each evening.')}
      onSkip={null}
      action={
        <button type="button" className="btn btn-primary" onClick={finish}>
          {t('Open Home')}
        </button>
      }
    >
      <div role="group" aria-label={t('Sleep goal')} className="flex items-center gap-3">
        <button
          type="button"
          className="btn btn-secondary px-2.5"
          aria-label={t('Less sleep')}
          disabled={minutes <= GOAL.min}
          onClick={() => by(-GOAL.step)}
        >
          <Minus size={16} />
        </button>
        <span className="w-32 text-center text-2xl font-semibold tabular-nums" aria-live="polite">
          {formatMinutes(minutes)}
        </span>
        <button
          type="button"
          className="btn btn-secondary px-2.5"
          aria-label={t('More sleep')}
          disabled={minutes >= GOAL.max}
          onClick={() => by(GOAL.step)}
        >
          <Plus size={16} />
        </button>
      </div>
      <p className="mt-4 text-[13px] text-mu">
        {t('Hard days add a little to what you need, so some nights ask for more than the goal.')}
      </p>
    </StepPage>
  );
}
