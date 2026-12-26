import type { CardioActivity, CardioCatalogue } from './types';

/** A part of what `GET /v1/cardio/catalogue` answers, for tests. */
const activity = (
  id: CardioActivity['id'],
  name: string,
  exercise_id: string,
  planned_as: CardioActivity['planned_as'],
  has_distance = true,
): CardioActivity => ({
  id,
  name,
  exercise_id,
  planned_as,
  has_distance,
  pace_style: 'perDistance',
  has_stroke: id === 'swim',
  metrics: ['heartRate'],
  equipment: [],
  after_lifting: true,
});

const ZONES = [
  [1, 1, 2],
  [1, 2, 2],
  [2, 2, 4],
  [2, 3, 4],
  [4, 5, 7],
  [5, 5, 9],
] as const;

export const TEST_CATALOGUE: CardioCatalogue = {
  activities: [
    activity('run', 'Run outside', 'lib.0685', { type: 'run' }),
    activity('treadmill', 'Treadmill', 'lib.3666', { type: 'run', modality: 'treadmill' }),
    activity('rowing', 'Rowing machine', 'lib.cardio-rowing', {
      type: 'sport',
      modality: 'rowing',
    }),
    activity('bike', 'Stationary bike', 'lib.cardio-bike', { type: 'ride', modality: 'bike' }),
    activity('jump-rope', 'Jump rope', 'lib.2612', { type: 'sport', modality: 'jump-rope' }, false),
    activity('swim', 'Swim', 'lib.cardio-swim', { type: 'swim' }),
    activity('other', 'Other activity', 'lib.cardio-other', { type: 'sport' }, false),
  ],
  templates: [
    { id: 'easy', minutes: 30 },
    { id: 'hiit', minutes: null },
    { id: 'custom', minutes: null },
  ],
  builder: {
    zones: ZONES.map(([from, to, effort]) => ({ from, to, effort })),
    long_seconds: [300, 600],
    short_seconds: [20, 30],
    seconds: { min: 5, max: 14_400 },
    distance: { min: 0.1, max: 100 },
    rounds: { min: 2, max: 50 },
  },
  settings: {
    weekly: { min: 0, max: 600, step: 10 },
    after_lifting: { min: 5, max: 30, step: 5 },
    standalone: { min: 20, max: 120, step: 5 },
  },
};
