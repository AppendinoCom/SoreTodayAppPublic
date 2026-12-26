import { describe, expect, it } from 'vitest';
import { filterOptions, matchesHistory } from './historyFilter';

const session = (day: string, program: [string, number, number] | null) => ({
  started_at: `${day}T17:00:00.000Z`,
  program: program && {
    program_id: program[0],
    name: program[0].toUpperCase(),
    cycle: program[1],
    week_number: program[2],
    day_id: 'a',
  },
});

const sessions = [
  session('2026-04-20', ['block', 2, 1]),
  session('2026-04-12', null),
  session('2026-04-08', ['block', 1, 3]),
  session('2026-04-01', ['block', 1, 2]),
];

describe('narrowing the history of an exercise', () => {
  it('offers the runs, the latest first, with their weeks in order', () => {
    const { cycles, hasOutside, canNarrow } = filterOptions(sessions);
    expect(cycles).toEqual([
      { key: 'block:2', programId: 'block', programName: 'BLOCK', cycle: 2, weeks: [1] },
      { key: 'block:1', programId: 'block', programName: 'BLOCK', cycle: 1, weeks: [2, 3] },
    ]);
    expect([hasOutside, canNarrow]).toEqual([true, true]);
  });

  it('has nothing to offer for one week of one run or only free workouts', () => {
    expect(filterOptions(sessions.slice(0, 1)).canNarrow).toBe(false);
    expect(filterOptions(sessions.slice(1, 2)).canNarrow).toBe(false);
    expect(filterOptions(sessions.slice(2)).canNarrow).toBe(true);
  });

  it('lets through a run, one week of it, or what no program planned', () => {
    const count = (filter: Parameters<typeof matchesHistory>[1]) =>
      sessions.filter((entry) => matchesHistory(entry, filter)).length;
    expect(count({ kind: 'all' })).toBe(4);
    expect(count({ kind: 'outside' })).toBe(1);
    expect(count({ kind: 'cycle', cycle: 'block:1', week: null })).toBe(2);
    expect(count({ kind: 'cycle', cycle: 'block:1', week: 3 })).toBe(1);
  });
});
