import { describe, expect, it } from 'vitest';
import { daysOf, emphasised } from './planDay';
import { testDetail } from '../features/ready-made/testPlan';

describe('a day of a ready-made plan', () => {
  it('says all the plan prescribes, and leaves out the days of rest', () => {
    const [day, ...others] = daysOf(testDetail(), 'rir');
    expect(others).toEqual([]);
    expect(day).toMatchObject({ name: 'Lower', note: 'Warm up well.', sets: 7 });
    expect(day?.rows[0]).toEqual({
      id: 's1',
      exercise: { id: 'squat', name: 'Back Squat', videoUrl: 'https://example.test/squat' },
      superset: '',
      warmups: 2,
      asked: 3,
      working: '3 × 5',
      intensity: '',
      effort: '2',
      load: '75–80% 1RM',
      rest: '2–3 min',
      note: 'Sit back.',
      instead: [{ id: 'press', name: 'Leg Press', videoUrl: 'https://example.test/press' }],
    });
  });

  it('takes the slot’s own note and alternatives before those of the exercise', () => {
    const rows = daysOf(testDetail(), 'rir')[0]!.rows;
    expect(rows[1]).toMatchObject({
      note: 'Slow.',
      superset: 'A1',
      intensity: 'Myo-reps',
      instead: [{ name: 'Cable Row' }],
    });
    expect(rows[2]).toMatchObject({ superset: 'A2', note: '', instead: [], load: '' });
  });

  it('speaks of effort on the lifter’s scale, or not at all', () => {
    expect(daysOf(testDetail(), 'rpe')[0]!.rows[0]?.effort).toBe('8');
    expect(daysOf(testDetail(), null)[0]!.rows[0]?.effort).toBe('');
  });
});

describe('the text of a program', () => {
  it('marks the strong words, and leaves a mark without its pair', () => {
    expect(emphasised('For **strength** only')).toEqual([
      { text: 'For ', isStrong: false },
      { text: 'strength', isStrong: true },
      { text: ' only', isStrong: false },
    ]);
    expect(emphasised('2 ** 3')).toEqual([{ text: '2 ** 3', isStrong: false }]);
    expect(emphasised('**a** b ** c').map(({ text }) => text)).toEqual(['a', ' b ** c']);
    expect(emphasised('')).toEqual([]);
  });
});
