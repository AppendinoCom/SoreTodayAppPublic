import { describe, expect, it } from 'vitest';
import type { MuscleRow } from '../api/types';
import { testMuscle, testMuscles, testProgress } from './testMuscle';
import type { FigureView, ViewFacts, ViewKey } from './viewParts';
import {
  freshnessColor,
  lastStep,
  legendOf,
  planState,
  stateRank,
  stateText,
  viewsOf,
  viewTip,
} from './views';

const facts = (
  change: Partial<ViewFacts['data']> = {},
  girths: ViewFacts['girths'] = new Map(),
) => ({
  data: { ...testMuscles, ...change },
  girths,
  units: { weight: 'kg', distance: 'km' } as const,
});

function viewOf(key: ViewKey, from: ViewFacts = facts()): FigureView {
  const view = viewsOf(from).find((entry) => entry.key === key);
  if (!view) throw new Error(`No view ${key}`);
  return view;
}

const rowsOf = (view: FigureView, entry: MuscleRow) =>
  Object.fromEntries(viewTip(view, entry, undefined).rows.map(({ name, value }) => [name, value]));

describe('the views of the figure', () => {
  it('leave out the program and the circumferences while there are none', () => {
    expect(viewsOf(facts()).map(({ key }) => key)).toEqual([
      'sets',
      'goal',
      'strength',
      'recovery',
      'last',
    ]);
    const all = facts(
      {
        run: {
          week: 3,
          program_name: 'Block',
          muscles: [{ muscle: 'Chest', planned: 8, done: 3 }],
        },
      } as Partial<ViewFacts['data']>,
      new Map([['Chest', [{ kind: 'chest', change: 1, since: '2026-10-01' }]]]),
    );
    expect(viewsOf(all).map(({ key }) => key)).toContain('program');
    expect(stateText(viewOf('program', all), testMuscle())).toBe('3 of 8');
    expect(stateText(viewOf('size', all), testMuscle())).toBe('+1 cm');
    expect(stateText(viewOf('size', all), testMuscle({ muscle: 'Abs' }))).toBe('Not measured');
  });

  it('give every state its own colour, so that no two read the same', () => {
    for (const view of viewsOf(facts()).filter(({ key }) => key !== 'sets')) {
      const colors = view.states.map(({ color }) => color);
      expect(new Set(colors).size, view.key).toBe(colors.length);
    }
  });
});

describe('the box of a muscle', () => {
  it('names nothing twice', () => {
    for (const view of viewsOf(facts())) {
      const names = viewTip(view, testMuscle(), undefined).rows.map(({ name }) => name);
      expect(new Set(names).size, view.key).toBe(names.length);
    }
  });
});

describe('sets against the range', () => {
  const view = viewOf('sets');

  it('says where the whole weeks stand, and their mean when the running one moves it', () => {
    expect(rowsOf(view, testMuscle())).toEqual({
      Sets: 'In the range',
      'Sets a week': '12',
      Range: '10–20',
      'Last trained': '4 days ago, Fri, Dec 18',
    });
    const low = testMuscle({ load: { state: 'below', sets_per_week: 9.5, weeks: 3 } });
    expect(rowsOf(view, low)).toMatchObject({
      Sets: 'Below the range',
      'In 3 whole weeks': '9.5 a week',
    });
  });

  it('names the number that decided where the bar beside it says something else', () => {
    const running = testMuscle({
      now: { sets: 33, sets_per_week: 8.2, days_per_week: 2, share: 0.2 },
      load: { state: 'within', sets_per_week: 11, weeks: 3 },
    });
    expect(stateText(view, running)).toBe('In the range at 11');
    expect(stateText(view, testMuscle())).toBe('In the range');
  });

  it('judges the parts of the back as a whole', () => {
    const lats = testMuscle({ muscle: 'Lats', graded_as: 'Back' });
    expect(rowsOf(view, lats)).toMatchObject({ 'The whole back': '12 a week' });
    const load = { state: 'farAbove', sets_per_week: 33, weeks: 3 } as const;
    expect(stateText(view, lats)).toBe('Back: in the range');
    expect(stateText(view, { ...lats, load })).toBe('Back: far above');
  });

  it('judges no muscle without a range and nothing before the first whole week', () => {
    expect(stateText(view, testMuscle({ range: null, load: null }))).toBe('No range');
    expect(stateText(view, testMuscle({ load: null }))).toBe('The week still runs');
  });

  it('sorts from far too much to far too little', () => {
    const rank = (state: NonNullable<MuscleRow['load']>['state']) =>
      stateRank(view, testMuscle({ load: { state, sets_per_week: 1, weeks: 3 } })) ?? NaN;
    expect(rank('farBelow')).toBeGreaterThan(rank('within'));
    expect(rank('within')).toBeGreaterThan(rank('farAbove'));
  });
});

describe('what a muscle needs for the goal', () => {
  it('never says that a muscle grew', () => {
    const tip = viewTip(viewOf('goal'), testMuscle(), undefined);
    expect(tip.rows[0]?.value).toBe('Set for growth');
    expect(tip.note).toContain('not proof of it');
  });

  it('speaks of strength when that is the goal', () => {
    const goal = (name: 'getStronger' | 'loseFat') =>
      viewOf('goal', facts({ aim: { ...testMuscles.aim, goal: name } }));
    expect(stateText(goal('getStronger'), testMuscle())).toBe('Getting stronger');
    expect(stateText(goal('loseFat'), testMuscle())).toBe('Strength is held');
    expect(goal('loseFat').label).toBe('Your goal');
  });

  it('adds the circumference of the muscle where it is measured', () => {
    const girths = new Map([['Chest', [{ kind: 'chest', change: 1.2, since: '2026-10-01' }]]]);
    expect(rowsOf(viewOf('goal', facts({}, girths)), testMuscle())).toMatchObject({
      Chest: '+1.2 cm',
      'Its lifts': '+3%',
    });
  });
});

describe('how the lifts moved', () => {
  const words = (progress: Partial<NonNullable<MuscleRow['progress']>> | null) =>
    stateText(viewOf('strength'), testMuscle({ progress: progress && testProgress(progress) }));

  it('keeps a tenth, so that standing still and going up do not read the same', () => {
    expect(words({ status: 'stagnating', change: 0.015 })).toBe('Stagnating +1.5%');
    expect(words({ status: 'progressing', change: 0.02 })).toBe('Progressing +2%');
    expect(words({ status: 'stagnating', change: 0 })).toBe('Stagnating ±0%');
  });

  it('says so when no exercise is meant for the muscle', () => {
    expect(words(null)).toBe('No lift of its own');
  });
});

describe('the other states', () => {
  it('last trained steps at 3, 7 and 13 days', () => {
    expect([0, 3, 4, 7, 8, 13, 14, 90, null].map(lastStep)).toEqual([
      'd3',
      'd3',
      'd7',
      'd7',
      'd13',
      'd13',
      'd14',
      'd14',
      'never',
    ]);
  });

  it('a tenth either way of the program is as planned', () => {
    expect(planState(10, 4.9)).toBe('farBehind');
    expect(planState(10, 8.9)).toBe('behind');
    expect(planState(10, 9)).toBe('asPlanned');
    expect(planState(10, 11)).toBe('asPlanned');
    expect(planState(10, 11.5)).toBe('more');
    expect(planState(0, 2)).toBe('more');
    expect(planState(0, 0)).toBe('none');
  });

  it('recovery runs from tired to fresh', () => {
    expect(freshnessColor(0)).toBe(
      'color-mix(in srgb, var(--state-above) 0%, var(--state-far-above))',
    );
    expect(freshnessColor(1)).toContain('color-mix(in srgb, var(--state-within) 100%');
    expect(freshnessColor(2)).toBe(freshnessColor(1));
    expect(stateText(viewOf('recovery'), testMuscle())).toBe('Fresh');
  });

  it('tells part sets from no sets at all', () => {
    const none = { sets: 0, sets_per_week: 0, days_per_week: 0, share: 0 };
    const helper = testMuscle({ last_trained_on: null, days_since: null });
    for (const view of [viewOf('recovery'), viewOf('last')]) {
      expect(stateText(view, helper)).toBe('Never a whole set');
      expect(stateText(view, { ...helper, now: none, before: null })).toBe('Never trained');
    }
  });
});

describe('legendOf', () => {
  it('names the states some muscle is in, with how many are', () => {
    const muscles = [
      testMuscle(),
      testMuscle({ muscle: 'Quads' }),
      testMuscle({ muscle: 'Neck', range: null, load: null }),
    ];
    expect(legendOf(viewOf('sets'), muscles).map(({ label, count }) => [label, count])).toEqual([
      ['In the range', 2],
      ['No range', 1],
    ]);
  });
});
