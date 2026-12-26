import { describe, expect, it } from 'vitest';
import type { TrainingInsight } from '../../../api/types';
import { insightLine } from './insightText';

const units = { weight: 'kg', distance: 'km' } as const;
const set = (weight: number, reps: number, rir: number | null = null) => ({
  weight,
  reps,
  rir,
  estimate: weight * (1 + reps / 30),
  at: '2026-12-17T17:00:00Z',
});

describe('what stands out', () => {
  it('tells a gain by its sets and leads to the exercise', () => {
    const line = insightLine(
      {
        kind: 'biggest_gain',
        trend: {
          exercise_id: 'leg extension',
          exercise_name: 'Leg Extension',
          measure: 'oneRepMax',
          earlier: set(55, 12),
          recent: set(70, 8, 1),
          sessions: 9,
          counts_rir: true,
          change: 0.1515,
          direction: 'up',
        },
      },
      units,
    );
    expect(line.figure).toBe('+15%');
    expect(line.text.replaceAll('\u00a0', ' ')).toBe(
      'Leg Extension improved the most: 55 kg × 12 → 70 kg × 8 · RIR 1',
    );
    expect(line.to).toBe('/progress/exercises/leg%20extension');
  });

  it('tells how much less a muscle got', () => {
    const line = insightLine(
      { kind: 'muscle_drop', muscle: 'Mid Back', sets_per_week: 4.5, before: 9 },
      units,
    );
    expect(line).toEqual({
      key: 'drop:Mid Back',
      figure: '\u221250%',
      text: 'Mid back got 4.5 sets a week, down from 9',
      to: '/progress/muscles/Mid%20Back',
    });
  });

  it('gives every kind a number and a page', () => {
    const others: TrainingInsight[] = [
      {
        kind: 'stalled',
        exercise_id: 'row',
        exercise_name: null,
        best: 104.8,
        since: '2026-11-20T17:00:00Z',
        weeks: 5,
        sessions_since: 6,
      },
      { kind: 'muscle_idle', muscle: 'Calves', days: 21, last_trained_on: '2026-12-01' },
      { kind: 'longest_run', weeks: 7, ends_with: '2026-12-14', is_running: true },
      { kind: 'record_week', week_start: '2026-12-14', volume: 27_085, previous: 24_000 },
    ];
    for (const insight of others) {
      const line = insightLine(insight, units);
      expect(line.figure).toMatch(/\d/);
      expect(line.to).toMatch(/^\/progress\//);
    }
  });
});
