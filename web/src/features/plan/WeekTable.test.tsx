import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it, vi } from 'vitest';
import type { WeekPlan, WeekPlanProposal } from '../../api/types';
import { TEST_CATALOGUE } from '../../cardio/testCatalogue';
import { PlannerSetup } from './PlannerSetup';
import { WeekTable } from './WeekTable';
import { FRIDAY, planItem, planWeek, TODAY } from '../../programs/testWeek';

vi.mock('../../live/useLiveWorkout', () => ({ useRunningWorkout: () => null }));
vi.mock('../../live/start/StartButton', () => ({
  StartButton: ({ label }: { label: string }) => <button type="button">{label}</button>,
}));

vi.mock('../../programs/DayProposal', () => ({
  DayProposal: ({ proposal }: { proposal: WeekPlanProposal }) => <p>Asks for {proposal.title}</p>,
}));

const nothing = () => undefined;
const actions = { change: nothing, remove: nothing, mark: nothing, open: null };
const show = (week: WeekPlan, readOnly = false) =>
  renderToStaticMarkup(
    <MemoryRouter>
      <WeekTable
        week={week}
        notes={[]}
        words={{ catalogue: TEST_CATALOGUE, routines: [], unit: 'km' }}
        actions={readOnly ? null : actions}
      />
    </MemoryRouter>,
  );

describe('the table of the week', () => {
  const items = [planItem('a', TODAY), planItem('b', FRIDAY)];

  it('has a row for each day with what it holds, why, and how the body will be', () => {
    const forecast = { legs: 'tired', upper: 'fresh' } as const;
    const html = show(planWeek(items, {}, { [FRIDAY]: { forecast } }));
    expect(html.match(/<section/g)).toHaveLength(7);
    expect(html).toContain('Easy zone 2 builds the base your goal needs.');
    expect(html).toContain('Legs tired · Upper body fresh');
    expect(html.match(/Nothing planned/g)).toHaveLength(5);
    expect(html.match(/>Start</g)).toHaveLength(1);
    expect(html).toContain('draggable="true"');
  });

  it('neither starts nor opens what is only offered', () => {
    const offered = items.map((item) => ({ ...item, is_proposed: true }));
    const html = show(planWeek(offered, { is_accepted: false }));
    expect(html).not.toContain('>Start<');
    expect(html).not.toContain('aria-label="Edit');
    expect(html).toContain('aria-label="Change');
  });

  it('calls an item without a name by its kind, not a rest day', () => {
    const plain = planItem('a', FRIDAY, { document: { cardio: { type: 'hiit' } } });
    const html = show(planWeek([plain]));
    expect(html).toContain('>HIIT<');
    expect(html).not.toContain('Rest day');
    expect(show(planWeek([planItem('r', FRIDAY, { kind: 'rest', document: {} })]))).toContain(
      'Rest day',
    );
  });

  it('asks about one day of the program at a time, in its row', () => {
    const { id, day, kind, sort_order, document } = planItem('a', '2026-12-26');
    const offer = (about: string, title: string): WeekPlanProposal => ({
      ...{ day: about, title, kind: 'milder', part: 'legs', with: null, fewer_sets_percent: null },
      activity: { id, day, kind, sort_order, document },
    });
    const week = planWeek([], { proposals: [offer(FRIDAY, 'Lower'), offer(TODAY, 'Upper')] });
    const rows = show(week).split('<section');
    expect(rows.filter((row) => row.includes('Asks for'))).toEqual([
      expect.stringContaining('Asks for Lower'),
    ]);
    expect(rows[5]).toContain('Asks for Lower');
    expect(show(week, true)).not.toContain('Asks for');
  });

  it('has nothing to change for who only reads it', () => {
    const html = show(planWeek(items), true);
    expect(html).not.toContain('aria-label="Change');
    expect(html).not.toContain('aria-label="Swap');
    expect(html).not.toContain('Plan an activity');
    expect(html).not.toContain('aria-label="Edit');
    expect(html).toContain(`href="/workouts/plan/a?day=${TODAY}"`);
  });
});

describe('a followed program without a plan of the week', () => {
  it('has the day of the followed program in a week nobody planned, today’s to be started', () => {
    const at = { program_id: 'p', week_number: 6, day_id: 'd4', name: 'Day 4: Arms' };
    const week = planWeek([], { is_accepted: false }, { [TODAY]: { program_day: at } });
    const html = show(week);
    expect(html).toContain('href="/workouts/programs/p/plan?week=6&amp;day=d4"');
    expect(html).toContain('Up next in your program.');
    expect(html.match(/>Start</g)).toHaveLength(1);
    expect(html.match(/Nothing planned/g)).toHaveLength(6);
    // Who only reads the plan reads the day too.
    expect(show(week, true)).toContain('href="/workouts/programs/p/plan?week=6&amp;day=d4"');
    const friday = planWeek([], { is_accepted: false }, { [FRIDAY]: { program_day: at } });
    expect(show(friday)).toContain('Your program trains on this day.');
    expect(show(friday)).not.toContain('>Start<');
  });
});

describe('the questions of the planner', () => {
  const ask = (patch: Partial<WeekPlan['setup']>) =>
    renderToStaticMarkup(
      <MemoryRouter>
        <PlannerSetup
          setup={{ ...planWeek().setup, is_done: false, ...patch }}
          isBusy={false}
          onSave={() => undefined}
          onClose={() => undefined}
        />
      </MemoryRouter>,
    );

  it('asks for the goal and the days only where the training profile has none', () => {
    expect(ask({ has_profile: false })).toContain('What do you train for?');
    const known = ask({ has_profile: true });
    expect(known).not.toContain('What do you train for?');
    expect(known).toContain('Build muscle, 4 lifting days a week');
  });

  it('has the main button only the first time', () => {
    expect(ask({})).toContain('Show my week');
    const again = ask({ is_done: true });
    expect(again).toContain('Planner settings');
    expect(again).not.toContain('btn-primary');
  });
});
