import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/first-start.json';
import type { AppFocus, FocusOutcome } from '../../prefs/appPrefs';
import { SETUP_KEY } from '../../start/gettingStarted';
import { finishWrites, focusAnswerWrites } from './answers';
import { EXPERIENCE, GOAL } from './questions';
import { resumeStep, setupSteps } from './setupSteps';

/** The first start as the app keeps it (`fixtures/first-start.json`). */
describe('the first start, shared with the app', () => {
  it('is kept in the same settings, with the same answers', () => {
    expect(SETUP_KEY).toEqual(shared.keys);
    expect(GOAL.options.map(({ value }) => value)).toEqual(shared.answers.goal);
    expect(EXPERIENCE.options.map(({ value }) => value)).toEqual(shared.answers.level);
  });

  it.each(shared.steps)(
    'has its steps in the order of the app: $outcome',
    ({ outcome, app, web }) => {
      expect(setupSteps(outcome as FocusOutcome)).toEqual(web);
      expect(app.filter((step) => web.includes(step))).toEqual(web);
    },
  );

  it.each(shared.resume)('left at $left ($outcome) opens at $web', ({ outcome, left, web }) => {
    expect(resumeStep(left, outcome as FocusOutcome)).toBe(web);
  });

  it.each(shared.focus)('writes the focus $choice', ({ choice, writes }) => {
    const { focus, wellness } = choice;
    expect(focusAnswerWrites({ focus: focus as AppFocus, wellness })).toEqual(writes);
  });

  it('ends as the app reads it', () => {
    const { settings } = shared.reads[0]!;
    const onboarding = Object.fromEntries(
      Object.entries(settings).filter(([key]) => key !== 'trainingProfile'),
    );
    const written = Object.entries(finishWrites({ [SETUP_KEY.start]: 'routine' }));
    expect(Object.fromEntries(written.filter(([, value]) => value !== null))).toEqual(onboarding);
  });
});
