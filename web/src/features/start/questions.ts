import { t } from '../../text/text';

/** An answer of the first start, in the app's words. */
export interface Option<T> {
  value: T;
  label: string;
  hint: string;
}

export interface Question<T> {
  title: string;
  hint: string;
  options: readonly Option<T>[];
}

export type Goal = 'loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger';

export const GOAL: Question<Goal> = {
  title: t('What is your main goal?'),
  hint: t('It helps us suggest the right programs and workouts.'),
  options: [
    {
      value: 'loseFat',
      label: t('Lose fat'),
      hint: t('Train regularly and keep your strength while you lean out.'),
    },
    {
      value: 'generalFitness',
      label: t('General fitness'),
      hint: t('Feel fit, move well and stay healthy.'),
    },
    {
      value: 'buildMuscle',
      label: t('Build muscle'),
      hint: t('Grow your muscles with enough training volume.'),
    },
    { value: 'getStronger', label: t('Get stronger'), hint: t('Lift heavier on the big lifts.') },
  ],
};

export type Level = 'beginner' | 'intermediate' | 'advanced';

export const EXPERIENCE: Question<Level> = {
  title: t('How long have you been lifting?'),
  hint: t('So that suggestions start at the right level.'),
  options: [
    { value: 'beginner', label: t('New to it'), hint: t('Less than a year, or starting today.') },
    {
      value: 'intermediate',
      label: t('A while'),
      hint: t('One to three years of regular training.'),
    },
    {
      value: 'advanced',
      label: t('Many years'),
      hint: t('More than three years, and you know your numbers.'),
    },
  ],
};

export const DAYS: Question<number> = {
  title: t('How many days a week can you train?'),
  hint: t('Be realistic: showing up beats a perfect plan.'),
  options: [
    { value: 2, label: t('2 days a week'), hint: t('Full body, twice a week') },
    { value: 3, label: t('3 days a week'), hint: t('A classic place to start') },
    { value: 4, label: t('4 days a week'), hint: t('Upper and lower body, twice each') },
    { value: 5, label: t('5 days a week'), hint: t('More time for every muscle') },
    { value: 6, label: t('6 days a week'), hint: t('For the very committed') },
  ],
};

/** Where the lifter trains, by the ready-made list of equipment their gym starts from. */
export type Place = 'commercial' | 'home' | 'hotel' | 'bodyweight';

export const PLACE: Question<Place> = {
  title: t('Where do you train?'),
  hint: t('We set up your gym, so you only see exercises you can do there.'),
  options: [
    {
      value: 'commercial',
      label: t('Commercial gym'),
      hint: t('Barbells, machines, cables and dumbbells.'),
    },
    {
      value: 'home',
      label: t('Home gym'),
      hint: t('Dumbbells, a bench, bands and a pull-up bar.'),
    },
    {
      value: 'hotel',
      label: t('Hotel or travel'),
      hint: t('A small gym with dumbbells and a bench.'),
    },
    { value: 'bodyweight', label: t('Bodyweight only'), hint: t('No equipment at all.') },
  ],
};

/** The name of the gym made for each place. */
export const GYM_NAME: Record<Place, string> = {
  commercial: t('My gym'),
  home: t('Home gym'),
  hotel: t('Hotel gym'),
  bodyweight: t('Bodyweight'),
};
