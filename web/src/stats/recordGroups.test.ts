import { describe, expect, it } from 'vitest';
import type { RecordEvent } from '../api/types';
import {
  ANY_RECORD,
  countRecords,
  filterRecords,
  groupRecords,
  groupsByWorkout,
  tellingFirst,
} from './recordGroups';

const event = (
  exercise: string,
  kind: RecordEvent['kind'],
  day: string,
  muscles: string[] = ['Chest'],
): RecordEvent => ({
  workout_id: `w-${day}`,
  started_at: `${day}T17:00:00.000Z`,
  exercise_id: exercise,
  exercise_name: exercise.toUpperCase(),
  kind,
  value: 1,
  previous: 0,
  previous_weight: null,
  weight: null,
  reps: null,
  seconds: null,
  meters: null,
  muscles,
});

const events = [
  event('curl', 'volume', '2026-04-20', ['Biceps']),
  event('curl', 'weight', '2026-04-20', ['Biceps']),
  event('press', 'reps', '2026-04-20', ['Chest', 'Triceps']),
  event('press', 'weight', '2026-04-14'),
];

describe('the timeline of records', () => {
  it('puts the records of an exercise in a workout together, the telling one first', () => {
    const groups = groupRecords(events);
    expect(groups.map(({ name, day }) => [name, day])).toEqual([
      ['CURL', '2026-04-20'],
      ['PRESS', '2026-04-20'],
      ['PRESS', '2026-04-14'],
    ]);
    expect(groups[0]?.events.map(({ kind }) => kind)).toEqual(['weight', 'volume']);
    expect(
      groupsByWorkout(groups).map(({ workoutId, groups: own }) => [workoutId, own.length]),
    ).toEqual([
      ['w-2026-04-20', 2],
      ['w-2026-04-14', 1],
    ]);
  });

  it('narrows to a kind and a muscle', () => {
    expect(filterRecords(events, ANY_RECORD)).toHaveLength(4);
    expect(filterRecords(events, { kind: 'weight', muscle: '' })).toHaveLength(2);
    expect(filterRecords(events, { kind: 'weight', muscle: 'Biceps' })).toHaveLength(1);
  });

  it('counts by what is asked, the most first', () => {
    expect(countRecords(events, ({ muscles }) => muscles)).toEqual([
      { key: 'Biceps', count: 2 },
      { key: 'Chest', count: 2 },
      { key: 'Triceps', count: 1 },
    ]);
  });
});

describe('tellingFirst', () => {
  it('keeps the order of the workouts and puts the telling record of each first', () => {
    const events = [
      event('squat', 'volume', '2026-04-20'),
      event('squat', 'weight', '2026-04-20'),
      event('squat', 'reps', '2026-04-13'),
      event('squat', 'oneRepMax', '2026-04-13'),
    ];
    expect(tellingFirst(events).map(({ workout_id: id, kind }) => [id, kind])).toEqual([
      ['w-2026-04-20', 'weight'],
      ['w-2026-04-20', 'volume'],
      ['w-2026-04-13', 'oneRepMax'],
      ['w-2026-04-13', 'reps'],
    ]);
  });
});
