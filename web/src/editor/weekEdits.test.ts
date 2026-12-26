import { describe, expect, it } from 'vitest';
import {
  copyOfSlot,
  emptyWeeks,
  pasteIntoWeeks,
  removeFromWeek,
  replaceFromWeek,
  slotAcrossWeeks,
} from './acrossWeeks';
import { workingText } from './cells';
import { moveWeek } from './program';
import { applyDayEdit, resolveProgramDay } from './programResolve';
import { defaultReach, fittingReach, reachChoices, weeksInReach } from './reach';
import { duplicateSlot, moveSlotsToDay, moveSlotToDay, placeSlot, weeksOfSlot } from './slotMoves';
import { addSet, changedFields, changeSlot, patchSetAt, removeSetAt } from './slotPatches';
import { joinWithNext, roundRest, setRoundRest, supersetOf } from './supersets';
import { addSlot } from './routine';
import { setRirOfAll } from './sets';
import { idsIn, slotIn, testProgram, testSlot } from './testProgram';

const working = (program: ReturnType<typeof testProgram>, day: string, id: string) =>
  slotAcrossWeeks(program, day, id).map(({ slot }) => slot && workingText(slot));

describe('how far a change reaches', () => {
  it('is one week, the rest of the program or every week', () => {
    expect(weeksInReach('this', 2, 4)).toEqual([2]);
    expect(weeksInReach('from', 2, 4)).toEqual([2, 3, 4]);
    expect(weeksInReach('all', 2, 4)).toEqual([1, 2, 3, 4]);
    expect(weeksInReach('this', 1, 0)).toEqual([1]);
  });

  it('is asked about only where the answers differ', () => {
    expect(reachChoices(1, 1)).toEqual([]);
    expect(reachChoices(1, 4)).toEqual(['this', 'all']);
    expect(reachChoices(2, 4)).toEqual(['this', 'from', 'all']);
    expect(reachChoices(4, 4)).toEqual(['this', 'all']);
    expect(fittingReach('from', 4, 4)).toBe('this');
    expect(fittingReach('from', 1, 4)).toBe('all');
  });

  it('starts at every week, for a program going on at the weeks to come', () => {
    expect(defaultReach(3, 4, false)).toBe('all');
    expect(defaultReach(3, 4, true)).toBe('from');
    expect(defaultReach(4, 4, true)).toBe('this');
    expect(defaultReach(1, 4, true)).toBe('all');
  });
});

describe('a change over several weeks', () => {
  it('changes only what it says, each week keeping its own', () => {
    const rir = applyDayEdit(
      testProgram(),
      'd1',
      'all',
      changeSlot('a', (slot) => setRirOfAll(slot, 0)),
    );
    expect(working(rir, 'd1', 'a')).toEqual(['3 × 8–10', '2 × 5', '3 × 8–10', '3 × 8–10']);
    expect(slotIn(rir, 2, 'd1', 'a')?.sets).toEqual([{ x: 2, reps: '5', rir: 0, rest: 180 }]);
  });

  it('carries over a whole edited exercise by its changed fields', () => {
    const before = slotIn(testProgram(), 1, 'd1', 'a')!;
    const change = changedFields(before, { ...before, note: 'Slow' });
    const next = applyDayEdit(testProgram(), 'd1', 'all', changeSlot('a', change));
    expect(slotIn(next, 2, 'd1', 'a')?.note).toBe('Slow');
    expect(working(next, 'd1', 'a')[1]).toBe('2 × 5');
  });

  it('changes, adds and removes one set where the week has it', () => {
    const third = applyDayEdit(
      testProgram(),
      'd1',
      [1, 2],
      changeSlot('a', patchSetAt('working', 2, { reps: '20' })),
    );
    expect(working(third, 'd1', 'a').slice(0, 2)).toEqual(['2 × 8–10, 1 × 20', '2 × 5']);
    const added = applyDayEdit(
      third,
      'd1',
      [2],
      changeSlot('a', addSet('working', { type: 'working' })),
    );
    expect(working(added, 'd1', 'a')[1]).toBe('3 × 5');
    const removed = applyDayEdit(added, 'd1', [1], changeSlot('a', removeSetAt('working', 0)));
    expect(working(removed, 'd1', 'a')[0]).toBe('1 × 8–10, 1 × 20');
  });

  it('places an exercise alike in weeks that order the day in their own way', () => {
    const next = applyDayEdit(testProgram(), 'd1', 'all', placeSlot('a', []));
    expect([1, 4].map((week) => idsIn(next, week, 'd1'))).toEqual([
      ['b', 'c', 'a'],
      ['b', 'a'],
    ]);
    const first = applyDayEdit(testProgram(), 'd1', 'all', placeSlot('b', ['a', 'c']));
    expect([1, 4].map((week) => idsIn(first, week, 'd1'))).toEqual([
      ['b', 'a', 'c'],
      ['b', 'a'],
    ]);
  });

  it('puts a copy right after the exercise', () => {
    const next = applyDayEdit(testProgram(), 'd1', [2], duplicateSlot('a', 'a2'));
    expect(idsIn(next, 2, 'd1')).toEqual(['a', 'a2', 'b', 'c']);
    expect(idsIn(next, 1, 'd1')).toEqual(['a', 'b', 'c']);
    expect(working(next, 'd1', 'a2')).toEqual([null, '2 × 5', null, null]);
  });
});

describe('moving', () => {
  it('a week takes along everything that is its own', () => {
    const next = moveWeek(testProgram(), 4, 1);
    expect(next.weeks?.[0]?.label).toBe('Deload');
    expect(idsIn(next, 1, 'd1')).toEqual(['b', 'a']);
    expect(next.days[0]?.slots?.find((slot) => slot.id === 'c')?.weeks).toEqual([2, 3, 4]);
    expect(working(next, 'd1', 'a')).toEqual(['3 × 8–10', '3 × 8–10', '2 × 5', '3 × 8–10']);
    expect(moveWeek(next, 1, 9)).toBe(next);
  });

  it('an exercise to another day keeps its id and each week as it was', () => {
    const { program, slotId } = moveSlotToDay(testProgram(), {
      from: 'd1',
      slotId: 'a',
      to: 'd2',
      weeks: [1, 2, 3, 4],
    });
    expect(slotId).toBe('a');
    expect(idsIn(program, 1, 'd1')).toEqual(['b', 'c']);
    expect(working(program, 'd2', 'a')).toEqual(['3 × 8–10', '2 × 5', '3 × 8–10', '3 × 8–10']);
  });

  it('an exercise in some weeks only gives it an id of its own there', () => {
    const { program, slotId } = moveSlotToDay(testProgram(), {
      from: 'd1',
      slotId: 'a',
      to: 'd2',
      weeks: [2],
    });
    expect(slotId).not.toBe('a');
    expect(idsIn(program, 2, 'd1')).toEqual(['b', 'c']);
    expect(idsIn(program, 2, 'd2')).toEqual(['d', slotId]);
    expect(idsIn(program, 1, 'd2')).toEqual(['d']);
    const ids = program.days.flatMap((day) => (day.slots ?? []).map((slot) => slot.id));
    expect(new Set(ids).size).toBe(ids.length);
  });
});

describe('moving a whole superset to another day', () => {
  // `a` and `b` are one in weeks 1 to 3; week 4 has them on their own. The other day has an `A`.
  const paired = () => {
    const joined = applyDayEdit(testProgram(), 'd1', [1, 2, 3], joinWithNext('a', 'b'));
    const extra = applyDayEdit(joined, 'd2', 'all', (day) => addSlot(day, testSlot('e')));
    return applyDayEdit(extra, 'd2', 'all', joinWithNext('d', 'e'));
  };
  const groups = (program: ReturnType<typeof testProgram>, week: number, day: string) =>
    (resolveProgramDay(program, week, day).slots ?? []).map(({ superset }) => superset ?? null);

  it('keeps it together under a name the day has not taken, each week as it was', () => {
    const { program, ids } = moveSlotsToDay(paired(), {
      ...{ from: 'd1', to: 'd2', slotIds: ['a', 'b'], weeks: [1, 2, 3, 4] },
    });
    expect([...ids]).toEqual([
      ['a', 'a'],
      ['b', 'b'],
    ]);
    expect(idsIn(program, 1, 'd1')).toEqual(['c']);
    expect(idsIn(program, 2, 'd2')).toEqual(['d', 'e', 'a', 'b']);
    expect(groups(program, 2, 'd2')).toEqual(['A', 'A', 'B', 'B']);
    expect(groups(program, 4, 'd2')).toEqual(['A', 'A', null, null]);
    expect(working(program, 'd2', 'a')).toEqual(['3 × 8–10', '2 × 5', '3 × 8–10', '3 × 8–10']);
  });

  it('in some weeks only gives its exercises ids of their own there', () => {
    const { program, ids } = moveSlotsToDay(paired(), {
      ...{ from: 'd1', to: 'd2', slotIds: ['a', 'b'], weeks: [2] },
    });
    expect(idsIn(program, 2, 'd2')).toEqual(['d', 'e', ids.get('a'), ids.get('b')]);
    expect(groups(program, 2, 'd2')).toEqual(['A', 'A', 'B', 'B']);
    expect(idsIn(program, 1, 'd1')).toEqual(['a', 'b', 'c']);
    expect(groups(program, 1, 'd1')).toEqual(['A', 'A', null]);
    const all = program.days.flatMap((day) => (day.slots ?? []).map((slot) => slot.id));
    expect(new Set(all).size).toBe(all.length);
  });

  it('leaves the program as it is where there is no such day', () => {
    const program = paired();
    const move = { from: 'd1', slotIds: ['a', 'b'], weeks: [1] };
    expect(moveSlotsToDay(program, { ...move, to: 'none' }).program).toBe(program);
    expect(moveSlotsToDay(program, { ...move, to: 'd1' }).program).toBe(program);
  });
});

describe('one exercise across the weeks', () => {
  it('pairs the weeks by its id, also where the week leaves it out', () => {
    const rows = slotAcrossWeeks(testProgram(), 'd1', 'c');
    expect(rows.map((row) => row.slot !== null)).toEqual([true, true, true, false]);
    expect(emptyWeeks(rows)).toEqual([4]);
    expect(weeksOfSlot(testProgram(), 'd1', 'c')).toEqual([1, 2, 3]);
  });

  it('pastes sets over a week and the exercise into an empty one, in its usual place', () => {
    const program = testProgram();
    const copy = copyOfSlot(slotIn(program, 2, 'd1', 'a')!);
    const pasted = pasteIntoWeeks(program, 'd1', 'a', copy, [3]);
    expect(working(pasted, 'd1', 'a')).toEqual(['3 × 8–10', '2 × 5', '2 × 5', '3 × 8–10']);
    const without = removeFromWeek(program, 'd1', 'a', 1);
    expect(idsIn(without, 1, 'd1')).toEqual(['b', 'c']);
    const back = pasteIntoWeeks(without, 'd1', 'a', copy, [1]);
    expect(idsIn(back, 1, 'd1')).toEqual(['a', 'b', 'c']);
    expect(working(back, 'd1', 'a')[0]).toBe('2 × 5');
  });

  it('makes every week like one of them', () => {
    const next = replaceFromWeek(testProgram(), 'd1', 'a', 2);
    expect(working(next, 'd1', 'a')).toEqual(['2 × 5', '2 × 5', '2 × 5', '2 × 5']);
    expect(replaceFromWeek(testProgram(), 'd1', 'c', 4)).toEqual(testProgram());
  });
});

describe('supersets', () => {
  const day = {
    id: 'd',
    name: 'Arms',
    slots: [testSlot('a'), testSlot('b'), testSlot('c')],
  };

  it('join two neighbours only where they are neighbours', () => {
    const joined = joinWithNext('a', 'b')(day);
    expect(supersetOf(joined, 'a').map((slot) => slot.id)).toEqual(['a', 'b']);
    expect(joinWithNext('a', 'c')(day)).toBe(day);
    expect(supersetOf(day, 'a')).toEqual([]);
  });

  it('rest once after each round', () => {
    const joined = setRoundRest('a', 90)(joinWithNext('a', 'b')(day));
    expect(roundRest(supersetOf(joined, 'a'))).toBe(90);
    expect(joined.slots?.map((slot) => slot.supersetRest)).toEqual([90, 90, undefined]);
    expect(joined.slots?.[1]?.sets?.[0]?.rest).toBe(90);
    expect(joined.slots?.[2]?.sets?.[0]?.rest).toBe(120);
  });
});
