import { describe, expect, it } from 'vitest';
import type { CoachFeedEvent } from '../../../api/types';
import { feedPath, feedText, feedWhen, programWeek } from './overviewFormat';

const client = {
  user_id: '00000000-0000-4000-8000-000000000001',
  member_id: 'D5RCMF5H',
  display_name: 'Sam Client',
  relationship_id: '00000000-0000-4000-8000-000000000002',
  since: '2026-12-20T00:00:00.000Z',
};

describe('feedWhen', () => {
  // Bug 2026-12-21: a session missed on Sunday read "Planned Mon, Dec 21, 00:59" in Bratislava,
  // the end of Sunday in UTC shown in local time.
  it('gives the day a missed session was planned for', () => {
    const missed: CoachFeedEvent = {
      kind: 'planned_missed',
      at: '2026-12-20T23:59:59.000Z',
      client,
      title: 'Hinge & Pull',
      workout_id: null,
      records: null,
      planned_id: 'p-1',
      program_name: null,
      week_number: null,
      day: '2026-12-20',
    };
    expect(feedWhen(missed)).toBe('Planned Sun, Dec 20');
    expect(feedPath(missed)).toBe(`/coaching/clients/${client.user_id}?day=2026-12-20`);
  });

  it('gives the finish time of a workout', () => {
    const finished: CoachFeedEvent = {
      kind: 'workout_finished',
      at: '2026-12-21T07:50:00.000Z',
      client,
      title: 'Squat & Press',
      workout_id: 'w-1',
      records: 2,
      planned_id: null,
      program_name: null,
      week_number: null,
      day: null,
    };
    expect(feedWhen(finished)).toMatch(/^Finished Mon, Dec 21, 2026/);
    expect(feedPath(finished)).toBe(`/coaching/clients/${client.user_id}/workouts/w-1`);
  });

  it('says which day of which program a client skipped', () => {
    const skipped: CoachFeedEvent = {
      kind: 'day_skipped',
      at: '2026-12-21T07:50:00.000Z',
      client,
      title: 'Lower B',
      workout_id: null,
      records: null,
      planned_id: null,
      program_name: 'Hypertrophy Base',
      week_number: 6,
      day: null,
    };
    expect(feedText(skipped)).toBe('Sam Client skipped Week 6 · Lower B of Hypertrophy Base');
    expect(feedWhen(skipped)).toMatch(/^Skipped Mon, Dec 21, 2026/);
    expect(feedPath(skipped)).toBe(`/coaching/clients/${client.user_id}`);
  });
});

describe('programWeek', () => {
  it('tells a run that has not begun by its first day, not as week 1', () => {
    const program = {
      id: 'p',
      name: 'Base',
      cycle: 1,
      week: 1,
      weeks: 4,
      paused: false,
      starts_on: '2026-12-28',
      ends_soon: false,
    };
    expect(programWeek(program)).toBe('Starts Mon, Dec 28');
    expect(programWeek({ ...program, starts_on: null, week: 2 })).toBe('Week 2 of 4');
  });
});
