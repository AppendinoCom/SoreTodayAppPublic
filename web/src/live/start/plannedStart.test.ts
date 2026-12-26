import { describe, expect, it } from 'vitest';
import type { PlannedSession } from '../../api/types';
import { workout as testWorkout } from '../testWorkout';
import { plannedStart } from './plannedStart';
import { smartPath } from '../../smart/smartPath';
import { isSameTraining, startBody, type BeginRequest } from './startRequest';

const TODAY = '2026-12-22';
const start = (kind: string, document: object, day = TODAY) =>
  plannedStart(
    { id: 'p', day, kind, sort_order: 0, document } as unknown as PlannedSession,
    TODAY,
    'Row · 40 min',
  );
const row = { cardio: { type: 'easy', modality: 'rowing' } };

describe('starting an item of the weekly plan', () => {
  it('starts cardio as the item, called as the plan shows it', () => {
    const request = start('cardio', row);
    expect(request).toMatchObject({ from: 'planned', sessionId: 'p' });
    expect(startBody(request as BeginRequest, 'w')).toEqual({
      id: 'w',
      planned_session_id: 'p',
      name: 'Row · 40 min',
    });
  });

  it('goes back into the workout the item already became', () => {
    const workout = testWorkout([]);
    expect(isSameTraining(start('cardio', { ...row, workoutId: workout.id })!, workout)).toBe(true);
    expect(isSameTraining(start('cardio', row)!, workout)).toBe(false);
  });

  it('starts lifting by its program day, its routine or empty', () => {
    const day = { source: 'program', programId: 'x', weekNumber: 2, dayId: 'd' };
    expect(start('strength', { strength: day })).toEqual({
      ...{ from: 'day', programId: 'x', week: 2, dayId: 'd' },
    });
    expect(start('strength', { strength: { source: 'routine', routineId: 'r' } })).toEqual({
      ...{ from: 'routine', routineId: 'r' },
    });
    expect(start('strength', { activity: { type: 'strength' } })).toEqual({ from: 'empty' });
  });

  it('opens a Smart workout set as the plan has it', () => {
    const upper = start('strength', { minutes: 45, strength: { source: 'smart', focus: 'upper' } });
    expect(upper).toEqual({ from: 'smart', focus: 'upper', minutes: 45, sessionId: 'p' });
    if (upper?.from !== 'smart') throw new Error('Not a Smart workout');
    expect(smartPath(upper)).toBe('/workouts/smart?focus=upper&minutes=45&item=p');
    const auto = start('strength', { strength: { source: 'smart', focus: 'auto' } });
    expect(auto).toEqual({ from: 'smart', focus: null, minutes: null, sessionId: 'p' });
    const running = testWorkout([]);
    expect(isSameTraining(upper, { ...running, name: 'Smart · Upper' })).toBe(true);
    expect(isSameTraining(upper, { ...running, name: 'Smart · Lower' })).toBe(false);
    expect(isSameTraining(auto!, { ...running, name: 'Smart · Lower' })).toBe(true);
    expect(isSameTraining(auto!, { ...running, name: 'Upper' })).toBe(false);
  });

  it('starts nothing that is over, off or resting', () => {
    const none = [
      start('rest', {}),
      start('cardio', row, '2026-12-21'),
      start('cardio', { ...row, activity: { type: 'other', done: true } }),
      start('cardio', { ...row, activity: { type: 'other', skipped: true } }),
      start('cardio', { activity: { type: 'hardDay' } }),
    ];
    expect(none.every((request) => request === null)).toBe(true);
  });
});
