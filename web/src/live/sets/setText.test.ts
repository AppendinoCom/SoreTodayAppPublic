import { describe, expect, it } from 'vitest';
import type { LiveSet } from '../../api/types';
import { exercise, line, values } from '../testWorkout';
import { detailText, doneText, restText, setName, setTag, targetText } from './setText';
import type { SetUnits } from './setText';

const KG: SetUnits = { weight: 'kg', distance: 'km', effort: 'rir', weightStep: 'usual' };
const planned = (set: object) => ({ planned: set as LiveSet['planned'] });

it('numbers the sets as they stand, a removed one leaves no gap', () => {
  const lines = [
    ...[line('warmup', 0), line('working', 0), line('working', 2), line('drop', 0)],
    ...[line('drop', 1), line('partial', 0)],
  ];
  expect(lines.map((each) => setTag(each, lines))).toEqual(['W1', '1', '2', 'D1', 'D2', 'LP']);
  expect(setName(lines[2]!, lines)).toBe('Set 2');
});

describe('the target of a set', () => {
  const target = (set: object, units = KG) => targetText(planned(set), units);

  it('reads in the units and the effort of the lifter', () => {
    expect(target({ reps: '6-8', rir: 1 })).toBe('6-8 · RIR 1');
    expect(target({ reps: '6-8', rir: 1 }, { ...KG, effort: 'rpe' })).toBe('6-8 · RPE 9');
    expect(target({ reps: '6-8', rir: 1 }, { ...KG, effort: null })).toBe('6-8');
    expect(target({ seconds: 1200, meters: 5000 })).toBe('20:00 · 5 km');
    expect(target({ reps: 'N/A', rir: 0 })).toBe('RIR 0');
  });

  it('says how long a hold is once', () => {
    const hold = { holdSeconds: 30, holdPosition: 'stretched' };
    expect([target(hold), detailText(planned(hold))]).toEqual(['30 s', 'stretched']);
    expect(detailText(planned({ ...hold, reps: '8' }))).toBe('30 s hold, stretched');
    expect(detailText(planned({ reps: '10', weightChange: '-25%' }))).toBe('-25% weight');
  });
});

it('reads what was done as the app writes it', () => {
  const [bench, pullUp] = [exercise('bench', []), exercise('pull-up', [], { bodyweight: true })];
  expect(doneText(values({ weight: 82.5, reps: 8 }), bench, KG)).toBe('82.5 × 8');
  expect(doneText(values({ weight: 100, reps: 5 }), bench, { ...KG, weight: 'lb' })).toBe(
    '220.5 × 5',
  );
  expect(doneText(values({ reps: 8 }), pullUp, KG)).toBe('BW × 8');
  expect(doneText(values({ weight: 10, reps: 8 }), pullUp, KG)).toBe('BW +10 × 8');
  expect(doneText(values({ weight_text: 'Red', reps: 12 }), bench, KG)).toBe('Red × 12');
  const run = exercise('run', [], { input_mode: 'distance' });
  expect(doneText(values({ seconds: 1530, meters: 5200 }), run, KG)).toBe('25:30 · 5.2 km');
  expect([45, 120, 90].map(restText)).toEqual(['45 s', '2 min', '1:30']);
});
