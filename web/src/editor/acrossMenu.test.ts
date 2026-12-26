import { describe, expect, it, vi } from 'vitest';
import { copyToEmpty, weekMenu, type AcrossDay, type Clip } from './acrossMenu';
import { slotAcrossWeeks } from './acrossWeeks';
import type { ProgramDocument } from './model';

const program: ProgramDocument = {
  ...{ id: 'p', name: 'P' },
  weeks: [{}, {}, {}],
  days: [
    { id: 'd1', name: 'Upper', slots: [{ id: 's', exercise: 'x', sets: [{ reps: '5' }] }] },
    { id: 'd2', name: 'Lower', slots: [] },
  ],
};

/** The exercise through the weeks of `from`, with what its menus make of the program. */
function through(from: ProgramDocument, clip: Clip | null = null) {
  const edit = vi.fn<AcrossDay['edit']>();
  const setClip = vi.fn<AcrossDay['setClip']>();
  const at: AcrossDay = { program: from, dayId: 'd1', unit: 'Cycle', edit, clip, setClip };
  const rows = slotAcrossWeeks(from, 'd1', 's');
  const pick = (week: number, label: string) => {
    weekMenu(at, 's', 'Bench', rows[week - 1]!)
      .find((item) => item.label === label)!
      .onSelect();
    return edit.mock.calls[0]?.[0] ?? from;
  };
  return { at, rows, edit, setClip, pick };
}

describe('an exercise through the weeks', () => {
  it('leaves one out, and fills it again from another', () => {
    const without = through(program).pick(2, 'Leave out this cycle');
    expect(slotAcrossWeeks(without, 'd1', 's').map(({ slot }) => slot !== null)).toEqual([
      ...[true, false, true],
    ]);
    const { at, rows, edit } = through(without);
    const fill = copyToEmpty(at, { slot: rows[0]!.slot!, week: 1, name: 'Bench' }, rows)!;
    expect(fill.label).toBe('Copy cycle 1 to the empty cycle');
    fill.run();
    const [filled, label] = edit.mock.calls[0]!;
    expect(slotAcrossWeeks(filled, 'd1', 's').every(({ slot }) => slot !== null)).toBe(true);
    expect(label).toBe('copy Bench to the empty cycles');
    expect(copyToEmpty(at, { slot: rows[0]!.slot!, week: 1, name: 'Bench' }, [])).toBeNull();
  });

  it('copies a week, and moves one to another day', () => {
    const { pick, setClip } = through(program);
    pick(1, 'Copy');
    expect(setClip.mock.calls[0]?.[0].from).toBe('cycle 1 of Bench');
    const moved = through(program).pick(3, 'Move to Lower this cycle');
    expect(slotAcrossWeeks(moved, 'd1', 's').map(({ slot }) => slot !== null)).toEqual([
      ...[true, true, false],
    ]);
    expect(moved.days[1]?.slots).toHaveLength(1);
  });
});
