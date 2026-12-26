import type { GettingStarted } from '../../api/types';
import { SMART_PATH } from '../../smart/smartPath';
import { IMPORT_PATH, READY_MADE_PROGRAMS_PATH } from '../../start/gettingStarted';
import { t } from '../../text/text';

type StepId = GettingStarted['steps'][number]['step'];

/** One thing to do first, in the app's words. */
export interface FirstStep {
  id: StepId;
  title: string;
  hint: string;
  done: boolean;
  /** Where it is done. */
  to: string;
}

/** The first steps, in the app's order. The plan of a `managed` lifter is their coach's to make. */
export function firstSteps(steps: GettingStarted['steps'], managed: boolean): FirstStep[] {
  const text: Record<StepId, Omit<FirstStep, 'id' | 'done'> | null> = {
    gym: {
      title: t('Set up your gym'),
      hint: t('See only exercises you can do there.'),
      to: '/profile/gym/new',
    },
    plan: managed
      ? null
      : {
          title: t('Pick a program or create a routine'),
          hint: t('Have a plan ready to start.'),
          to: READY_MADE_PROGRAMS_PATH,
        },
    history: {
      title: t('Import your history'),
      hint: t('From Hevy, Strong, FitNotes, Fitbod or Sore Today.'),
      to: IMPORT_PATH,
    },
    workout: {
      title: t('Log your first workout'),
      hint: t('Get one built from your gym, goal and recovery.'),
      to: SMART_PATH,
    },
  };
  return steps.flatMap(({ step, done }) => {
    const words = text[step];
    return words ? [{ id: step, done, ...words }] : [];
  });
}
