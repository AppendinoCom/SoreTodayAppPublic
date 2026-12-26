import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it } from 'vitest';
import type { PlanWeekVolume } from '../../api/types';
import { newSlot } from '../sets';
import { weekStays } from '../trained';
import { dayFacts } from './DayPane';
import { programOfRoutine, routineOfProgram } from './deskDocument';
import { placeAfterDrop } from '../../ui/dropPlace';
import { nextCell } from './gridKeys';
import { clampWidth, readWidths, writeWidths } from './paneWidths';
import { intensityOf } from './PrescriptionCells';
import { dropText, muscleTip, WeekSummary } from './WeekSummary';

const size = { rows: 3, columns: 4 };
const selected = { start: 0, end: 4, length: 4 };

describe('the arrows over the table', () => {
  it('change the row from anywhere in the text', () => {
    const inside = { start: 2, end: 2, length: 4 };
    expect(nextCell({ row: 1, column: 2 }, 'ArrowDown', inside, size, true)).toEqual({
      row: 2,
      column: 2,
    });
    expect(nextCell({ row: 1, column: 2 }, 'Enter', inside, size, true)?.row).toBe(2);
    expect(nextCell({ row: 0, column: 2 }, 'ArrowUp', inside, size, true)).toBeNull();
  });

  it('change the column only from the edge of what is typed', () => {
    const at = { row: 0, column: 1 };
    expect(nextCell(at, 'ArrowRight', selected, size, false)).toEqual({ row: 0, column: 2 });
    expect(nextCell(at, 'ArrowRight', { start: 2, end: 2, length: 4 }, size, true)).toBeNull();
    expect(nextCell(at, 'ArrowRight', { start: 4, end: 4, length: 4 }, size, true)?.column).toBe(2);
    expect(nextCell(at, 'ArrowLeft', { start: 0, end: 0, length: 4 }, size, true)?.column).toBe(0);
    expect(nextCell({ row: 0, column: 3 }, 'ArrowRight', selected, size, false)).toBeNull();
  });

  it('leave other keys to the field', () => {
    expect(nextCell({ row: 0, column: 0 }, 'a', selected, size, false)).toBeNull();
  });
});

describe('a dropped row', () => {
  it('lands on the side of the row it was dropped on', () => {
    expect(placeAfterDrop(0, 2, true)).toBe(1);
    expect(placeAfterDrop(0, 2, false)).toBe(2);
    expect(placeAfterDrop(3, 1, true)).toBe(1);
    expect(placeAfterDrop(3, 1, false)).toBe(2);
  });
});

describe('the widths of the panes', () => {
  it('are kept, held in their bounds and survive nonsense', () => {
    let text: string | null = null;
    const storage = {
      getItem: () => text,
      setItem: (_key: string, value: string) => {
        text = value;
      },
    };
    const usual = readWidths(storage);
    writeWidths(storage, { ...usual, detail: 400 });
    expect(readWidths(storage)).toEqual({ ...usual, detail: 400 });
    text = '{"plan":9000,"detail":"wide"}';
    expect(readWidths(storage)).toEqual({ plan: clampWidth('plan', 9000), detail: usual.detail });
    text = 'not json';
    expect(readWidths(storage)).toEqual(usual);
  });
});

describe('a routine on the desk', () => {
  it('is a program of one day and comes back as it was', () => {
    const routine = { id: 'r1', name: 'Pull', slots: [newSlot('a', 'lib.1')] };
    expect(routineOfProgram(programOfRoutine(routine))).toBe(routine);
  });
});

const week: PlanWeekVolume = {
  week_number: 3,
  kind: 'normal',
  work_sets: 12,
  muscles: [
    { muscle: 'mid-back', sets: 9 },
    { muscle: 'hamstrings', sets: 4 },
  ],
  days: [
    { day_id: 'd1', exercises: 6, work_sets: 10, minutes: 45 },
    { day_id: 'd2', exercises: 0, work_sets: 0, minutes: 0 },
  ],
  drops: [{ muscle: 'hamstrings', sets: 4, usual: 9 }],
};

describe('what the week asks for', () => {
  it('says the size and length of a day, and nothing of a rest day', () => {
    expect(dayFacts(week, 'd1')).toBe('6 exercises · 10 sets · about 45 min');
    expect(dayFacts(week, 'd2')).toBe('');
    expect(dayFacts(undefined, 'd1')).toBe('');
  });

  it('counts no sets on a day of cardio alone', () => {
    const run = { day_id: 'd1', exercises: 1, work_sets: 0, minutes: 30 };
    expect(dayFacts({ ...week, days: [run] }, 'd1')).toBe('1 exercise · about 30 min');
  });

  it('names a muscle that gets much less than before', () => {
    expect(dropText(week.drops[0]!)).toBe('Hamstrings: 4 sets this week, 9 in the weeks before.');
    expect(dropText({ muscle: 'chest', sets: 0, usual: 6 })).toContain('no sets this week');
  });

  it('counts in cycles where the plan does', () => {
    expect(dropText(week.drops[0]!, 'Cycle')).toBe(
      'Hamstrings: 4 sets this cycle, 9 in the cycles before.',
    );
    const [, before] = muscleTip(week.muscles[1]!, week.drops, 'Cycle').rows;
    expect(before?.name).toBe('In the cycles before');
    expect(weekStays('Cycle')).toContain('Cycles you already trained in this run');
    expect(weekStays('Week')).toContain('Weeks you already trained in this cycle');
  });

  it('says at a bar the sets, and the usual ones of a muscle that fell behind', () => {
    const said = (at: 0 | 1) => muscleTip(week.muscles[at]!, week.drops);
    expect(said(0)).toMatchObject({ title: 'Mid back', rows: [{ value: '9' }] });
    expect(said(1).rows.map(({ value }) => value)).toEqual(['4', '9']);
  });

  it('shows the sets of each muscle', () => {
    const html = renderToStaticMarkup(
      <MemoryRouter>
        <WeekSummary week={week} title="Sets" isError={false} />
      </MemoryRouter>,
    );
    expect(html).toContain('Mid back');
    expect(html).toContain('Hamstrings: 4 sets this week');
  });
});

describe('the intensity of an exercise', () => {
  it('is the name of its technique, else the kinds of its sets', () => {
    const slot = { ...newSlot('a', 'lib.1'), technique: 't1' };
    expect(intensityOf(slot, [{ id: 't1', name: 'Myo-reps' }])).toBe('Myo-reps');
    const drops = { ...newSlot('a', 'lib.1'), extensions: [{ type: 'drop' }] };
    expect(intensityOf(drops, [])).toContain('drop');
  });
});
