import { describe, expect, it } from 'vitest';
import type { PlannedSet } from '../model';
import { intensityFields } from './setFields';

const labels = (set: PlannedSet, effort: 'rir' | 'rpe' | null = 'rir') =>
  intensityFields(set, effort, () => null).map(({ label }) => label);

describe('the fields of a set after the last one', () => {
  it('are those its kind has', () => {
    expect(labels({ type: 'drop' })).toEqual(['Reps', 'Weight', 'RIR', 'Rest']);
    expect(labels({ type: 'partial' })).toEqual(['Reps', 'Range of motion', 'RIR', 'Rest']);
    expect(labels({ type: 'myoRep' })).toEqual(['Reps', 'RIR', 'Rest']);
    expect(labels({ type: 'extension' })).toEqual(['Reps', 'Technique', 'RIR', 'Rest']);
  });

  it('have a time and a position for a hold, and no reps unless it came with them', () => {
    expect(labels({ type: 'hold' })).toEqual(['Hold', 'Position', 'RIR', 'Rest']);
    expect(labels({ type: 'hold', reps: '5' })).toContain('Reps');
  });

  it('follow the scale of effort, and leave it out where it is not tracked', () => {
    expect(labels({ type: 'drop' }, 'rpe')).toContain('RPE');
    expect(labels({ type: 'drop' }, null)).toEqual(['Reps', 'Weight', 'Rest']);
  });

  it('show a percentage only where the set has one', () => {
    expect(labels({ type: 'drop', percent: '60' })).toContain('% of 1RM');
  });
});
