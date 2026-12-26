import { useQueryClient } from '@tanstack/react-query';
import { Check, ChevronRight, Circle } from 'lucide-react';
import { Link } from 'react-router-dom';
import { useAuth } from '../../auth/AuthProvider';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { livePath } from '../../live/types';
import { useRunningWorkout } from '../../live/useLiveWorkout';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { gettingStartedKey, SETUP_KEY, useGettingStarted } from '../../start/gettingStarted';
import { Section } from '../../ui/Section';
import { SectionCard } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { firstSteps, type FirstStep } from './firstStepsView';
import { t } from '../../text/text';

const ROW =
  'group flex w-full items-center gap-3 border-t border-divider py-3 text-left lg:border-line lg:py-2.5';

function StepText({ step }: { step: FirstStep }) {
  return (
    <>
      {step.done ? (
        <Check size={17} className="shrink-0 text-gr" aria-hidden />
      ) : (
        <Circle size={17} className="shrink-0 text-mu" aria-hidden />
      )}
      <span className="min-w-0 flex-1">
        <span className={step.done ? 'block text-mu' : 'block font-medium group-hover:underline'}>
          {step.title}
        </span>
        {!step.done && <span className="mt-0.5 block text-[13px] text-mu">{step.hint}</span>}
      </span>
      {step.done ? (
        <span className="shrink-0 text-[13px] text-mu">{t('Done')}</span>
      ) : (
        <ChevronRight size={17} className="shrink-0 text-mu group-hover:text-tx" aria-hidden />
      )}
    </>
  );
}

function StepRow({ step }: { step: FirstStep }) {
  const running = useRunningWorkout();
  const to = step.id === 'workout' && running ? livePath(running.id) : step.to;
  if (step.done)
    return (
      <div className={ROW}>
        <StepText step={step} />
      </div>
    );
  return (
    <Link to={to} className={ROW}>
      <StepText step={step} />
    </Link>
  );
}

/** What a new lifter still has to do; null once there is nothing to list. */
export function useFirstSteps(): FirstStep[] | null {
  const { activeClient } = useAuth();
  const { raw } = usePreferences();
  const { managed } = useManagedByCoach();
  const asks = activeClient === null && raw[SETUP_KEY.listHidden] !== true;
  const { data } = useGettingStarted(asks);
  if (!asks || !data?.list_shown) return null;
  return firstSteps(data.steps, managed);
}

/** "Get started": the first things to do, ticked off until the first workout or until hidden. */
export function FirstSteps({ steps }: { steps: readonly FirstStep[] }) {
  const { update } = usePreferences();
  const client = useQueryClient();
  const desktop = useDesktop();
  const progress = t('{done} of {all} done', {
    done: steps.filter((step) => step.done).length,
    all: steps.length,
  });
  const hide = () =>
    void update({ [SETUP_KEY.listHidden]: true }).then(() =>
      client.invalidateQueries({ queryKey: gettingStartedKey }),
    );
  const actions = (
    <button type="button" className="btn btn-ghost -mr-3" onClick={hide}>
      {t('Hide')}
    </button>
  );
  const list = (
    <ul className="[&>li:first-child>*]:border-t-0">
      {steps.map((step) => (
        <li key={step.id}>
          <StepRow step={step} />
        </li>
      ))}
    </ul>
  );
  return desktop ? (
    <Section title={t('Get started')} meta={progress} actions={actions}>
      {list}
    </Section>
  ) : (
    <SectionCard title={t('Get started')} description={progress} actions={actions}>
      {list}
    </SectionCard>
  );
}
