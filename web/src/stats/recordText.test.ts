import { describe, expect, it } from 'vitest';
import { recordText } from './recordText';

const units = { weight: 'kg', distance: 'km' } as const;
const event = {
  kind: 'weight',
  value: 40,
  previous: 37.5,
  previous_weight: 37.5,
  weight: 40,
  reps: 15,
} as const;

describe('a record in words', () => {
  it('says the value, the set and what it beat', () => {
    expect(recordText(event, units)).toEqual({
      label: 'Heaviest',
      value: '40 kg',
      from: '× 15',
      before: '37.5 kg',
    });
    expect(recordText({ ...event, kind: 'oneRepMax', value: 60, previous: 56 }, units)).toEqual({
      label: 'Est. 1RM',
      value: '60 kg',
      from: '40 kg × 15',
      before: '56 kg',
    });
  });

  it('tells reps with the weight they were done at', () => {
    const reps = recordText({ ...event, kind: 'reps', value: 15, previous: 15 }, units);
    expect(reps.value).toBe('15 reps at 40 kg');
    expect(reps.before).toBe('15 reps at 37.5 kg');
  });
});
