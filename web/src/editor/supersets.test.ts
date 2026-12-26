import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import type { RoutineDocument, SlotDocument } from './model';
import {
  addToSuperset,
  canMoveByOne,
  firstAfter,
  moveBlockBy,
  moveByOne,
  moveInSuperset,
  placeBetweenBlocks,
  placeSuperset,
  removeRound,
  removeSuperset,
  roundCount,
  roundRest,
  setRoundCount,
  setRoundRest,
  supersetOf,
  takeOutOfSuperset,
  unlinkSuperset,
} from './supersets';

type Change = { slot: string } & (
  | { do: 'moveBlock' | 'moveInSuperset'; by: number }
  | { do: 'unlink' | 'remove' | 'takeOut' }
  | { do: 'rounds'; count: number }
  | { do: 'removeRound'; index: number }
  | { do: 'rest'; seconds: number | null }
  | { do: 'add'; added: SlotDocument }
);

interface Case {
  name: string;
  change: Change;
  slots: SlotDocument[];
  superset?: string;
  rounds?: number;
  rest?: number | null;
}

const shared = JSON.parse(
  readFileSync(new URL('../../../fixtures/superset-edits.json', import.meta.url), 'utf8'),
) as { day: SlotDocument[]; cases: Case[] };
const day: RoutineDocument = { id: 'day', name: 'Day', slots: shared.day };

function changeOf(change: Change) {
  switch (change.do) {
    case 'moveBlock':
      return moveBlockBy(change.slot, change.by);
    case 'moveInSuperset':
      return moveInSuperset(change.slot, change.by);
    case 'unlink':
      return unlinkSuperset(change.slot);
    case 'remove':
      return removeSuperset(change.slot);
    case 'takeOut':
      return takeOutOfSuperset(change.slot);
    case 'rounds':
      return setRoundCount(change.slot, change.count);
    case 'removeRound':
      return removeRound(change.slot, change.index);
    case 'rest':
      return setRoundRest(change.slot, change.seconds);
    case 'add':
      return addToSuperset(change.slot, change.added);
  }
}

describe('a change of a superset, as the app makes it', () => {
  it.each(shared.cases)('$name', ({ change, slots, superset, rounds, rest }) => {
    const after = changeOf(change)(day);
    expect(after.slots).toEqual(slots);
    if (superset === undefined) return;
    const members = supersetOf(after, superset);
    expect({ rounds: roundCount(members), rest: roundRest(members) }).toEqual({ rounds, rest });
  });
});

const ids = (of: RoutineDocument) => of.slots?.map(({ id }) => id).join('');

describe('moving by one', () => {
  it('keeps to the superset, and takes an exercise on its own over a whole one', () => {
    expect(ids(moveByOne('b', 1)(day))).toBe('acbdefg');
    expect(ids(moveByOne('a', 1)(day))).toBe('bcdaefg');
  });

  it('ends with the superset or the day', () => {
    expect(canMoveByOne(day, 'b', -1)).toBe(false);
    expect(canMoveByOne(day, 'c', -1)).toBe(true);
    expect(canMoveByOne(day, 'a', -1)).toBe(false);
    expect(canMoveByOne(day, 'e', 1)).toBe(true);
    expect(canMoveByOne(day, 'g', 1)).toBe(false);
  });

  it('joins with the first exercise of the row after', () => {
    expect(firstAfter(day, 'b')?.id).toBe('e');
    expect(firstAfter(day, 'e')?.id).toBe('f');
    expect(firstAfter(day, 'g')).toBeUndefined();
  });
});

describe('a superset that is dragged', () => {
  it('never lands inside another one', () => {
    expect(placeBetweenBlocks(day, 1)).toBe(1);
    expect(placeBetweenBlocks(day, 2)).toBe(1);
    expect(placeBetweenBlocks(day, 3)).toBe(4);
    expect(ids(placeSuperset('f', ['c', 'd', 'e'])(day))).toBe('afgbcde');
  });

  it('goes last in a week without any exercise after the drop', () => {
    expect(ids(placeSuperset('b', ['x'])(day))).toBe('aefgbcd');
    expect(ids(placeSuperset('b', [])(day))).toBe('aefgbcd');
  });
});
