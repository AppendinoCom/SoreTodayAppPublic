import { describe, expect, it } from 'vitest';
import type { LiveWorkout, SheetChange } from '../api/types';
import { withPending } from './projection';
import { exercise, line, loggedAs, tipOf, workout } from './testWorkout';
import { rowKey } from './types';

const bench = () => exercise('bench', [line('warmup', 0), line('working', 0), line('working', 1)]);
const row = () => exercise('row', [line('working', 0)]);

const PLACE = { exercise_id: 'bench', slot_id: 'slot-bench' };
const after = (start: LiveWorkout, ...changes: SheetChange[]) =>
  withPending(
    start,
    changes.map((change, index) => ({ id: String(index), change })),
  );
const texts = (shown: LiveWorkout) =>
  shown.exercises.map((each) =>
    each.lines.map((l) => `${l.type}${l.set_index}${l.logged ? '*' : ''}`),
  );

describe('changes shown before the server has them', () => {
  it('leave the workout as it is without any', () => {
    const start = workout([bench()]);
    expect(withPending(start, [])).toBe(start);
  });

  it('log a set, and going on ends a pause', () => {
    const start = workout([bench()], { paused_at: '2026-12-22T09:10:00.000Z' });
    const shown = after(start, {
      ...{ kind: 'log_set', ...PLACE, type: 'working', set_index: 0 },
      values: { weight: 80, reps: 8 },
    });
    expect(texts(shown)).toEqual([['warmup0', 'working0*', 'working1']]);
    expect(shown.exercises[0]!.lines[1]!.logged).toMatchObject({ weight: 80, reps: 8, rir: null });
    expect(shown).toMatchObject({ done_sets: 1, total_sets: 2, paused_at: null });
  });

  it('drop the tip of a drop set once the set it starts from changes', () => {
    const tip = tipOf({ weight: 60 });
    const lines = [line('warmup', 0), line('working', 0), line('working', 1, { tip })];
    const start = workout([exercise('bench', [...lines, line('drop', 0, { tip })])]);
    const tips = (type: string) =>
      after(start, {
        ...{ kind: 'log_set', ...PLACE, type, set_index: 0, values: { weight: 80, reps: 8 } },
      } as SheetChange).exercises[0]!.lines.map((each) => each.tip?.weight ?? null);
    expect(tips('working')).toEqual([null, null, 60, null]);
    expect(tips('warmup')).toEqual([null, null, 60, 60]);
  });

  it('take the ease of the day off, and leave its sets to the server', () => {
    const readiness = {
      level: 'lighter' as const,
      score: 31,
      cardio_only: false,
      cardio_change: null,
    };
    const start = { ...workout([bench()]), readiness };
    const shown = after(start, { kind: 'undo_readiness' });
    expect(shown.readiness).toBeNull();
    expect(texts(shown)).toEqual(texts(start));
  });

  it('take a set back', () => {
    const start = workout([
      exercise('bench', [line('working', 0, { logged: loggedAs('working', 0) })]),
    ]);
    const change = { kind: 'unlog_set', ...PLACE, type: 'working', set_index: 0 } as const;
    expect(texts(after(start, change))).toEqual([['working0']]);
  });

  it('add a set after its kind and take one out without renumbering the rest', () => {
    const start = workout([bench()]);
    const shown = after(
      start,
      { kind: 'add_set', ...PLACE, type: 'working', set_index: 2 },
      { kind: 'remove_set', ...PLACE, type: 'working', set_index: 0 },
    );
    expect(texts(shown)).toEqual([['warmup0', 'working1', 'working2']]);
    expect(shown.exercises[0]!.removed_sets).toEqual({ working: [0] });
  });

  it('forget the place of an added set that was taken out again', () => {
    const shown = after(
      workout([bench()]),
      { kind: 'add_set', ...PLACE, type: 'working', set_index: 2 },
      { kind: 'remove_set', ...PLACE, type: 'working', set_index: 2 },
    );
    expect(texts(shown)).toEqual([['warmup0', 'working0', 'working1']]);
    expect(shown.exercises[0]!.removed_sets).toEqual({});
  });

  it('keep the last set that counts', () => {
    const shown = after(workout([bench()]), {
      ...{ kind: 'remove_set', ...PLACE, type: 'working', set_index: 0 },
    });
    expect(shown.exercises[0]!.lines.map((l) => l.removable)).toEqual([true, false]);
  });

  it('count a skipped exercise only for what was done', () => {
    const shown = after(workout([bench(), row()]), {
      ...{ kind: 'skip_exercise', ...PLACE, skipped: true },
    });
    expect(shown).toMatchObject({ done_sets: 0, total_sets: 1 });
  });

  it('put the exercises in another order and take one out', () => {
    const start = workout([bench(), row()]);
    const ordered = after(start, {
      ...{ kind: 'order_exercises', places: ['slot-row', 'slot-bench'] },
    });
    expect(ordered.exercises.map((each) => each.name)).toEqual(['row', 'bench']);
    const removed = after(start, { kind: 'remove_exercise', ...PLACE });
    expect(removed.exercises.map((each) => each.name)).toEqual(['row']);
  });
});

it('names a row by its exercise and place', () => {
  expect(rowKey('s1/bench', { type: 'working', set_index: 2 })).toBe('s1/bench|working|2');
});
