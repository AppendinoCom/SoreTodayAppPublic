import { describe, expect, it } from 'vitest';
import { waysToStart } from './StartStep';

describe('the ways to start', () => {
  it('begin with the ready-made programs, as in the app', () => {
    expect(waysToStart(false).map(({ choice, to }) => [choice, to])).toEqual([
      ['program', '/workouts/ready-made'],
      ['smart', '/workouts/smart'],
      ['routine', '/workouts/routines/new'],
      ['program', '/workouts/programs/new'],
      ['workout', null],
    ]);
  });

  it('leave the plan of a coached lifter to the coach', () => {
    expect(waysToStart(true).map(({ choice }) => choice)).toEqual(['smart', 'workout']);
  });
});
