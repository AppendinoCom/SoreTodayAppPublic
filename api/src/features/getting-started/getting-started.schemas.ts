import { z } from 'zod';

/** The app's settings of the first start (`OnboardingProfile.key…`). */
export const SETUP_KEY = {
  completed: 'onboarding.completed',
  step: 'onboarding.step',
  history: 'onboarding.history',
  dismissed: 'onboarding.checklistDismissed',
} as const;

/** The first things a new lifter does, in the order Home suggests them. */
export const FIRST_STEPS = ['gym', 'plan', 'history', 'workout'] as const;

export const gettingStarted = z
  .object({
    setup_needed: z
      .boolean()
      .describe(
        'The first start is still ahead: not finished or skipped on any device, and no workout, program or routine yet',
      ),
    setup_step: z.string().nullable().describe('The step the first start was left at'),
    list_shown: z
      .boolean()
      .describe('Whether Home lists the first steps: until the first workout, or until hidden'),
    steps: z
      .array(z.object({ step: z.enum(FIRST_STEPS), done: z.boolean() }))
      .describe(
        'gym: has a gym; plan: follows a program or has a routine; history: brought it along or starts fresh; workout: finished one',
      ),
  })
  .meta({ id: 'GettingStarted' });

export type GettingStartedView = z.output<typeof gettingStarted>;
