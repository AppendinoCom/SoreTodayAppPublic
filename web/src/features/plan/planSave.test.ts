import { describe, expect, it } from 'vitest';
import { ApiProblem } from '../../api/client';
import type { PlannedSession } from '../../api/types';
import { TEST_CATALOGUE } from '../../cardio/testCatalogue';
import {
  blankForm,
  builtOf,
  formOf,
  type BuiltSession,
  type PlanContext,
  type PlanForm,
} from './planItem';
import { removePlanItem, savePlanItem, type PlanApi, type PlanSave } from './planSave';

type Stored = Pick<PlannedSession, 'day' | 'kind' | 'sort_order' | 'document'>;

/** The plan of a server kept in memory, with every write in its order. */
function fakeApi(items: Record<string, Partial<Stored>> = {}) {
  const plan = new Map(Object.entries(items));
  const calls: string[] = [];
  const idOf = (path: string) => decodeURIComponent(path.split('/').at(-1)!);
  const api: PlanApi = {
    get: async (path) => {
      if (path === '/v1/planned-sessions')
        return { sessions: [...plan].map(([id, item]) => ({ id, ...item })) } as never;
      const item = plan.get(idOf(path));
      if (!item) throw new ApiProblem('No such planned session', 404, 'not_found');
      return { id: idOf(path), ...item } as never;
    },
    put: async (path, body) => {
      calls.push(`put ${idOf(path)}`);
      plan.set(idOf(path), body as Stored);
      return undefined as never;
    },
    delete: async (path) => {
      calls.push(`delete ${idOf(path)}`);
      plan.delete(idOf(path));
    },
  };
  return { api, plan, calls };
}

const sprints: BuiltSession = {
  type: 'intervals',
  minutes: 18,
  segments: [
    { seconds: 300, cardio: { kind: 'warmup', effort: 2 } },
    { seconds: 20, cardio: { kind: 'work', effort: 9, block: 1 } },
  ],
};

const context: PlanContext = {
  catalogue: TEST_CATALOGUE,
  routines: [],
  fromKm: (km) => km,
  toKm: (km) => km,
};
const form = (patch: Partial<PlanForm> = {}): PlanForm => ({
  ...blankForm('2026-12-24'),
  ...patch,
});

function saving(patch: Partial<PlanSave>): PlanSave {
  let made = 0;
  return {
    form: form(),
    before: form(),
    existing: null,
    built: null,
    rebuilt: false,
    context,
    sameDay: [],
    today: '2026-12-22',
    newId: () => `new${++made}`,
    ...patch,
  };
}
const row = (id: string, patch: Partial<Stored>): PlannedSession =>
  ({
    id,
    day: '2026-12-24',
    kind: 'cardio',
    sort_order: 0,
    document: {},
    ...patch,
  }) as PlannedSession;

describe('adding to the plan', () => {
  it('goes after what its day has and takes it from a rest day of the planner', async () => {
    const lifting = row('a', { kind: 'strength', sort_order: 3, document: { fixed: true } });
    const rest = row('b', { kind: 'rest', sort_order: 0 });
    const { api, plan, calls } = fakeApi({ a: lifting, b: rest });
    await savePlanItem(api, saving({ sameDay: [lifting, rest] }));
    expect(calls).toEqual(['delete b', 'put new1']);
    expect(plan.get('new1')).toMatchObject({ day: '2026-12-24', kind: 'cardio', sort_order: 4 });
  });

  it("leaves the planner's items of another week alone", async () => {
    const rest = row('b', { kind: 'rest', day: '2027-01-05' });
    const { api, calls } = fakeApi({ b: rest });
    await savePlanItem(api, saving({ form: form({ day: '2027-01-05' }), sameDay: [rest] }));
    expect(calls).toEqual(['put new1']);
  });

  it('keeps one that repeats as the template of its series', async () => {
    const { api, plan } = fakeApi();
    await savePlanItem(api, saving({ form: form({ weekly: true }) }));
    expect(plan.get('new1')?.document?.activity).toMatchObject({ repeat: { every: 'week' } });
  });

  it('keeps built blocks with the item, in every week of its series', async () => {
    const { api, plan, calls } = fakeApi();
    const bike = form({ pick: 'bike', built: true, weekly: true });
    await savePlanItem(api, saving({ form: bike, built: sprints, rebuilt: true }));
    expect(calls).toEqual(['put new1']);
    expect(plan.get('new1')).toMatchObject({
      kind: 'cardio',
      document: {
        minutes: 18,
        cardio: { type: 'intervals', segments: sprints.segments },
        activity: { type: 'ride', modality: 'bike', repeat: { every: 'week' } },
      },
    });
  });
});

describe('changing the plan', () => {
  it('changes the blocks of a built session, and only moves one left as it was', async () => {
    const cardio = { type: 'hiit' as const, modality: 'bike', segments: sprints.segments };
    const activity = { type: 'ride' as const, modality: 'bike', effort: 'hard' as const };
    const existing = row('a', { document: { minutes: 18, cardio, activity, reason: 'yourPlan' } });
    const { api, plan } = fakeApi({ a: existing });
    const before = formOf(existing, context);
    const moved = { ...before, day: '2026-12-26' };
    const same = saving({
      existing,
      before,
      form: moved,
      built: builtOf(existing.document),
    });
    await savePlanItem(api, same);
    expect(plan.get('a')).toMatchObject({ day: '2026-12-26', document: existing.document });
    const longer = { ...sprints, minutes: 25, segments: sprints.segments.slice(0, 1) };
    await savePlanItem(api, { ...same, built: longer, rebuilt: true });
    expect(plan.get('a')?.document).toMatchObject({
      minutes: 25,
      cardio: { type: 'intervals', segments: longer.segments },
      activity,
    });
  });

  it('only moves an item whose day alone changed', async () => {
    const document = {
      reason: 'zone2Base',
      minutes: 30,
      cardio: { type: 'easy' as const, modality: 'bike' },
    };
    const existing = row('a', { document });
    const { api, plan } = fakeApi({ a: existing });
    const before = formOf(existing, context);
    await savePlanItem(api, saving({ existing, before, form: { ...before, day: '2026-12-26' } }));
    expect(plan.get('a')).toEqual({ day: '2026-12-26', kind: 'cardio', sort_order: 0, document });
  });
});

describe('a weekly series', () => {
  const repeat = { every: 'week' as const };
  const template = (day: string) =>
    row('s', { day, document: { minutes: 40, activity: { type: 'run', repeat } } });
  const week = row('s@2026-12-24', {
    document: { minutes: 40, seriesId: 's', activity: { type: 'run' } },
  });

  it('changes for one week as an item of its own', async () => {
    const { api, plan } = fakeApi({ s: template('2026-12-10') });
    const before = formOf(week, context);
    await savePlanItem(api, saving({ existing: week, before, form: { ...before, minutes: '20' } }));
    expect(plan.get('s@2026-12-24')?.document).toMatchObject({ minutes: 20, seriesId: 's' });
    expect(plan.get('s')?.document?.minutes).toBe(40);
  });

  it('changes for every week on its template, which keeps its day and repeat', async () => {
    const { api, plan } = fakeApi({ s: template('2026-12-10') });
    const before = formOf(week, context);
    const changed = { ...before, pick: 'treadmill' as const, minutes: '20', weekly: true };
    await savePlanItem(api, saving({ existing: week, before, form: changed }));
    expect([...plan.keys()]).toEqual(['s']);
    expect(plan.get('s')).toMatchObject({
      day: '2026-12-10',
      document: { minutes: 20, activity: { type: 'run', modality: 'treadmill', repeat } },
    });
    expect(plan.get('s')?.document).not.toHaveProperty('seriesId');
  });

  it('skips one week and ends with the following ones', async () => {
    const own = row('s@2026-12-31', { day: '2026-12-31', document: { seriesId: 's' } });
    const { api, plan } = fakeApi({ s: template('2026-12-10'), 's@2026-12-31': own });
    await removePlanItem(api, week, false);
    expect(plan.get('s@2026-12-24')?.document?.activity?.skipped).toBe(true);
    await removePlanItem(api, week, true);
    expect([...plan.keys()]).toEqual(['s']);
    expect(plan.get('s')?.document?.activity?.repeat).toEqual({
      every: 'week',
      until: '2026-12-23',
    });
  });

  it('is gone when it ends with its first week', async () => {
    const { api, plan } = fakeApi({ s: template('2026-12-24') });
    await removePlanItem(api, week, true);
    expect(plan.size).toBe(0);
  });
});
