import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter, Route, Routes } from 'react-router-dom';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { CatalogPlan, CatalogPlanDetail } from '../../api/types';
import { ReadyMadePage } from './ReadyMadePage';
import { ReadyPlanPage } from './ReadyPlanPage';
import { testDetail, testPlan } from './testPlan';

const who = vi.hoisted(() => ({
  client: null as { userId: string; label: string } | null,
  managed: false,
}));
vi.mock('../../auth/AuthProvider', () => ({
  useAuth: () => ({
    api: { get: () => new Promise(() => undefined) },
    activeClient: who.client,
  }),
}));
vi.mock('../../coaching/useCoaching', () => ({
  useManagedByCoach: () => ({
    managed: who.managed,
    loading: false,
    coach: who.managed ? { name: 'Dana' } : null,
  }),
}));
vi.mock('../../coaching/CoachBanner', () => ({ ManagedBanner: () => null }));
vi.mock('../../prefs/EffortShown', () => ({ useEffortShown: () => 'rir' }));
vi.mock('../../ui/Notice', () => ({
  errorMessage: String,
  useNotice: () => ({ show: () => undefined, error: () => undefined }),
}));

type Known = [queryKey: readonly unknown[], answer: unknown][];

/** The page at an address, with what the server answered to `known` already here. */
function markupAt(address: string, known: Known): string {
  const client = new QueryClient();
  for (const [key, data] of known) client.setQueryData(key, data);
  return renderToStaticMarkup(
    <QueryClientProvider client={client}>
      <MemoryRouter initialEntries={[address]}>
        <Routes>
          <Route path="/workouts/ready-made" element={<ReadyMadePage />} />
          <Route path="/workouts/ready-made/:id" element={<ReadyPlanPage />} />
        </Routes>
      </MemoryRouter>
    </QueryClientProvider>,
  ).replaceAll('&amp;', '&');
}
const textOf = (markup: string) => markup.replace(/<[^>]+>/g, '\n').replace(/\n+/g, '\n');

const listAt = (search: string, plans: CatalogPlan[], key: object, more: Known = []) =>
  markupAt(`/workouts/ready-made${search}`, [[['catalog-plans', key], { plans }], ...more]);

const planAt = (plan: CatalogPlanDetail, { search = '?week=3', followed = [] as unknown[] } = {}) =>
  markupAt(`/workouts/ready-made/${plan.id}${search}`, [
    [['catalog-plan', plan.id, plan.week.number], plan],
    [['programs'], { programs: followed }],
  ]);

beforeEach(() => {
  who.client = null;
  who.managed = false;
});

describe('the ready-made plans', () => {
  it('open as the address filters them, and hand the filter on to the plan', () => {
    const plans = [testPlan(), testPlan({ id: 'mine', name: 'Mine', is_owned: true })];
    const markup = listAt('?q=str&type=program&days=3,4', plans, {
      q: 'str',
      type: 'program',
      days: '3,4',
    });
    expect(markup).toContain('value="str"');
    expect(markup.match(/aria-pressed="true"/g)?.length).toBeGreaterThanOrEqual(3);
    expect(markup).toContain('href="/workouts/ready-made/strong?q=str&type=program&days=3,4"');
    const text = textOf(markup);
    expect(text).toContain('2 plans');
    expect(text).toContain('Clear filters');
    expect(text).toContain('8 weeks');
    expect(text).toContain('In your programs');
  });

  it('say what to leave out where nothing fits all of it', () => {
    const text = textOf(
      listAt('?q=zzz&type=routines', [], { q: 'zzz', type: 'routines' }, [
        [['catalog-plans', { type: 'routines' }], { plans: [testPlan(), testPlan({ id: 'b' })] }],
        [['catalog-plans', { q: 'zzz' }], { plans: [] }],
      ]),
    );
    expect(text).toContain('No plan fits all of this');
    expect(text).toContain('Leave this out:');
    expect(text).toContain('“zzz”');
    expect(text).toContain('Show 2 plans');
  });

  it('go back to the routines when only routines are looked for', () => {
    const back = (search: string, key: object) =>
      /href="(\/workouts\/(?:programs|routines))"/.exec(listAt(search, [testPlan()], key))?.[1];
    expect(back('', {})).toBe('/workouts/programs');
    expect(back('?type=routines', { type: 'routines' })).toBe('/workouts/routines');
  });
});

describe('a ready-made plan', () => {
  it('opens at the week of its address, with all it prescribes', () => {
    const markup = planAt(testDetail(), { search: '?type=program&week=3' });
    const text = textOf(markup);
    expect(markup).toContain('href="/workouts/ready-made?type=program"');
    for (const said of [
      ...['Week 3 · Heavy', 'Deload', 'Leave one rep.', 'Lower', '3 exercises · 7 sets'],
      ...['Back Squat', 'Sit back.', '3 × 5', '75–80% 1RM', '2–3 min', 'Leg Press'],
      ...['Techniques', 'Myo-reps', 'Rest 5 seconds, then go on.'],
    ])
      expect(text).toContain(said);
    expect(markup).toContain('<strong class="font-semibold text-tx">strength</strong>');
    expect(markup).toContain('aria-label="Play the video of Back Squat"');
    expect(markup).toContain('href="https://example.test/press"');
  });

  it('on a cycle of ten days counts cycles, not weeks', () => {
    const markup = planAt(testDetail({ cycle_days: 10 }));
    expect(textOf(markup)).toContain('Cycle 3 · Heavy');
    expect(markup).toContain('aria-label="Cycles"');
    expect(markup).toContain('title="Cycle 1"');
    expect(textOf(markup)).not.toContain('Week');
  });

  it('starts at once only where no program is followed', () => {
    expect(textOf(planAt(testDetail()))).toContain('Start program');
    const followed = [{ id: 'x', name: 'Other', run: { is_active: true } }];
    expect(textOf(planAt(testDetail(), { followed }))).toContain('Add to my programs');
  });

  it('is opened, not added again, once the lifter has the program', () => {
    const text = textOf(planAt(testDetail({ is_owned: true, owned_program_id: 'p1' })));
    expect(text).toContain('Open my program');
    expect(text).toContain('You already have this program.');
    expect(text).not.toContain('Add ');
  });

  it('of a folder is added whole or by its routines, with a word before a second copy', () => {
    const folder = { form: 'folder', type: 'routines', weeks: 0 } as const;
    const markup = planAt(testDetail(folder));
    expect(textOf(markup)).toContain('Add folder with 1 routine');
    expect(markup).toContain('aria-label="Add: Lower"');
    const again = textOf(planAt(testDetail({ ...folder, is_owned: true })));
    expect(again).toContain('Add another copy');
    expect(again).toContain('Adding it again makes a copy');
  });

  it('has nothing to press for a lifter whose plan a coach keeps', () => {
    who.managed = true;
    const markup = planAt(testDetail({ form: 'folder', type: 'routines' }));
    expect(textOf(markup)).toContain('Back Squat');
    expect(textOf(markup)).not.toMatch(/\nAdd/);
    expect(markup).not.toContain('aria-label="Add');
  });

  it('is added by a coach for the client', () => {
    who.client = { userId: 'c', label: 'Eva' };
    expect(textOf(planAt(testDetail()))).toContain('Add to Eva’s programs');
  });
});
