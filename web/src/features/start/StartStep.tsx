import { useNavigate } from 'react-router-dom';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { useStart } from '../../live/start/startContext';
import { SMART_PATH } from '../../smart/smartPath';
import { READY_MADE_PROGRAMS_PATH, SETUP_KEY } from '../../start/gettingStarted';
import { placeOf } from './QuestionSteps';
import { OptionList, OptionRow, StepPage } from './SetupFrame';
import type { Setup } from './useSetup';
import { t } from '../../text/text';

/** How to begin, as the app keeps it (`StartChoice`). */
type StartChoice = 'program' | 'smart' | 'routine' | 'workout';

interface Way {
  choice: StartChoice;
  label: string;
  hint: string;
  /** The page it opens; null starts a workout. */
  to: string | null;
}

/** What the web can begin with, from the most guided to the least. */
export function waysToStart(managed: boolean): Way[] {
  const readyMade: Way = {
    choice: 'program',
    label: t('Follow a ready-made program'),
    hint: t('Pick a proven plan and the app tells you what to do each day.'),
    to: READY_MADE_PROGRAMS_PATH,
  };
  const own: Way[] = [
    {
      choice: 'routine',
      label: t('Build my own routine'),
      hint: t('Choose your exercises and save them as a routine.'),
      to: '/workouts/routines/new',
    },
    {
      choice: 'program',
      label: t('Build my own program'),
      hint: t('Plan several weeks, with the days and exercises of each.'),
      to: '/workouts/programs/new',
    },
  ];
  // Someone whose coach plans for them can neither add a plan nor open the editors.
  return [
    ...(managed ? [] : [readyMade]),
    {
      choice: 'smart',
      label: t('Get a smart workout'),
      hint: t('A fresh workout each day, built from your gym, goal and recovery.'),
      to: SMART_PATH,
    },
    ...(managed ? [] : own),
    {
      choice: 'workout',
      label: t('Just start a workout'),
      hint: t('Start empty and add exercises as you go.'),
      to: null,
    },
  ];
}

/** The last step: each way ends the first start and is kept. */
export function StartStep({ setup }: { setup: Setup }) {
  const navigate = useNavigate();
  const start = useStart();
  const { managed } = useManagedByCoach();
  const begin = ({ choice, to }: Way) => {
    void setup.finish({ [SETUP_KEY.start]: choice });
    if (to === null) start?.start({ from: 'empty' });
    else navigate(to, { replace: true });
  };
  return (
    <StepPage
      {...placeOf(setup)}
      title={t('How do you want to start?')}
      hint={t('Pick one. The others stay on Home.')}
      onSkip={null}
    >
      <OptionList>
        {waysToStart(managed).map((way) => (
          <OptionRow
            key={way.label}
            label={way.label}
            hint={way.hint}
            disabled={start?.starting ?? false}
            onSelect={() => begin(way)}
          />
        ))}
      </OptionList>
    </StepPage>
  );
}
