import { describe, expect, it, vi } from 'vitest';
import type { WeekPlanTotals } from '../../api/types';
import { plannerStep } from './PlannerLine';
import { itemMenu, swapMenu, type WeekMenuActions } from './itemMenu';
import { statusText } from '../../programs/plannedStatus';
import { FRIDAY, MONDAY, planItem, planWeek, TODAY } from '../../programs/testWeek';
import { undoOf, type WeekApi, type WeekChange } from './weekChange';
import { addedText, didText, forecastText, liftingText, reasonOf, zonesText } from './weekText';

const own = {
  is_own: true,
  document: { activity: { type: 'swim' as const }, reason: 'yourPlan' },
};

describe('the words of the week', () => {
  it('gives an item its reason, a plan of the lifter only where the week is built around it', () => {
    const ride = planItem('a', FRIDAY);
    const swim = planItem('b', FRIDAY, own);
    expect(reasonOf(ride, planWeek([ride]))).toBe('Easy zone 2 builds the base your goal needs.');
    expect(reasonOf(swim, planWeek([swim]))).toMatch(/^Your plan\./);
    expect(reasonOf(swim, planWeek([swim], { is_accepted: false }))).toBeNull();
    const offered = [swim, planItem('c', FRIDAY, { is_proposed: true })];
    expect(reasonOf(swim, planWeek(offered, { is_accepted: false }))).toMatch(/^Your plan\./);
  });

  it('tells the minutes an item took over and what became of it', () => {
    expect(addedText(planItem('a', FRIDAY))).toBeNull();
    expect(addedText(planItem('a', FRIDAY, { added_minutes: 10 }))).toMatch(/^10 min more/);
    expect(statusText(planItem('a', MONDAY))).toBe('Missed');
    expect(statusText(planItem('a', TODAY))).toBeNull();
    expect(statusText(planItem('a', MONDAY, { kind: 'rest' }))).toBeNull();
  });

  it('says what was done and how the body will be', () => {
    const day = { day: TODAY, items: [], program_day: null, did: null, forecast: null };
    expect(didText(day)).toBeNull();
    const did = { lifting: true, work_sets: 14, cardio_minutes: 20 };
    expect(didText({ ...day, did })).toBe('You trained: lifting (14 sets), 20 min cardio');
    expect(didText({ ...day, did: { ...did, lifting: false, work_sets: 0 } })).toBe(
      'You trained: 20 min cardio',
    );
    expect(forecastText({ ...day, forecast: { legs: 'tired', upper: 'fresh' } })).toBe(
      'Legs tired · Upper body fresh',
    );
  });

  it('sums the lifting and the zones', () => {
    const totals = (patch: Partial<WeekPlanTotals>) => ({ ...planWeek().totals, ...patch });
    expect(liftingText(totals({}))).toBe('None planned');
    expect(liftingText(totals({ lifting_days: 4, lifting_days_done: 2, work_sets: 38 }))).toBe(
      '2 of 4 days · 38 working sets',
    );
    expect(liftingText(totals({ lifting_days: 1, lifting_days_done: 1 }))).toBe('1 day done');
    expect(zonesText(totals({}))).toBeNull();
    expect(zonesText(totals({ zone2_minutes_planned: 90 }))).toBe('90 min of zone 2 planned');
    expect(zonesText(totals({ zone_minutes_done: [4, 31, 6, 0, 0] }))).toBe(
      'Z1 4 · Z2 31 · Z3 6 · Z4 0 · Z5 0 min',
    );
  });
});

describe('what the planner does next', () => {
  const setup = { ...planWeek().setup, is_done: false };
  const offer = [planItem('a', FRIDAY, { is_proposed: true })];

  it('asks first, then offers a week, then plans the rest again', () => {
    expect(plannerStep(planWeek([], { is_accepted: false, setup }), true)).toBe('setup');
    expect(plannerStep(planWeek(offer, { is_accepted: false }), true)).toBe('accept');
    expect(plannerStep(planWeek([], { is_accepted: false }), true)).toBe('none');
    expect(plannerStep(planWeek(), true)).toBe('again');
  });

  it('leaves other weeks, a plan of a coach and a reader alone', () => {
    expect(plannerStep(planWeek([], { is_current: false }), true)).toBe('none');
    expect(plannerStep(planWeek([], { is_managed: true }), true)).toBe('none');
    expect(plannerStep(planWeek(), false)).toBe('none');
  });
});

describe('the menus of the week', () => {
  const actions = (): WeekMenuActions => ({
    change: vi.fn(),
    remove: vi.fn(),
    mark: vi.fn(),
    open: vi.fn(),
  });
  const labels = (items: { label: string }[]) => items.map(({ label }) => label);

  it('moves an item to the days ahead and takes it out', () => {
    const does = actions();
    const ride = planItem('a', FRIDAY);
    const menu = itemMenu(ride, planWeek([ride]), does);
    expect(labels(menu)).toEqual([
      'Wednesday, December 23',
      'Thursday, December 24',
      'Saturday, December 26',
      'Sunday, December 27',
      'Remove from the plan',
    ]);
    expect(menu.map(({ heading }) => heading)).toEqual(['Move to', ...Array(4).fill(undefined)]);
    menu[1]?.onSelect();
    expect(does.change).toHaveBeenCalledWith({ type: 'move', id: 'a', to: '2026-12-24' });
    menu[4]?.onSelect();
    expect(does.remove).toHaveBeenCalledWith(ride);
  });

  it('marks what the lifter planned: done once its day came, skipped any time, and back', () => {
    const week = planWeek();
    const today = planItem('a', TODAY, { ...own, can_move: false });
    const ahead = planItem('a', FRIDAY, { ...own, can_move: false });
    expect(labels(itemMenu(today, week, actions()))).toEqual([
      'Mark as done',
      'Skip it',
      'Remove from the plan',
    ]);
    expect(labels(itemMenu(ahead, week, actions()))).toEqual(['Skip it', 'Remove from the plan']);
    const document = { activity: { type: 'swim' as const, skipped: true } };
    const skipped = { ...ahead, document, status: 'skipped' as const };
    expect(labels(itemMenu(skipped, week, actions()))).toEqual(['Not done yet']);
  });

  it('takes out one week of a series, and never the rest day of the planner', () => {
    const week = planWeek();
    const weekly = { ...own, can_move: false, document: { ...own.document, seriesId: 's' } };
    expect(labels(itemMenu(planItem('a', FRIDAY, weekly), week, actions()))).toEqual([
      'Skip it',
      'Remove just this one',
    ]);
    const rest = planItem('r', FRIDAY, { kind: 'rest', can_move: false, document: {} });
    expect(itemMenu(rest, week, actions())).toEqual([]);
  });

  it("lets today's Smart workout be seen before it is started, except by a coach", () => {
    const does = actions();
    const document = {
      minutes: 60,
      strength: { source: 'smart' as const, focus: 'upper' as const },
    };
    const upper = planItem('u', TODAY, { kind: 'strength', can_move: false, document });
    const week = planWeek([upper]);
    const [see] = itemMenu(upper, week, does);
    expect(see?.label).toBe('See the workout');
    see?.onSelect();
    expect(does.open).toHaveBeenCalledWith('/workouts/smart?focus=upper&minutes=60&item=u');
    const others = [
      itemMenu(upper, week, { ...does, open: null }),
      itemMenu({ ...upper, day: FRIDAY, status: 'upcoming' }, week, does),
      itemMenu({ ...upper, status: 'done' }, week, does),
    ];
    expect(others.flatMap(labels)).not.toContain('See the workout');
  });

  it('trades a day ahead with another, two empty ones never', () => {
    const does = actions();
    const week = planWeek([planItem('a', FRIDAY)]);
    expect(swapMenu(MONDAY, week, does)).toEqual([]);
    expect(labels(swapMenu(TODAY, week, does))).toEqual(['Friday, December 25']);
    expect(swapMenu(FRIDAY, week, does)).toHaveLength(4);
    expect(swapMenu(FRIDAY, { ...week, is_current: false }, does)).toEqual([]);
    expect(swapMenu(FRIDAY, { ...week, is_managed: true }, does)).toEqual([]);
    swapMenu(TODAY, week, does)[0]?.onSelect();
    expect(does.change).toHaveBeenCalledWith({ type: 'swap', day: TODAY, with: FRIDAY });
  });
});

describe('taking a change of the week back', () => {
  function fakeApi() {
    const calls: unknown[] = [];
    const note = (method: string) => async (path: string, body?: unknown) => {
      calls.push([method, path, body]);
      return undefined as never;
    };
    const api = { get: note('get'), put: note('put'), delete: note('delete'), post: note('post') };
    return { api: api as unknown as WeekApi, calls };
  }
  const changes = (change: WeekChange) => [
    'post',
    '/v1/week-plan/changes',
    { today: TODAY, change },
  ];

  it('moves the item back and trades the days again', async () => {
    const { api, calls } = fakeApi();
    const week = planWeek([planItem('a', FRIDAY)]);
    await undoOf(week, { type: 'move', id: 'a', to: TODAY })?.(api);
    const swap: WeekChange = { type: 'swap', day: TODAY, with: FRIDAY };
    await undoOf(week, swap)?.(api);
    expect(calls).toEqual([changes({ type: 'move', id: 'a', to: FRIDAY }), changes(swap)]);
  });

  it('puts a removed item back as it was, without the minutes it took over', async () => {
    const { api, calls } = fakeApi();
    const week = planWeek([planItem('a', FRIDAY, { added_minutes: 15 })]);
    await undoOf(week, { type: 'remove', id: 'a' })?.(api);
    expect(calls).toMatchObject([
      ['put', '/v1/planned-sessions/a', { day: FRIDAY, kind: 'cardio', document: { minutes: 30 } }],
      changes({ type: 'rest_days' }),
    ]);
  });

  it('offers none for a proposal, whose items get other ids, nor to a day gone by', () => {
    const offered = planWeek([planItem('a', FRIDAY, { is_proposed: true })]);
    expect(undoOf(offered, { type: 'remove', id: 'a' })).toBeNull();
    const missed = planWeek([planItem('a', MONDAY)]);
    expect(undoOf(missed, { type: 'move', id: 'a', to: FRIDAY })).toBeNull();
    expect(undoOf(missed, { type: 'remove', id: 'a' })).not.toBeNull();
  });
});
