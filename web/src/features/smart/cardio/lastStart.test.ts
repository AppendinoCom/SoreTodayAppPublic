import { describe, expect, it } from 'vitest';
import type { JsonValue } from '../../../api/types';
import type { CardioSession } from '../../../cardio/types';
import {
  builtName,
  firstBuild,
  lastStartOf,
  withBuiltStart,
  withFreeStart,
  type LastStart,
} from './lastStart';

const segments = [
  { seconds: 300, cardio: { kind: 'warmup', effort: 4 } },
  { seconds: 1500, cardio: { kind: 'steady', effort: 5, zoneTo: 2 } },
];
const session = { template: 'fatBurn', seconds: 2210, segments } as unknown as CardioSession;

describe('how an activity was last started', () => {
  it('reads what the phone keeps', () => {
    const setting = {
      run: { way: 'guided', goal: { kind: 'distance', value: 5000 }, template: 'hiit', segments },
      swim: { way: 'goal', goal: { kind: 'distance', value: 1500 } },
      bike: { way: 'guided', template: 'tempo', minutes: 45 },
    } as unknown as JsonValue;
    expect(lastStartOf(setting, 'run', 'km')).toEqual({
      way: 'guided',
      goal: { kind: 'distance', value: 5 },
      built: { template: 'hiit', slot: { sets: segments } },
      minutes: null,
    });
    expect(lastStartOf(setting, 'swim', 'mi').goal).toEqual({ kind: 'distance', value: 1500 });
    expect(lastStartOf(setting, 'bike', 'km').built).toEqual({ template: 'tempo', minutes: 45 });
  });

  it('just goes for an activity never started, or a setting that is none', () => {
    const none: LastStart = { way: 'justGo', goal: null, built: null, minutes: null };
    expect(lastStartOf(undefined, 'run', 'km')).toEqual(none);
    expect(lastStartOf(['x'], 'run', 'km')).toEqual(none);
    const broken = { run: { way: 'goal', goal: { kind: 'time', value: 0 }, template: 'x' } };
    expect(lastStartOf(broken, 'run', 'km')).toEqual(none);
  });

  it('keeps what the other ways and activities last had', () => {
    const goal = withFreeStart(
      { row: 'kept' },
      { activity: 'run', kind: 'distance', value: 5 },
      'km',
    );
    expect(goal).toEqual({
      row: 'kept',
      run: { way: 'goal', goal: { kind: 'distance', value: 5000 } },
    });
    const built = withBuiltStart(goal, 'run', session);
    expect(built['run']).toEqual({
      ...{ way: 'guided', goal: { kind: 'distance', value: 5000 } },
      ...{ template: 'fatBurn', minutes: 37, segments },
    });
    const free = withFreeStart(built, { activity: 'run', kind: 'none', value: null }, 'km');
    expect(free['run']).toMatchObject({ way: 'justGo', template: 'fatBurn', minutes: 37 });
  });
});

describe('the session to build', () => {
  const last: LastStart = {
    way: 'guided',
    goal: null,
    built: { template: 'hiit', minutes: 60 },
    minutes: 60,
  };

  it('is the last one, else half an hour of fat burn', () => {
    expect(firstBuild(last, false)).toEqual({ template: 'hiit', minutes: 60 });
    expect(firstBuild({ ...last, built: null }, false)).toEqual({
      template: 'fatBurn',
      minutes: 30,
    });
  });

  it('is easier and a quarter shorter on a day made lighter', () => {
    expect(firstBuild(last, true)).toEqual({ template: 'fatBurn', minutes: 45 });
    expect(firstBuild({ ...last, minutes: 10 }, true)).toMatchObject({ minutes: 10 });
  });

  it('is named by its template and length', () => {
    expect(builtName(session)).toBe('Fat burn · 37 min');
  });
});
