import { describe, expect, it, vi } from 'vitest';
import type { LiveExercise } from '../../../api/types';
import { sheetItems } from './SheetMenu';
import type { SheetEdits } from './useSheetEdits';

const exercise = (change: Partial<LiveExercise> = {}): LiveExercise =>
  ({
    ...{ key: 's1/squat', exercise_id: 'squat', slot_id: 's1', slot: { id: 's1' } },
    ...{ skipped: false, completed_at: null, removable: true, lines: [{ logged: null }] },
    ...change,
  }) as unknown as LiveExercise;

const logged = { lines: [{ logged: {} }, { logged: null }] } as unknown as Partial<LiveExercise>;

function itemsOf(of: LiveExercise) {
  const sheet = { skip: vi.fn(), reset: vi.fn(), remove: vi.fn() } as unknown as SheetEdits;
  const open = vi.fn();
  const items = sheetItems({ exercise: of, name: 'Squat', sheet }, open);
  const labels = items.filter(({ disabled }) => !disabled).map(({ label }) => label);
  const press = (label: string) => items.find((item) => item.label === label)?.onSelect();
  return { sheet, open, labels, press };
}

describe('the menu of an exercise in a finished workout', () => {
  it('has nothing to reset before anything was done, and removes without asking', () => {
    const { labels, press, sheet, open } = itemsOf(exercise());
    expect(labels).toEqual(['Notes', 'Skip exercise', 'Remove from workout']);
    press('Remove from workout');
    expect(sheet.remove).toHaveBeenCalledOnce();
    expect(open).not.toHaveBeenCalled();
  });

  it('begins with changing the exercise itself, where that is offered', () => {
    const edit = [{ label: 'Edit exercise', onSelect: vi.fn() }];
    const items = sheetItems(
      { exercise: exercise(), name: 'Squat', sheet: {} as SheetEdits },
      vi.fn(),
      edit,
    );
    expect(items.map(({ label }) => label).slice(0, 2)).toEqual(['Edit exercise', 'Notes']);
  });

  it('asks before logged sets are thrown away', () => {
    const { labels, press, sheet, open } = itemsOf(exercise(logged));
    expect(labels).toContain('Reset');
    press('Remove from workout');
    press('Reset');
    expect(open.mock.calls).toEqual([['remove'], ['reset']]);
    expect(sheet.remove).not.toHaveBeenCalled();
  });

  it('takes a skip back, and never skips one ended early or outside the plan', () => {
    const { press, sheet } = itemsOf(exercise({ skipped: true }));
    press('Do it after all');
    expect(sheet.skip).toHaveBeenCalledWith(expect.anything(), false);
    expect(itemsOf(exercise({ completed_at: '2026-12-24T10:00:00Z' })).labels).toEqual([
      'Notes',
      'Reset',
      'Remove from workout',
    ]);
    expect(itemsOf(exercise({ slot: null, removable: false })).labels).toEqual(['Notes']);
  });
});
