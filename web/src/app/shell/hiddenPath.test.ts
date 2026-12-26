import { describe, expect, it } from 'vitest';
import { isHiddenPath, shownTabs } from './hiddenPath';

const wellness = shownTabs({ focus: 'wellness', wellnessEnabled: true }, false);
const workouts = shownTabs({ focus: 'workouts', wellnessEnabled: false }, false);
const client = shownTabs({ focus: 'wellness', wellnessEnabled: true }, true);

describe('the pages a focus hides', () => {
  it('in Wellness focus are training and its progress, but not a past workout', () => {
    const hidden = (path: string) => isHiddenPath(path, wellness, false);
    expect(['/workouts', '/workout/w1', '/progress', '/progress/records'].map(hidden)).toEqual(
      Array(4).fill(true),
    );
    expect(['/', '/wellness', '/body', '/progress/history/w1'].map(hidden)).toEqual(
      Array(4).fill(false),
    );
  });

  it('without Wellness are only its own', () => {
    expect(isHiddenPath('/wellness/sleep', workouts, false)).toBe(true);
    expect(isHiddenPath('/progress/history/w1', workouts, false)).toBe(false);
  });

  it('for a coach are all but the training of the client, whatever the focus', () => {
    expect(isHiddenPath('/progress/history/w1', client, true)).toBe(false);
    expect(isHiddenPath('/wellness', client, true)).toBe(true);
  });
});
