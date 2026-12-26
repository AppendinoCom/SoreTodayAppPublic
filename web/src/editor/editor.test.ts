import { describe, expect, it } from 'vitest';
import { jsonEqual } from '../lib/json';
import type { ProgramDocument, RoutineDocument, SlotDocument } from './model';
import {
  addDay,
  addWeek,
  duplicateDay,
  duplicateWeek,
  flattenWeeks,
  removeDay,
  removeWeek,
  updateWeek,
  weekKindOf,
} from './program';
import { applyDayEdit, resolveProgramDay } from './programResolve';
import { addSlot, removeSlot } from './routine';
import {
  addIntensitySet,
  describeSets,
  newSlot,
  slotSets,
  updateText,
  updateWorkingSet,
  withRir,
  withSuperset,
} from './sets';

const baseSlot = (id: string, exercise: string): SlotDocument => ({
  id,
  exercise,
  sets: [{ x: 3, reps: '8-10', rir: 2, rest: 120 }],
});

describe('slot sets', () => {
  it('expands and re-compresses repeated sets', () => {
    const slot = baseSlot('s1', 'lib.0002');
    const groups = slotSets(slot);
    expect(groups.working).toHaveLength(3);
    expect(groups.working[0]).toMatchObject({ type: 'working', reps: '8-10', rir: 2, rest: 120 });
    const edited = updateWorkingSet(slot, 1, withRir(groups.working[1]!, 1));
    expect(edited.sets).toEqual([
      { reps: '8-10', rir: 2, rest: 120 },
      { reps: '8-10', rir: 1, rest: 120 },
      { reps: '8-10', rir: 2, rest: 120 },
    ]);
    expect(newSlot('s2', 'lib.0002').sets).toEqual([{ x: 3, reps: '8-12', rest: 120 }]);
    expect(jsonEqual(newSlot('s2', 'lib.0002').sets, [{ x: 3, reps: '8-12', rest: 120 }])).toBe(
      true,
    );
  });

  it('never keeps a RIR on a warm-up and removes a blank note', () => {
    const slot = newSlot('s1', 'lib.0002');
    const warm = withRir({ type: 'warmup', reps: '10', rir: 2 }, 2);
    expect(warm.rir).toBeUndefined();
    expect(updateText({ ...slot, note: 'old' }, 'note', '  ').note).toBeUndefined();
    const withDrop = addIntensitySet(slot, 'drop');
    expect(slotSets(withDrop).intensity[0]).toMatchObject({ type: 'drop', weightChange: '-25%' });
    expect(describeSets(slot)).toContain('3 × 8-12');
  });
});

describe('routine slots', () => {
  it('groups a superset, moves slots and cleans a lonely group', () => {
    let routine: RoutineDocument = { id: 'r1', name: 'Pull' };
    routine = addSlot(routine, newSlot('s1', 'lib.0002'));
    routine = addSlot(routine, newSlot('s2', 'lib.0003'));
    routine = addSlot(routine, newSlot('s3', 'lib.0004'));
    const grouped = withSuperset(routine.slots![0]!, 'A');
    expect(grouped.superset).toBe('A');
    const withTwo = {
      ...routine,
      slots: [grouped, withSuperset(routine.slots![1]!, 'A'), routine.slots![2]!],
    };
    const removed = removeSlot(withTwo, 's2');
    expect(removed.slots).toHaveLength(2);
    expect(removed.slots?.[0]?.superset).toBeUndefined();
    expect(removed.slots?.[0]?.supersetRest).toBeUndefined();
  });
});

const programFixture = (): ProgramDocument => ({
  id: 'p1',
  name: 'PPL',
  days: [
    { id: 'd1', name: 'Push', slots: [baseSlot('s1', 'lib.0002'), baseSlot('s2', 'lib.0003')] },
    { id: 'd2', name: 'Pull', slots: [baseSlot('s3', 'lib.0004')] },
  ],
  weeks: [{ label: 'Week 1' }, { label: 'Week 2' }],
});

describe('program weeks', () => {
  it('resolves a day with week order, names and patches', () => {
    const program = programFixture();
    program.weeks = [
      { label: 'Week 1' },
      {
        label: 'Deload',
        dayNames: { d1: 'Push light' },
        order: { d1: ['s2', 's1'] },
        patches: { s1: { sets: [{ reps: '5-6', rir: 3 }], note: 'easy' } },
      },
    ];
    const resolved = resolveProgramDay(program, 2, 'd1');
    expect(resolved.name).toBe('Push light');
    expect(resolved.slots?.map((slot) => slot.id)).toEqual(['s2', 's1']);
    expect(resolved.slots?.[1]).toMatchObject({ note: 'easy', sets: [{ reps: '5-6', rir: 3 }] });
    expect(resolveProgramDay(program, 1, 'd1').slots?.[0]?.note).toBeUndefined();
  });

  it('writes a one-week edit into the base and keeps the other week unchanged', () => {
    const program = programFixture();
    const edited = applyDayEdit(program, 'd1', 2, (day) => ({
      ...day,
      name: 'Push B',
      slots: (day.slots ?? []).map((slot) =>
        slot.id === 's1' ? { ...slot, note: 'only week 2' } : slot,
      ),
    }));
    expect(resolveProgramDay(edited, 2, 'd1').name).toBe('Push B');
    expect(resolveProgramDay(edited, 1, 'd1').name).toBe('Push');
    expect(resolveProgramDay(edited, 2, 'd1').slots?.[0]?.note).toBe('only week 2');
    expect(resolveProgramDay(edited, 1, 'd1').slots?.[0]?.note).toBeUndefined();
    expect(edited.days[0]?.slots?.[0]?.note).toBeUndefined();
    expect(edited.weeks?.[1]?.dayNames).toEqual({ d1: 'Push B' });
  });

  it('applies edits to all weeks and adds/removes slots for one week only', () => {
    const program = programFixture();
    const added = applyDayEdit(program, 'd1', 2, (day) => ({
      ...day,
      slots: [...(day.slots ?? []), baseSlot('s9', 'lib.0009')],
    }));
    expect(added.days[0]?.slots?.find((slot) => slot.id === 's9')?.weeks).toEqual([2]);
    expect(resolveProgramDay(added, 2, 'd1').slots?.some((slot) => slot.id === 's9')).toBe(true);
    expect(resolveProgramDay(added, 1, 'd1').slots?.some((slot) => slot.id === 's9')).toBe(false);

    const removed = applyDayEdit(added, 'd1', 1, (day) => ({
      ...day,
      slots: (day.slots ?? []).filter((slot) => slot.id !== 's1'),
    }));
    expect(resolveProgramDay(removed, 1, 'd1').slots?.some((slot) => slot.id === 's1')).toBe(false);
    expect(resolveProgramDay(removed, 2, 'd1').slots?.some((slot) => slot.id === 's1')).toBe(true);

    const all = applyDayEdit(program, 'd1', 'all', (day) => ({
      ...day,
      slots: (day.slots ?? []).map((slot) => ({ ...slot, note: 'every week' })),
    }));
    expect(resolveProgramDay(all, 1, 'd1').slots?.[0]?.note).toBe('every week');
    expect(resolveProgramDay(all, 2, 'd1').slots?.[0]?.note).toBe('every week');
  });

  it('duplicates and removes weeks, remapping slots that exist only in some weeks', () => {
    let program = programFixture();
    program = applyDayEdit(program, 'd1', 2, (day) => ({
      ...day,
      slots: [...(day.slots ?? []), baseSlot('s9', 'lib.0009')],
    }));
    const duplicated = duplicateWeek(program, 1);
    expect(duplicated.weeks).toHaveLength(3);
    expect(duplicated.days[0]?.slots?.find((slot) => slot.id === 's9')?.weeks).toEqual([3]);
    expect(resolveProgramDay(duplicated, 3, 'd1').slots?.some((slot) => slot.id === 's9')).toBe(
      true,
    );
    const removed = removeWeek(program, 2);
    expect(removed.weeks).toHaveLength(1);
    expect(removed.days[0]?.slots?.some((slot) => slot.id === 's9')).toBe(false);
  });

  it('adds weeks, updates a week, flattens one week and manages days', () => {
    let program = programFixture();
    program = addWeek(program);
    expect(program.weeks).toHaveLength(3);
    program = updateWeek(program, 3, { label: 'Deload week', kind: 'deload', note: 'Easy' });
    expect(program.weeks?.[2]).toMatchObject({ label: 'Deload week', note: 'Easy' });
    expect(program.weeks?.[2]?.kind).toBeUndefined();
    expect(weekKindOf(program.weeks![2]!)).toBe('deload');
    const forcedNormal = updateWeek(program, 3, { kind: 'normal' });
    expect(forcedNormal.weeks?.[2]?.kind).toBe('normal');
    expect(weekKindOf(forcedNormal.weeks![2]!)).toBe('normal');
    const flattened = flattenWeeks({ ...programFixture(), weeks: [{}] });
    expect(flattened.weeks).toBeUndefined();
    const withDay = addDay(program);
    expect(withDay.days).toHaveLength(3);
    const duplicated = duplicateDay(program, 'd1');
    expect(duplicated.days).toHaveLength(3);
    expect(duplicated.days[1]?.slots?.[0]?.id).not.toBe('s1');
    const removed = removeDay(program, 'd1');
    expect(removed.days.map((day) => day.id)).toEqual(['d2']);
  });
});
