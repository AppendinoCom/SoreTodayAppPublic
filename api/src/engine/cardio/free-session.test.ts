import { expect, it } from 'vitest';
import { freeSegments } from './free-session.js';
import { guideOf } from './guide.js';

const steady = { kind: 'steady', effort: 4 };

it('starts a session freely towards a time, a distance or nothing', () => {
  expect(freeSegments('run', { kind: 'time', value: 1800 })).toEqual([
    { seconds: 1800, cardio: { ...steady, goal: { kind: 'time', value: 1800 } } },
  ]);
  expect(freeSegments('rowing', { kind: 'distance', value: 5000 })).toEqual([
    { meters: 5000, cardio: { ...steady, goal: { kind: 'distance', value: 5000 } } },
  ]);
  const open = [{ cardio: { ...steady, goal: { kind: 'none' } } }];
  expect(freeSegments('run', { kind: 'none', value: null })).toEqual(open);
  // Nothing measures a distance on stairs.
  expect(freeSegments('stairs', { kind: 'distance', value: 1000 })).toEqual(open);
});

it('is led as one part that only the lifter ends', () => {
  const [segment] = freeSegments('run', { kind: 'time', value: 600 });
  expect(guideOf([{ ...segment }])).toMatchObject({
    parts: [{ seconds: null, meters: null }],
    goal: { kind: 'time', value: 600 },
  });
});
