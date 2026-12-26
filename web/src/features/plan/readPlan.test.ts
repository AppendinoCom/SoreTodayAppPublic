import { describe, expect, it } from 'vitest';
import type { PlannedSession } from '../../api/types';
import { TEST_CATALOGUE } from '../../cardio/testCatalogue';
import type { CardioSession } from '../../cardio/types';
import type { PlanContext } from './planItem';
import { readPathOf, requestOfItem, sessionRows } from './readPlan';

const item = (kind: PlannedSession['kind'], document: PlannedSession['document']) =>
  ({ id: 'i', day: '2026-12-23', kind, sort_order: 0, document }) as PlannedSession;

describe('where a client reads an item of the plan', () => {
  it('is its cardio, its program day or its routine', () => {
    expect(readPathOf(item('cardio', {}))).toBe('/workouts/plan/i?day=2026-12-23');
    const day = { source: 'program', programId: 'p', weekNumber: 2, dayId: 'd' } as const;
    expect(readPathOf(item('strength', { strength: day }))).toBe(
      '/workouts/programs/p/plan?week=2&day=d',
    );
    const routine = { source: 'routine', routineId: 'r' } as const;
    expect(readPathOf(item('strength', { strength: routine }))).toBe('/workouts/routines/r/plan');
  });

  it('is nowhere for a rest day and a workout made on the day', () => {
    expect(readPathOf(item('rest', {}))).toBeNull();
    expect(readPathOf(item('strength', { strength: { source: 'smart' } }))).toBeNull();
    expect(readPathOf(item('strength', {}))).toBeNull();
  });
});

describe('the session a client reads', () => {
  const context: PlanContext = {
    ...{ catalogue: TEST_CATALOGUE, routines: [] },
    ...{ fromKm: (km) => km, toKm: (km) => km },
  };

  it('is the one built from blocks, else what the activity comes to', () => {
    const activity = { type: 'run', effort: 'hard' } as const;
    expect(requestOfItem(item('cardio', { minutes: 40, activity }), context)).toEqual({
      ...{ minutes: 40, activity: expect.objectContaining({ type: 'run', effort: 'hard' }) },
    });
    const segments = [{ seconds: 600, cardio: { kind: 'steady' } }] as never;
    expect(requestOfItem(item('cardio', { activity, cardio: { segments } }), context)).toEqual({
      slot: { sets: segments },
    });
  });

  it('has a line for each kind of part of a block', () => {
    const part = (block: number, kind: string, seconds: number, zone: number) =>
      ({ block, kind, seconds, zone_from: zone, zone_to: zone }) as CardioSession['parts'][number];
    const session = {
      type: 'intervals' as const,
      parts: [
        ...[part(0, 'warmup', 600, 2), part(1, 'work', 90, 5), part(1, 'recovery', 60, 1)],
        ...[part(1, 'work', 90, 5), part(1, 'recovery', 60, 1)],
      ],
      segments: [{ seconds: 600 }, { meters: 400 }, { seconds: 60 }, { meters: 400 }] as never,
    };
    const rows = sessionRows(session, { bounds: [120, 140, 155, 170], unit: 'km' });
    expect(rows.map(({ label, target, amount }) => [label, target, amount])).toEqual([
      ['Warm-up', 'Zone 2 · 120–139 bpm', '10:00'],
      ['Work', 'Zone 5 · 170 bpm and up', '2 × 400 m'],
      ['Rest', 'Zone 1 · Up to 119 bpm', '2 × 1:00'],
    ]);
    const walks = sessionRows({ ...session, type: 'runWalk' }, { bounds: null, unit: 'km' });
    expect(walks.map(({ label }) => label)).toEqual(['Warm-up', 'Run', 'Walk']);
  });
});
