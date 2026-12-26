import { useState, type ReactNode } from 'react';
import { Navigate, useNavigate, useSearchParams } from 'react-router-dom';
import { useAuth } from '../../auth/AuthProvider';
import { useGettingStarted, useSetupStanding } from '../../start/gettingStarted';
import { PageLoader } from '../../ui/States';
import { HistoryStep, type SetupImporter } from './HistoryStep';
import { DaysStep, ExperienceStep, FocusStep, GoalStep, PlaceStep } from './QuestionSteps';
import { SetupFrame } from './SetupFrame';
import type { SetupStep } from './setupSteps';
import { StartStep } from './StartStep';
import { useSetup, type Setup } from './useSetup';
import { CheckInStep, SleepGoalStep } from './WellnessSteps';
import { t } from '../../text/text';

const PAGE: Record<SetupStep, (props: { setup: Setup; Importer: SetupImporter }) => ReactNode> = {
  focus: FocusStep,
  goal: GoalStep,
  experience: ExperienceStep,
  days: DaysStep,
  place: PlaceStep,
  checkIn: CheckInStep,
  sleepGoal: SleepGoalStep,
  history: HistoryStep,
  start: StartStep,
};

interface SetupStepsProps {
  leftAt: string | null;
  /** Been through it before: it starts at the first question and shows what was answered. */
  again: boolean;
  Importer: SetupImporter;
}

function SetupSteps({ leftAt, again, Importer }: SetupStepsProps) {
  const setup = useSetup(leftAt, again);
  const navigate = useNavigate();
  const Page = PAGE[setup.step];
  return (
    <SetupFrame
      leaveLabel={again ? t('Back to settings') : t('Skip setup')}
      onLeave={() => {
        void setup.finish();
        navigate(again ? '/profile' : '/', { replace: true });
      }}
    >
      <Page setup={setup} Importer={Importer} />
    </SetupFrame>
  );
}

/**
 * The first start (docs/APP_FOCUS.md 2.3), for an account that has not been through it anywhere,
 * or for one that asked for it again in the settings. `Importer` is how the data feature takes
 * the history of another app in.
 */
export function SetupPage({ Importer }: { Importer: SetupImporter }) {
  const standing = useSetupStanding();
  const { activeClient } = useAuth();
  const leftAt = useGettingStarted().data?.setup_step ?? null;
  // Its last answer ends it, on the way to the page that answer opens.
  const [isOpen, setOpen] = useState(false);
  const again = useSearchParams()[0].has('again') && activeClient === null;
  if (again) return <SetupSteps leftAt={null} again Importer={Importer} />;
  if (standing === 'ahead' && !isOpen) setOpen(true);
  if (isOpen) return <SetupSteps leftAt={leftAt} again={false} Importer={Importer} />;
  if (standing === 'over') return <Navigate to="/" replace />;
  return <PageLoader label={t('Loading…')} />;
}
