import { describe, expect, it } from 'vitest';
import type { ProgramSummary, RunDay, RunDays } from '../../api/types';
import { runLabel } from './runLabel';

/** A run started in week 1 whose stored pointer never moved, as the demo lifter's does. */
function program(run: Partial<NonNullable<ProgramSummary['run']>> | null = {}): ProgramSummary {
  return {
    id: 'min-max',
    updated_at: '2026-12-21T09:00:00.000000Z',
    name: 'Min-Max 4x Program',
    run:
      run === null
        ? null
        : {
            id: 'min-max',
            updated_at: '2026-12-21T09:00:00.000000Z',
            cycle: 1,

            is_active: true,
            started_at: '2026-11-09T08:00:00.000000Z',
            paused_at: null,
            next_week_number: null,
            next_day_id: null,
            next_set_at: null,
            skipped_days: [],
            ...run,
          },
  };
}

const day = (dayId: string, status: RunDay['status'], name: string | null = null): RunDay => ({
  week_number: 6,
  day_id: dayId,
  day_name: name,
  status,
  workout_id: null,
});

function days(next: RunDays['next'], cycle = 1): RunDays {
  return {
    program_id: 'min-max',
    program_name: 'Min-Max 4x Program',
    cycle,
    logged_workouts: 0,
    paused: false,
    starts_on: null,
    next,
    weeks: [
      {
        week_number: 6,
        days: [
          day('d1', 'done'),
          day('d2', 'done'),
          day('r', 'rest'),
          day('d3', 'done'),
          day('d4', 'up_next'),
        ],
      },
    ],
    leftover: null,
  };
}

describe('runLabel', () => {
  it('says the day up next of a running program, not "Cycle done" from a pointer never stored', () => {
    const view = days({ week_number: 6, day_id: 'd4', day_name: 'Day 4: Arms/Delts' });
    expect(runLabel(program(), view)).toBe('Week 6 · Day 4: Arms/Delts');
  });

  it('says when a program meant for later begins', () => {
    const next = { week_number: 1, day_id: 'd1', day_name: 'Day 1' };
    const view = { ...days(next), starts_on: '2027-01-04' };
    expect(runLabel(program(), view)).toMatch(/^Starts Mon, Jan 4/);
  });

  it('follows a skip: the day up next of the run days, wherever the pointer stands', () => {
    const view = days({ week_number: 7, day_id: 'd1', day_name: 'Day 1: Full Body' });
    expect(runLabel(program({ next_week_number: 6, next_day_id: 'd4' }), view)).toBe(
      'Week 7 · Day 1: Full Body',
    );
  });

  it('counts the training days of the week for a day without a name', () => {
    expect(runLabel(program(), days({ week_number: 6, day_id: 'd4', day_name: null }))).toBe(
      'Week 6 · Day 4',
    );
  });

  it('names the cycle from the second one on', () => {
    const view = days({ week_number: 1, day_id: 'd1', day_name: 'Day 1: Full Body' }, 2);
    expect(runLabel(program({ cycle: 2 }), view)).toBe('Cycle 2 · Week 1 · Day 1: Full Body');
    expect(runLabel(program({ cycle: 2 }), view, 'Cycle')).toBe(
      'Run 2 · Cycle 1 · Day 1: Full Body',
    );
  });

  it('says "Cycle done" only once no day is left', () => {
    expect(runLabel(program(), days(null))).toBe('Cycle done');
    expect(runLabel(program(), days(null), 'Cycle')).toBe('Run done');
  });

  it('says the cycle alone until the days arrive', () => {
    expect(runLabel(program(), undefined)).toBe('Cycle 1');
  });

  it('keeps the labels of a run that is not going', () => {
    expect(runLabel(program(null), undefined)).toBe('Not started');
    expect(runLabel(program({ paused_at: '2026-12-20T09:00:00.000000Z' }), undefined)).toBe(
      'Paused',
    );
    expect(runLabel(program({ is_active: false }), undefined)).toBe('Not running');
  });
});
