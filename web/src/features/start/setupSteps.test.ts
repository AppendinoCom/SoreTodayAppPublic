import { describe, expect, it } from 'vitest';
import { around, resumeStep, setupSteps } from './setupSteps';

describe('the steps of the first start', () => {
  it('asks a lifter about training and a wellness user about sleep', () => {
    expect(setupSteps('workouts')).toEqual([
      'focus',
      'goal',
      'experience',
      'days',
      'place',
      'history',
      'start',
    ]);
    expect(setupSteps('workoutsAndWellness')).toEqual([
      'focus',
      'goal',
      'experience',
      'days',
      'place',
      'checkIn',
      'history',
      'start',
    ]);
    expect(setupSteps('wellness')).toEqual(['focus', 'checkIn', 'sleepGoal']);
  });

  it('opens where it was left, on the web or in the app', () => {
    expect(resumeStep(null, 'workouts')).toBe('focus');
    expect(resumeStep('days', 'workouts')).toBe('days');
    expect(resumeStep('somethingNew', 'workouts')).toBe('focus');
  });

  it('goes on to the next step the web has from one only the app has', () => {
    expect(resumeStep('welcome', 'workouts')).toBe('focus');
    expect(resumeStep('connect', 'workoutsAndWellness')).toBe('checkIn');
    expect(resumeStep('connect', 'wellness')).toBe('checkIn');
    expect(resumeStep('server', 'workouts')).toBe('start');
    expect(resumeStep('ready', 'wellness')).toBe('sleepGoal');
  });

  it('knows the neighbours of a step', () => {
    const steps = setupSteps('wellness');
    expect(around(steps, 'focus')).toEqual({ back: null, next: 'checkIn', number: 1 });
    expect(around(steps, 'sleepGoal')).toEqual({ back: 'checkIn', next: null, number: 3 });
  });
});
