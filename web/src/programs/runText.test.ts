import { describe, expect, it } from 'vitest';
import { nextCycleQuestion, restartQuestion, switchQuestion } from './runText';

describe('what is asked about a run', () => {
  it('names the cycle after this one, and a run where the weeks are cycles', () => {
    expect(nextCycleQuestion('Week', 1)).toMatchObject({
      title: 'Start cycle 2?',
      body: 'The program starts again from week 1. Everything you logged in cycle 1 stays in your history.',
    });
    expect(nextCycleQuestion('Cycle', 2).title).toBe('Start run 3?');
    expect(nextCycleQuestion('Cycle', 2).body).toContain('from cycle 1.');
  });

  it('says how many workouts starting over deletes', () => {
    expect(restartQuestion('Week', 1, 1).body).toMatch(/^The 1 workout of this cycle is deleted/);
    expect(restartQuestion('Cycle', 2, 7)).toMatchObject({
      title: 'Restart run 2?',
      confirm: 'Delete and restart',
    });
    expect(restartQuestion('Cycle', 2, 7).body).toMatch(/^All 7 workouts of this run are deleted/);
  });

  it('keeps the program left behind', () => {
    expect(switchQuestion('PPL', 'BLOCK').title).toBe('Switch to PPL?');
    expect(switchQuestion('PPL', 'BLOCK').body).toMatch(/^BLOCK keeps its cycle/);
    expect(switchQuestion('PPL', null).confirm).toBe('Start');
  });
});
