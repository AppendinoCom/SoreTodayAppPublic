import { describe, expect, it } from 'vitest';
import type { LiveSet } from '../../api/types';
import { exercise, line, loggedAs, tipOf, values } from '../testWorkout';
import {
  carriedWeight,
  columnsOf,
  copiedText,
  editedValues,
  fieldsOf,
  hintsOf,
  sameValues,
  shownValues,
  suggestedValues,
  tickedValues,
  typedValues,
} from './setEntry';
import { doneText, type SetUnits } from './setText';

const KG: SetUnits = { weight: 'kg', distance: 'km', effort: 'rir', weightStep: 'usual' };
const LB: SetUnits = { ...KG, weight: 'lb', distance: 'mi' };
const planned = (set: object) => ({ planned: set as LiveSet['planned'] });
const heads = (of: ReturnType<typeof exercise>, units = KG) =>
  fieldsOf(of, units).map((field) => field.head);

describe('the fields of a set', () => {
  it('follow how the exercise is logged and the units of the lifter', () => {
    const lines = [line('working', 0, planned({ reps: '8', rir: 1 }))];
    expect(heads(exercise('bench', lines))).toEqual(['kg', 'Reps', 'RIR']);
    expect(heads(exercise('bench', lines), { ...LB, effort: 'rpe' })).toEqual([
      ...['lb', 'Reps', 'RPE'],
    ]);
    expect(heads(exercise('bench', lines), { ...KG, effort: null })).toEqual(['kg', 'Reps']);
    expect(heads(exercise('pull-up', [line('working', 0)], { bodyweight: true }))).toEqual([
      ...['+kg', 'Reps'],
    ]);
    const by = (input_mode: string) => heads(exercise('x', [line('working', 0)], { input_mode }));
    expect(by('time')).toEqual(['Sec']);
    expect(by('distance')).toEqual(['Time', 'km']);
    expect(by('choice')).toEqual(['Load', 'Reps']);
  });
});

it('keeps the columns of a computer in place whatever an exercise is logged with', () => {
  const columns = (of: ReturnType<typeof exercise>) =>
    columnsOf(of, KG).map((field) => field?.head ?? null);
  const asked = [line('working', 0, planned({ rir: 0 }))];
  expect(columns(exercise('hang', asked, { input_mode: 'time' }))).toEqual(['Sec', null, 'RIR']);
  expect(columns(exercise('fly', [line('working', 0)]))).toEqual(['kg', 'Reps', null]);
});

describe('ticking a set', () => {
  const suggested = values({ weight: 80, reps: 8 });
  const open = line('working', 0, { ...planned({ reps: '8', rir: 1 }), suggested });
  const bench = exercise('bench', [open]);

  it('logs last time where nothing is typed', () => {
    expect(tickedValues(bench, open, undefined, KG)).toEqual(suggested);
  });

  it('goes by the tip of the set, and keeps last time beside it', () => {
    const tip = tipOf({ weight: 82.5, values: values({ weight: 82.5, reps: 6 }) });
    const next = { ...open, tip, previous: suggested };
    expect(hintsOf(bench, next, KG)).toMatchObject({ load: '82.5', count: '6', effort: '' });
    expect(hintsOf(bench, next, LB)).toMatchObject({ load: '181.9', count: '6' });
    expect(tickedValues(bench, next, undefined, KG)).toEqual(tip.values);
    expect(tickedValues(bench, next, { load: '80' }, KG)).toEqual(values({ weight: 80, reps: 6 }));
    expect(doneText(next.previous, bench, KG)).toBe('80 × 8');
  });

  it('offers the next value of a list by its name', () => {
    const tip = tipOf({
      ...{ reason: 'harderChoice', weight_text: 'Red' },
      values: values({ weight_text: 'Red', reps: 15 }),
    });
    const only = line('working', 0, {
      tip,
      suggested: values({ weight_text: 'Yellow', reps: 15 }),
    });
    const band = exercise('fly', [only], { input_mode: 'choice' });
    expect(hintsOf(band, only, KG)).toMatchObject({ load: 'Red', count: '15' });
  });

  it('offers no effort: a tick would not log it', () => {
    const before = values({ weight: 80, reps: 8, rir: 1 });
    const again = line('working', 0, { ...planned({ reps: '8', rir: 1 }), suggested: before });
    expect(hintsOf(bench, again, KG)).toMatchObject({ load: '80', count: '8', effort: '' });
    const pullUp = exercise('pull-up', [line('working', 0)], { bodyweight: true });
    expect(hintsOf(pullUp, pullUp.lines[0]!, KG)).toEqual({ load: 'BW', effort: '' });
    const plank = { ...pullUp, input_mode: 'time' };
    expect(hintsOf(plank, plank.lines[0]!, KG)).toEqual({ load: '', effort: '' });
  });

  it('lets what is typed win, a comma and all', () => {
    expect(tickedValues(bench, open, { load: '82,5', effort: '2' }, KG)).toEqual(
      values({ weight: 82.5, reps: 8, rir: 2 }),
    );
  });

  it('stores pounds as kilograms and effort as reps in reserve', () => {
    const units: SetUnits = { ...LB, effort: 'rpe' };
    expect(tickedValues(bench, open, { load: '225', count: '5', effort: '8' }, units)).toEqual(
      values({ weight: 102.058, reps: 5, rir: 2 }),
    );
  });

  it('logs nothing where there is nothing, effort alone included', () => {
    const empty = line('working', 0, planned({ rir: 1 }));
    const fly = exercise('fly', [empty]);
    expect(tickedValues(fly, empty, undefined, KG)).toBeNull();
    expect(tickedValues(fly, empty, { effort: '1' }, KG)).toBeNull();
  });

  it('knows what the lifter filled in from what was only offered', () => {
    expect(typedValues(bench, open, undefined, KG)).toBeNull();
    expect(typedValues(bench, open, { load: ' ' }, KG)).toBeNull();
    expect(typedValues(bench, open, { count: '6' }, KG)).toEqual(values({ reps: 6 }));
  });

  it('reads a run by its time and distance', () => {
    const only = line('working', 0);
    const run = exercise('run', [only], { input_mode: 'distance' });
    expect(tickedValues(run, only, { time: '25:30', distance: '5,2' }, KG)).toEqual(
      values({ seconds: 1530, meters: 5200 }),
    );
  });

  it('logs the picked value of a list as it is called', () => {
    const only = line('working', 0);
    const band = exercise('pull-apart', [only], { input_mode: 'choice' });
    expect(tickedValues(band, only, { load: 'Red', count: '12' }, KG)).toEqual(
      values({ weight_text: 'Red', reps: 12 }),
    );
  });
});

describe('a logged set', () => {
  const logged = loggedAs('working', 0, { weight: 102.0583, reps: 5, rir: 1 });
  const done = line('working', 0, { ...planned({ rir: 1 }), logged });
  const bench = exercise('bench', [done]);

  it('keeps its weight to the gram when another field is changed', () => {
    const shown = shownValues(logged, done, bench, LB);
    expect(shown).toMatchObject({ load: '225', count: '5', effort: '1' });
    const next = editedValues(bench, done, { ...shown, count: '6' }, LB)!;
    expect(next).toEqual(values({ weight: 102.0583, reps: 6, rir: 1 }));
    expect(sameValues(next, logged)).toBe(false);
  });

  it('is no set once all of it is emptied', () => {
    expect(editedValues(bench, done, { load: '', count: '' }, KG)).toBeNull();
  });

  it('is copied without its effort', () => {
    expect(copiedText(bench, done, undefined, KG)).toEqual({ load: '102.06', count: '5' });
  });
});

describe('a drop set', () => {
  const drop = line('drop', 0, planned({ weightChange: '-25%' }));
  const lines = [line('working', 0, { logged: loggedAs('working', 0, { weight: 82, reps: 8 }) })];
  const bench = exercise('bench', [...lines, drop]);

  it('starts from its tip, which knows the weights of the gym', () => {
    const tip = tipOf({ reason: 'derived', weight: 60, values: values({ weight: 60, reps: 8 }) });
    expect(hintsOf(bench, { ...drop, tip }, KG)).toMatchObject({ load: '60', count: '8' });
  });

  it('starts from the set before it, lighter as planned and rounded to the step', () => {
    expect(carriedWeight(bench, drop)).toBe(61.5);
    expect(suggestedValues(bench, drop, KG)?.weight).toBe(61.25);
  });
});
