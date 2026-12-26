import type { MusclesOverTime } from '../api/types';
import { t } from '../text/text';

/** The goal in words, and what the sets and the lifts of a muscle say for it. */

export type Aim = MusclesOverTime['aim'];
export type Outlook = MusclesOverTime['muscles'][number]['recent']['outlook'];

const GOALS: Record<Aim['goal'], string> = {
  buildMuscle: t('building muscle'),
  getStronger: t('getting stronger'),
  loseFat: t('losing fat'),
  generalFitness: t('general fitness'),
};

const LEVELS: Record<Aim['level'], string> = {
  beginner: t('beginner'),
  intermediate: t('intermediate'),
  advanced: t('advanced'),
};

/** "building muscle, intermediate". */
export const aimText = ({ goal, level }: Aim): string => `${GOALS[goal]}, ${LEVELS[level]}`;

export interface OutlookWords {
  label: string;
  /** Why, in one sentence. */
  why: string;
}

/** The same whatever the goal. */
const COMMON: Record<Exclude<Outlook, 'met'>, OutlookWords> = {
  under: { label: t('Too few sets'), why: t('Fewer sets than the range asks for.') },
  over: { label: t('Over the range'), why: t('More sets than the range asks for.') },
  standing: { label: t('Lifts stand still'), why: t('The sets are there, its lifts do not move.') },
  falling: { label: t('Lifts go down'), why: t('Its lifts are lower than in the 4 weeks before.') },
  unknown: {
    label: t('Not enough data'),
    why: t('Too few sessions of the same exercise to compare its lifts.'),
  },
  untrained: { label: t('Not trained'), why: t('No set in the last 4 weeks.') },
};

const MET: Record<Aim['goal'], OutlookWords> = {
  buildMuscle: {
    label: t('Set for growth'),
    why: t('Enough sets and its lifts go up: what growth needs, not proof of it.'),
  },
  getStronger: { label: t('Getting stronger'), why: t('Its lifts go up.') },
  loseFat: { label: t('Strength is held'), why: t('Its lifts hold or go up while you lose fat.') },
  generalFitness: { label: t('Getting stronger'), why: t('Its lifts go up.') },
};

export const outlookWords = (goal: Aim['goal'], outlook: Outlook): OutlookWords =>
  outlook === 'met' ? MET[goal] : COMMON[outlook];

/** What the view of the goal looks at. */
export const GOAL_VIEW: Record<Aim['goal'], { label: string; about: string }> = {
  buildMuscle: {
    label: t('Growth'),
    about: t(
      'Last 4 weeks. A muscle has what growth needs when its sets are in the range and its lifts go up. Only a tape measure shows growth itself.',
    ),
  },
  getStronger: {
    label: t('Your goal'),
    about: t(
      'Last 4 weeks against the 4 before. For strength the lifts count first, the sets second.',
    ),
  },
  loseFat: {
    label: t('Your goal'),
    about: t(
      'Last 4 weeks against the 4 before. While losing fat it is enough when the lifts hold.',
    ),
  },
  generalFitness: {
    label: t('Your goal'),
    about: t('Last 4 weeks against the 4 before: whether the lifts of each muscle go up.'),
  },
};
