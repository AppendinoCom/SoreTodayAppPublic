import { describe, expect, it } from 'vitest';
import { TEST_CATALOGUE } from '../../cardio/testCatalogue';
import { planItem, planWeek, TODAY as WEDNESDAY } from '../../programs/testWeek';
import { setPlanTexts } from '../../text/planTexts';
import { keptItems, programDaysOf, weekColumns, type HomeItem, type WeekSource } from './homeWeek';

const TODAY = '2026-12-22';
const item = (over: Partial<HomeItem>): HomeItem => ({
  ...{ id: 's', day: '2026-12-24', kind: 'strength', document: {}, status: 'upcoming' },
  ...over,
});

const source: WeekSource = {
  days: ['2026-12-21', TODAY, WEDNESDAY, '2026-12-24'],
  today: TODAY,
  workouts: [],
  items: [],
  programDays: new Map(),
  standing: [],
  routineName: (id) => (id === 'r1' ? 'Pull' : undefined),
  catalogue: TEST_CATALOGUE,
  hasProgram: true,
};
const states = (over: Partial<WeekSource>) =>
  weekColumns({ ...source, ...over }).map((c) => c.entries.map((e) => `${e.state} ${e.title}`));

describe('the week on Home', () => {
  it('has the days of the program where the weekly plan has them, today’s as up next', () => {
    const programDays = new Map([
      [TODAY, 'Day 4: Arms'],
      ['2026-12-24', 'Day 5: Legs'],
    ]);
    expect(states({ programDays })).toEqual([
      [],
      ['next Day 4: Arms'],
      [],
      ['planned Day 5: Legs'],
    ]);
  });

  it('knows a trained day again under its translated name', () => {
    setPlanTexts({ Push: 'Tlaky' });
    const items = [item({ day: TODAY, document: { title: 'Push' } })];
    const workouts = [{ id: 'w', day: TODAY, title: 'Tlaky', finished: true }];
    expect(states({ items, workouts })).toEqual([[], ['done Tlaky'], [], []]);
    setPlanTexts({});
  });

  it('shows an item once: as its workout when it was trained', () => {
    const items = [
      item({ id: 'a', day: '2026-12-21', document: { title: 'Push', workoutId: 'w' } }),
      item({ id: 'b', day: WEDNESDAY, kind: 'rest' }),
      item({ id: 'c', document: { strength: { routineId: 'r1' } } }),
    ];
    const workouts = [{ id: 'w', day: '2026-12-21', title: 'Push day', finished: true }];
    expect(states({ items, workouts })).toEqual([
      ['done Push day'],
      [],
      ['rest Rest'],
      ['planned Pull'],
    ]);
  });

  it('has a day of the program being trained once, as in progress', () => {
    const programDays = new Map([[TODAY, 'Upper A']]);
    const workouts = [{ id: 'w', day: TODAY, title: 'Upper A', finished: false }];
    expect(states({ programDays, workouts })[1]).toEqual(['running Upper A']);
    const other = [{ id: 'w', day: TODAY, title: 'Run', finished: false }];
    expect(states({ programDays, workouts: other })[1]).toEqual(['running Run', 'next Upper A']);
  });

  it('does not plan again what was trained that day', () => {
    const day = '2026-12-21';
    const items = [
      item({ id: 'a', day, document: { title: 'Squat & Press', minutes: 60 } }),
      item({ id: 'b', day, kind: 'cardio', document: { title: 'Easy ride' }, status: 'missed' }),
      item({ id: 'c', day, document: { title: 'Pull' }, status: 'done' }),
    ];
    const workouts = [{ id: 'w', day, title: 'squat & press', finished: true }];
    expect(states({ items, workouts })[0]).toEqual(['done squat & press', 'planned Easy ride']);
    // One the lifter only marked as done has no workout to show in its place.
    expect(states({ items: items.slice(2) })[0]).toEqual(['done Pull']);
  });

  it('says what became of an item that was not done', () => {
    const detail = (status: HomeItem['status']) =>
      weekColumns({ ...source, items: [item({ day: TODAY, status })] })[1]?.entries[0]?.detail;
    expect(detail('skipped')).toBe('Skipped');
    expect(detail('missed')).toBe('Missed');
    expect(detail('today')).toBeNull();
  });

  it('falls back to the standing week on days without anything of their own', () => {
    const standing = [
      { day: WEDNESDAY, routine_id: 'r1' },
      { day: '2026-12-24', routine_id: 'gone' },
    ];
    expect(states({ standing, hasProgram: false })).toEqual([[], [], ['planned Pull'], []]);
    // A program takes its place, as on the weekly plan.
    expect(states({ standing }).flat()).toEqual([]);
  });

  it('reads the kept items and the program days of the weekly plan', () => {
    const at = { program_id: 'p', week_number: 6, day_id: 'd4', name: 'Day 4: Arms' };
    const items = [planItem('a', WEDNESDAY), planItem('b', WEDNESDAY, { is_proposed: true })];
    const week = planWeek(items, {}, { [WEDNESDAY]: { program_day: at } });
    expect(keptItems(week).map(({ id }) => id)).toEqual(['a']);
    expect(programDaysOf(week)).toEqual(new Map([[WEDNESDAY, 'Day 4: Arms']]));
    expect(keptItems(undefined)).toEqual([]);
  });
});
