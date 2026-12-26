import { describe, expect, it } from 'vitest';
import { firstSteps } from './firstStepsView';

const steps = [
  { step: 'gym' as const, done: true },
  { step: 'plan' as const, done: false },
  { step: 'history' as const, done: false },
  { step: 'workout' as const, done: false },
];

describe('the first steps on Home', () => {
  it('lists what there is to do, ticked as the server says', () => {
    expect(firstSteps(steps, false).map(({ id, done, to }) => [id, done, to])).toEqual([
      ['gym', true, '/profile/gym/new'],
      ['plan', false, '/workouts/ready-made'],
      ['history', false, '/profile/import'],
      ['workout', false, '/workouts/smart'],
    ]);
  });

  it('leaves the plan to the coach of a lifter who has one', () => {
    expect(firstSteps(steps, true).map(({ id }) => id)).toEqual(['gym', 'history', 'workout']);
  });
});
