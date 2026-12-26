import { describe, expect, it } from 'vitest';
import { splitsOf } from './splits';

const set = (meters: number | null, splits?: number[], splitM?: number) => ({
  meters,
  cardio: splits ? { splits, splitM } : null,
});

describe('the splits of an outing', () => {
  it('come with the last set, the last one as long as the distance leaves it', () => {
    expect(splitsOf([set(1000), set(1420, [312, 298, 130], 1000)])).toEqual([
      { label: 'Km 1', time: '5:12', pace: '5:12 /km' },
      { label: 'Km 2', time: '4:58', pace: '4:58 /km' },
      { label: '0.42 km', time: '2:10', pace: '5:10 /km' },
    ]);
  });

  it('stay in the unit they were taken in', () => {
    expect(splitsOf([set(3218, [480, 470], 1609)])).toEqual([
      { label: 'Mile 1', time: '8:00', pace: '8:00 /mi' },
      { label: 'Mile 2', time: '7:50', pace: '7:50 /mi' },
    ]);
  });

  it('are none for a session that was not recorded with GPS', () => {
    expect(splitsOf([set(5000)])).toEqual([]);
    expect(splitsOf([set(5000, [300])])).toEqual([]);
    expect(splitsOf([set(null, [], 1000)])).toEqual([]);
  });
});
