import { describe, expect, it } from 'vitest';
import type { WorkoutRecord, WorkoutSummary } from '../../../api/types';
import { changesFrom, newBests } from './summaryView';

const totals = (duration_seconds: number | null, work_sets: number, volume: number) =>
  ({ duration_seconds, work_sets, volume }) as WorkoutSummary['totals'];

describe('against the time before', () => {
  it('tells what changed and leaves out what did not', () => {
    expect(changesFrom(totals(3000, 12, 5200), totals(3300, 10, 5000))).toEqual({
      ...{ Duration: '\u22125 min', Sets: '+2', Volume: '+4%' },
    });
    expect(changesFrom(totals(3000, 12, 5000), totals(3010, 12, 5001))).toEqual({});
  });

  it('says nothing without a time before or figures of it', () => {
    expect(changesFrom(totals(3000, 12, 5200), undefined)).toEqual({});
    expect(changesFrom(totals(3000, 12, 5200), totals(null, 0, 0))).toEqual({});
  });
});

describe('the new bests of a workout', () => {
  const record = (exercise_id: string, part: Partial<WorkoutRecord>): WorkoutRecord => ({
    ...{ exercise_id, name: exercise_id === 'bench' ? 'Bench Press' : null },
    ...{ kind: 'weight', value: 85, previous: 80, weight: 85, reps: 5 },
    ...{ seconds: null, meters: null },
    ...part,
  });

  it('stand under their exercise, each with the best it beat', () => {
    const bests = newBests(
      [
        record('bench', {}),
        record('row', { kind: 'reps', value: 12, previous: 10, weight: 60, reps: 12 }),
        record('row', { kind: 'weight', value: 60, previous: 60, weight: 60, reps: 12 }),
        record('bench', { kind: 'volume', value: 1200, previous: 1000, weight: null, reps: null }),
      ],
      { weight: 'kg', distance: 'km' },
    );
    expect(bests).toEqual([
      {
        ...{ exerciseId: 'bench', name: 'Bench Press' },
        records: [
          { kind: 'weight', label: 'Heaviest', value: '85 kg × 5', before: '80 kg' },
          { kind: 'volume', label: 'Best volume', value: '1,200 kg', before: '1,000 kg' },
        ],
      },
      {
        ...{ exerciseId: 'row', name: 'Unknown exercise' },
        records: [
          { kind: 'reps', label: 'Most reps', value: '12 reps · 60 kg', before: '10 reps' },
          { kind: 'weight', label: 'Heaviest', value: '60 kg × 12', before: null },
        ],
      },
    ]);
  });
});
