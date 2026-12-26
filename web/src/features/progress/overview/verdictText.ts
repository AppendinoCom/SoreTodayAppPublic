import type { TrainingProgress } from '../../../api/types';
import { formatWeightOf, type WeightUnit } from '../../../prefs/appPrefs';
import { percentChange } from '../../../stats/words';
import { t } from '../../../text/text';

/** Where the training leads, judged by the lifter's goal: the app's words. */
export interface Verdict {
  title: string;
  body: string;
}

export const GOAL_NAMES: Record<string, string> = {
  loseFat: t('Lose fat'),
  generalFitness: t('General fitness'),
  buildMuscle: t('Build muscle'),
  getStronger: t('Get stronger'),
};

const NOT_ENOUGH: Record<string, string> = {
  buildMuscle: t(
    'A muscle shows once its lifts were done in both of the last two 4-week stretches.',
  ),
  getStronger: t(
    'Your key lifts show once each was done a few times in both of the last two 4-week stretches.',
  ),
  loseFat: t('Weigh in a few times over two weeks to see where your weight goes.'),
};

interface Facts {
  goal: string | null;
  up: number;
  down: number;
  assessed: number;
  /** The key lifts' change, "+4%". */
  lifts: string;
  /** The body weight's rate, "0.4 kg a week". */
  rate: string;
}

const TRAINING_DAYS = t('Training days of the last 4 weeks against the 4 before.');

const TEXTS: Record<
  Exclude<TrainingProgress['verdict'], 'noData'>,
  { title: string; body: (facts: Facts) => string }
> = {
  notEnoughData: {
    title: t('Not enough data yet'),
    body: ({ goal }) =>
      NOT_ENOUGH[goal ?? ''] ?? t('Train a few more weeks to compare with the weeks before.'),
  },
  nothingRecent: {
    title: t('No workouts in 4 weeks'),
    body: () => t('Start one and your numbers pick up from here.'),
  },
  muscleGrowing: {
    title: t('You’re growing'),
    body: ({ up, assessed }) =>
      t(
        'More weight or reps on {up} of {assessed, plural, one{{assessed} muscle} other{{assessed} muscles}}.',
        { up, assessed },
      ),
  },
  muscleHolding: {
    title: t('Holding steady'),
    body: ({ up, assessed }) =>
      t(
        '{up} of {assessed, plural, one{{assessed} muscle} other{{assessed} muscles}} went up; most held their numbers.',
        { up, assessed },
      ),
  },
  muscleSlipping: {
    title: t('Some muscles slipped'),
    body: ({ down, assessed }) =>
      t(
        '{down} of {assessed, plural, one{{assessed} muscle} other{{assessed} muscles}} went down.',
        { down, assessed },
      ),
  },
  strengthUp: {
    title: t('You’re getting stronger'),
    body: ({ lifts }) => t('Your key lifts went up {lifts} against the 4 weeks before.', { lifts }),
  },
  strengthHolding: {
    title: t('Strength is holding'),
    body: ({ lifts }) => t('Your key lifts moved {lifts}, within a normal day’s swing.', { lifts }),
  },
  strengthDown: {
    title: t('Your lifts went down'),
    body: ({ lifts }) => t('Your key lifts changed {lifts} against the 4 weeks before.', { lifts }),
  },
  losingKeepingStrength: {
    title: t('Losing weight, strength kept'),
    body: ({ rate }) => t('{rate}, and your key lifts held.', { rate }),
  },
  losingStrengthSlipping: {
    title: t('Losing weight, lifts slipping'),
    body: ({ rate }) => t('{rate}, but your key lifts went down.', { rate }),
  },
  losing: {
    title: t('Losing weight'),
    body: ({ rate }) => t('{rate}. Your key lifts show here once there are a few.', { rate }),
  },
  weightHolding: {
    title: t('Weight is holding'),
    body: ({ rate }) => t('{rate} over the last 4 weeks.', { rate }),
  },
  weightGoingUp: {
    title: t('Weight is going up'),
    body: ({ rate }) => t('{rate} over the last 4 weeks.', { rate }),
  },
  trainingMore: { title: t('Training more often'), body: () => TRAINING_DAYS },
  trainingSteady: { title: t('Training steadily'), body: () => TRAINING_DAYS },
  trainingLess: { title: t('Training less often'), body: () => TRAINING_DAYS },
};

type Input = Pick<TrainingProgress, 'verdict' | 'change' | 'goal' | 'muscles'>;

/** The verdict in words, over the last four weeks against the four before; null without a log. */
export function verdictText(
  { verdict, change, goal, muscles }: Input,
  unit: WeightUnit,
): Verdict | null {
  if (verdict === 'noData') return null;
  const count = (status: string) => muscles.filter((entry) => entry.status === status).length;
  const { title, body } = TEXTS[verdict];
  return {
    title,
    body: body({
      goal,
      up: count('progressing'),
      down: count('declining'),
      assessed: muscles.length - count('notEnoughData'),
      lifts: percentChange(change ?? 0),
      rate: t('{weight} a week', { weight: formatWeightOf(Math.abs(change ?? 0), unit, 2) }),
    }),
  };
}
