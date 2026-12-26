import { describe, expect, it } from 'vitest';
import { lastTimeText, planStandingOf, workoutTitle } from './standing';
import { exercise } from './testWorkout';

const bench = (more: Parameters<typeof exercise>[2]) => exercise('Bench', [], more);

describe('when an exercise was trained last', () => {
  it('is said with the week of its program, and by its day alone without one', () => {
    const at = '2026-12-18T10:00:00.000Z';
    expect(lastTimeText(bench({ last_time: { at, week: 3 } }))).toBe(
      'Last time Fri, Dec 18, week 3',
    );
    expect(lastTimeText(bench({ last_time: { at, week: null } }))).toBe('Last time Fri, Dec 18');
  });

  it('tells the first time from one not known yet', () => {
    expect(lastTimeText(bench({ last_time: null }))).toBe('First time on this exercise');
    expect(lastTimeText(bench({}))).toBeNull();
  });
});

describe('how an exercise stands to the plan', () => {
  it('names a stand-in, and in a program what the day does not have', () => {
    const program = { is_free: false };
    expect(planStandingOf(bench({}), program)).toBeNull();
    expect(planStandingOf(bench({ swapped: true }), program)).toBe('Alternative');
    expect(planStandingOf(bench({ slot_id: null }), program)).toBe('Outside the plan');
    expect(planStandingOf(bench({ slot_id: null }), { is_free: true })).toBeNull();
  });
});

describe('what a workout is called', () => {
  it('is its name, but for intervals made one steady part today', () => {
    expect(workoutTitle({ name: null, readiness: null })).toBe('Workout');
    const main = { seconds_before: 600, seconds_after: 420, zone: 2 };
    const eased = (intervals: { rounds: number; seconds: number } | null) => ({
      ...{ level: 'lighter' as const, score: 28, cardio_only: true },
      cardio_change: { ...main, intervals },
    });
    const name = 'Intervals';
    expect(workoutTitle({ name, readiness: eased({ rounds: 4, seconds: 60 }) })).toBe(
      'Steady · zone 2',
    );
    expect(workoutTitle({ name, readiness: eased(null) })).toBe('Intervals');
  });
});
