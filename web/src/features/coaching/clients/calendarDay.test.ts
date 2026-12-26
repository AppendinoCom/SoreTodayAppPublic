import { describe, expect, it } from 'vitest';
import type { CoachClientCalendar } from '../../../api/types';
import { itemsOf, plannedState, plannedTitle, type CalendarSession } from './calendarDay';

const day = '2026-12-21';

function planned(id: string, document: CalendarSession['document']): CalendarSession {
  return {
    id,
    day,
    kind: 'strength',
    sort_order: 0,
    document,
    status: 'today',
    created_at: '2026-12-20T10:00:00.000000Z',
    edited_at: '2026-12-20T10:00:00.000000Z',
  } as CalendarSession;
}

function calendar(
  workouts: CoachClientCalendar['workouts'],
  plans: CalendarSession[],
): CoachClientCalendar {
  return { workouts, planned: plans, notes: [] } as unknown as CoachClientCalendar;
}

const squat = {
  id: 'w1',
  title: 'Squat & Press',
  day,
  started_at: `${day}T08:00:00Z`,
  finished: true,
};

describe('itemsOf', () => {
  it('drops the planned session a workout was started from', () => {
    const items = itemsOf(
      calendar([squat], [planned('p1', { title: 'Legs', workoutId: 'w1' })]),
      day,
    );
    expect(items.workouts).toHaveLength(1);
    expect(items.planned).toEqual([]);
  });

  it('pairs a workout with a strength session of the same title that day', () => {
    const items = itemsOf(calendar([squat], [planned('p1', { title: 'squat & press' })]), day);
    expect(items.planned).toEqual([]);
  });

  it('keeps a session nothing replaced, and pairs one workout with one session only', () => {
    const plans = [
      planned('p1', { title: 'Squat & Press' }),
      planned('p2', { title: 'Squat & Press' }),
    ];
    const items = itemsOf(calendar([squat], plans), day);
    expect(items.planned.map((p) => p.id)).toEqual(['p2']);
  });

  it('keeps a session of another title open', () => {
    const items = itemsOf(calendar([squat], [planned('p1', { title: 'Pull' })]), day);
    expect(items.planned.map((p) => p.id)).toEqual(['p1']);
  });

  it('keeps a rest day out of the sessions, for the day alone to show', () => {
    const rest = { ...planned('p1', {}), kind: 'rest' } as CalendarSession;
    const items = itemsOf(calendar([], [rest]), day);
    expect(items.planned).toEqual([]);
    expect(items.rest).toEqual([rest]);
    expect(plannedTitle(rest, undefined)).toBe('Rest day');
  });

  it('names a session as the plan does', () => {
    const run = {
      ...planned('p1', { cardio: { modality: 'jump-rope' } }),
      kind: 'cardio',
    } as const;
    expect(plannedTitle(run, undefined)).toBe('Jump rope');
    expect(plannedTitle({ ...run, document: {} }, undefined)).toBe('Cardio');
    expect(plannedTitle(planned('p2', { title: ' Upper ' }), undefined)).toBe('Upper');
  });
});

it('says how a session stands as the feed does: missed and skipped are not planned any more', () => {
  const stateOf = (status: CalendarSession['status'], kind: CalendarSession['kind'] = 'strength') =>
    plannedState({ ...planned('p1', {}), status, kind });
  expect(stateOf('missed')).toBe('Missed');
  expect(stateOf('skipped')).toBe('Skipped');
  expect(stateOf('done')).toBe('Done');
  expect(stateOf('today')).toBe('Planned');
  expect(stateOf('upcoming')).toBe('Planned');
  expect(stateOf('done', 'rest')).toBeNull();
});
