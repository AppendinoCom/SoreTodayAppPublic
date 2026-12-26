import { describe, expect, it } from 'vitest';
import { applySlotPatch, resolveProgramDay, resolveRunDay } from './program-day.js';
import { nextPosition, type RunWorkout } from './run-position.js';
import { plannedWeek, weekdayOf, weekStart } from './week-plan.js';

const program = {
  id: 'p',
  name: 'P',
  days: [
    {
      id: 'a',
      name: 'Upper',
      slots: [
        { id: 'a.1', exercise: 'bench', sets: [{ x: 3, reps: '8' }] },
        { id: 'a.2', exercise: 'row', weeks: [2] },
      ],
    },
    { id: 'rest', name: 'Rest' },
    { id: 'b', name: 'Lower', slots: [{ id: 'b.1', exercise: 'squat' }] },
  ],
  weeks: [
    {},
    {
      dayNames: { a: 'Upper (heavy)' },
      order: { a: ['a.2', 'a.1'] },
      patches: { 'a.1': { sets: [{ x: 5, reps: '5' }], note: null } },
    },
  ],
};

const workout = (week: number, day: string, start: string, done = true): RunWorkout => ({
  startedAt: start,
  completedAt: done ? start : null,
  programId: 'p',
  cycle: 1,
  weekNumber: week,
  dayId: day,
});

describe('program day', () => {
  it('applies the week: slots of the week, order, name and patches', () => {
    expect(resolveProgramDay(program, 1, 'a')?.slots.map((s) => s['id'])).toEqual(['a.1']);
    const heavy = resolveProgramDay(program, 2, 'a');
    expect(heavy?.name).toBe('Upper (heavy)');
    expect(heavy?.slots.map((s) => s['id'])).toEqual(['a.2', 'a.1']);
    expect(heavy?.slots[1]?.['sets']).toEqual([{ x: 5, reps: '5' }]);
    expect(resolveProgramDay(program, 1, 'nope')).toBeNull();
  });

  it('never patches the id or the weeks of a slot, and null removes a field', () => {
    expect(
      applySlotPatch({ id: 's', note: 'x', weeks: [1] }, { id: 't', weeks: [], note: null }),
    ).toEqual({
      id: 's',
      weeks: [1],
    });
  });

  it("puts the lifter's latest change in force by then on top", () => {
    const change = (week: number, exercise: string, changedAt: string) => ({
      slotId: 'b.1',
      cycle: 1,
      weekNumber: week,
      dayId: 'b',
      patch: { exercise },
      changedAt,
    });
    const changes = [
      change(1, 'front-squat', '2026-12-01'),
      change(1, 'hack', '2026-12-02'),
      change(2, 'leg-press', '2026-12-03'),
    ];
    const at = (week: number) =>
      resolveRunDay(program, changes, { cycle: 1, weekNumber: week, dayId: 'b' });
    expect(at(1)?.slots[0]?.['exercise']).toBe('hack');
    expect(at(2)?.slots[0]?.['exercise']).toBe('leg-press');
  });
});

describe('run position', () => {
  const run = { programId: 'p', cycle: 1, pointer: null };

  it('starts at the first training day and skips rest days', () => {
    expect(nextPosition(program, [], run, [])).toEqual({ weekNumber: 1, dayId: 'a' });
    const done = [workout(1, 'a', '2026-12-01T10:00:00Z')];
    expect(nextPosition(program, [], run, done)).toEqual({ weekNumber: 1, dayId: 'b' });
  });

  it('stays on a day left unfinished and ends after the last day', () => {
    expect(
      nextPosition(program, [], run, [workout(1, 'b', '2026-12-01T10:00:00Z', false)]),
    ).toEqual({
      weekNumber: 1,
      dayId: 'b',
    });
    expect(nextPosition(program, [], run, [workout(2, 'b', '2026-12-01T10:00:00Z')])).toBeNull();
  });

  it('follows the pointer until a workout starts after it', () => {
    const pointed = {
      ...run,
      pointer: { weekNumber: 2, dayId: 'b', setAt: '2026-12-02T00:00:00Z' },
    };
    expect(nextPosition(program, [], pointed, [])).toEqual({ weekNumber: 2, dayId: 'b' });
    const later = [workout(1, 'a', '2026-12-03T10:00:00Z')];
    expect(nextPosition(program, [], pointed, later)).toEqual({ weekNumber: 1, dayId: 'b' });
  });

  it('goes on after a day the plan no longer trains', () => {
    expect(nextPosition(program, [], run, [workout(1, 'rest', '2026-12-01T10:00:00Z')])).toEqual({
      weekNumber: 1,
      dayId: 'b',
    });
  });
});

describe('week plan', () => {
  it('knows weekdays and Mondays', () => {
    expect(weekdayOf('2026-12-06')).toBe(7);
    expect(weekStart('2026-12-06')).toBe('2026-11-30');
  });

  it('applies the moves of the week, trading days', () => {
    const plan = new Map([
      [1, 'push'],
      [3, 'pull'],
    ]);
    const moves = [
      { from: '2026-11-30', to: '2026-12-02', movedAt: '2026-11-30T06:00:00Z' },
      { from: '2026-11-23', to: '2026-11-24', movedAt: '2026-11-23T06:00:00Z' },
    ];
    const week = plannedWeek(plan, moves, '2026-12-03');
    expect(week.map((d) => d.routineId)).toEqual(['pull', null, 'push', null, null, null, null]);
  });
});
