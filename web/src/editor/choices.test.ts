import { describe, expect, it } from 'vitest';
import type { GymWeights } from '../api/types';
import edits from '../../../fixtures/choice-edits.json';
import lists from '../../../fixtures/choice-lists.json';
import {
  addChoice,
  builtInList,
  gymBandList,
  listAtGym,
  listOf,
  moveChoice,
  ownList,
  recolorChoice,
  removeChoice,
  renameChoice,
  savedLists,
  valueNamed,
  withBandRole,
  withList,
  withSavedList,
  withTarget,
} from './choices';
import type { SlotDocument } from './model';

const list = listOf({ laterIs: 'easier', target: 'Green', values: edits.values });
const [yellow, green, blue] = edits.values;

describe('the list a slot picks its load from', () => {
  /** The cases the app reads too (`fixtures/choice-edits.json`). */
  it.each(edits.cases)('$name', ({ rename: [index, label], after }) => {
    expect(renameChoice(list, Number(index), String(label)).values).toEqual(after);
  });

  it('takes a value in, out and to another place', () => {
    expect(moveChoice(list, 2, 0).values).toEqual([blue, yellow, green]);
    expect(removeChoice(list, 1).values).toEqual([yellow, blue]);
    expect(addChoice(list, ' Red ').values.at(-1)).toEqual({ label: 'Red' });
    expect(addChoice(list, '  ')).toBe(list);
  });

  it('gives a value a colour and takes it off', () => {
    expect(recolorChoice(list, 1, '#3E9B4F').values[1]).toEqual({ ...green, color: '#3E9B4F' });
    expect(recolorChoice(list, 0, null).values[0]).toEqual({ label: 'Yellow' });
  });

  it('is the exercise’s own copy, without the name of a saved one', () => {
    const slot: SlotDocument = { id: 's', exercise: 'x' };
    expect(withList(slot, { ...list, name: 'Mine' })).toEqual({
      ...slot,
      input: 'choice',
      choices: { laterIs: 'easier', target: 'Green', values: edits.values },
    });
  });
});

describe('lists to start from', () => {
  it('are band colours, and the bands of the gym with them in place', () => {
    expect(builtInList('resistanceBands')).toEqual(lists.builtIn.resistanceBands);
    expect(builtInList('assistanceBands')).toEqual(lists.builtIn.assistanceBands);
    expect(gymBandList('assistance')).toEqual(lists.gymBands.assistance);
    expect(gymBandList('resistance')).toEqual(lists.gymBands.resistance);
  });

  it.each(lists.saved)('$name', ({ before, save, then }) => {
    expect(withSavedList(savedLists(before), listOf(save.list), save.as)).toEqual(then);
  });

  it('leave out what is no named list', () => {
    expect(savedLists([null, 3, { values: [] }, { name: ' ', values: [] }])).toEqual([]);
    expect(savedLists(undefined)).toEqual([]);
  });
});

describe('the bands of a gym', () => {
  it.each(lists.atGym)('$name', ({ list: stored, bands, then }) => {
    expect(listAtGym(listOf(stored), { bands } as GymWeights)).toEqual(then);
  });

  it('keep the band aimed at when they do something else', () => {
    const aimed = withTarget(gymBandList('resistance'), 'Green');
    expect(withBandRole(aimed, 'assistance')).toMatchObject({
      ...{ band: 'assistance', laterIs: 'easier', target: 'Green' },
    });
    expect(withTarget(aimed, null)).toEqual(gymBandList('resistance'));
    expect(valueNamed(aimed, 'green')?.color).toBe('#3E9B4F');
  });

  it('turn into a list of the plan’s own, without the one for no band', () => {
    expect(ownList(gymBandList('assistance'))).toEqual(builtInList('assistanceBands'));
  });
});
