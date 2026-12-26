import { describe, expect, it } from 'vitest';
import type { TrainingProgress } from '../../../api/types';
import { verdictText } from './verdictText';

type Status = TrainingProgress['muscles'][number]['status'];
const muscles = (...statuses: Status[]) =>
  statuses.map((status) => ({
    muscle: 'Chest',
    status,
    change: null,
    lifts: [],
    earlier_sets_per_week: 8,
    recent_sets_per_week: 8,
    no_trend_reason: null,
  }));

describe('the verdict in words', () => {
  it('counts only the muscles that could be judged', () => {
    expect(
      verdictText(
        {
          verdict: 'muscleGrowing',
          change: null,
          goal: 'buildMuscle',
          muscles: muscles('progressing', 'progressing', 'holding', 'notEnoughData'),
        },
        'kg',
      )?.body,
    ).toBe('More weight or reps on 2 of 3 muscles.');
  });

  it('writes a weight loss as a rate in the lifter’s unit', () => {
    const input = { change: -0.4, goal: 'loseFat', muscles: [] };
    expect(verdictText({ ...input, verdict: 'losingKeepingStrength' }, 'kg')?.body).toBe(
      '0.4 kg a week, and your key lifts held.',
    );
  });

  it('says nothing without a log', () => {
    expect(
      verdictText({ verdict: 'noData', change: null, goal: null, muscles: [] }, 'kg'),
    ).toBeNull();
  });
});
