import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/first-start.json' with { type: 'json' };
import { experienceLevel, trainingGoal } from '../training-profile/training-profile.schemas.js';
import { SETUP_KEY } from './getting-started.schemas.js';
import { gettingStartedView } from './getting-started.service.js';

const NOTHING_YET = {
  hasTrainingData: false,
  hasGym: false,
  hasRoutine: false,
  followsProgram: false,
  hasFinishedWorkout: false,
};

/** The first start as the app and the web keep it (`fixtures/first-start.json`). */
describe('the first start, shared with the app', () => {
  it('reads the same settings and allows the same answers', () => {
    const { completed, step, history, listHidden } = shared.keys;
    expect(SETUP_KEY).toEqual({ completed, step, history, dismissed: listHidden });
    expect(trainingGoal.options).toEqual(shared.answers.goal);
    expect(experienceLevel.options).toEqual(shared.answers.level);
  });

  it.each(shared.reads)('$name', ({ settings, profile }) => {
    const view = gettingStartedView(NOTHING_YET, new Map(Object.entries(settings)));
    expect(view).toMatchObject({
      setup_needed: !profile.completed,
      setup_step: profile.step,
      list_shown: profile.completed && !profile.listHidden,
    });
    expect(view.steps.find(({ step }) => step === 'history')!.done).toBe(profile.history !== null);
  });
});
