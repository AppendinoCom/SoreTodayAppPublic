import { describe, expect, it } from 'vitest';
import type {
  ExerciseHistory,
  PlannedSession,
  Routine,
  TodayPlan,
  WeekPlan,
  WeekPlanItem,
} from '../../api/types';
import { TEST_CATALOGUE } from '../../cardio/testCatalogue';
import {
  bestOf,
  lastTimeOf,
  recordKinds,
  recordValue,
  upNextOf,
  type ProgramToday,
  type UpNextContext,
} from './homeView';
import { FRIDAY, planItem, planWeek } from '../../programs/testWeek';

const program = {
  program_id: 'own.split',
  program_name: 'Split',
  cycle: 1,
  week_number: 6,
  day_id: 'd4',
  day_name: 'Day 4: Arms',
  week_kind: 'normal',
  paused: false,
  effort: null,
  has_next_day: true,
  slots: [
    {
      slot_id: 's1',
      exercise_id: 'lib.curl',
      exercise_name: 'Curl',
      slot: { id: 's1', sets: [{ x: 3, reps: '8-10', rir: 1, rest: 90 }] },
    },
  ],
  leftover: null,
} as unknown as ProgramToday;

const routine = {
  id: 'r1',
  name: 'Pull',
  document: { slots: [{ id: 'a', exercise: 'lib.row', sets: [{ x: 2, reps: '10' }] }] },
} as unknown as Routine;

const session = (over: Partial<PlannedSession>): PlannedSession =>
  ({ id: 's', day: '2026-12-24', kind: 'strength', document: {}, ...over }) as PlannedSession;

const plan = (over: Partial<TodayPlan>): TodayPlan => ({
  day: '2026-12-22',
  program: null,
  week_plan: { routine_id: null, routine_name: null, week: [] },
  planned_sessions: [],
  ...over,
});

const context: UpNextContext = {
  week: undefined,
  routines: [routine],
  exerciseName: (id) => (id === 'lib.row' ? 'Row' : id),
  catalogue: TEST_CATALOGUE,
  weekCount: 12,
  planUnit: 'Week',
  managed: false,
  trains: true,
  effort: (own) => (own === 'off' ? null : 'rir'),
  unit: 'kg',
};

describe('up next', () => {
  it('leads with the program day, its week and its exercises', () => {
    expect(upNextOf(plan({ program }), context)).toMatchObject({
      eyebrow: 'Up next',
      title: 'Day 4: Arms',
      meta: ['Split', 'Week 6 of 12', '1 exercise'],
      slots: [{ name: 'Curl', plan: '3 × 8-10 · RIR 1' }],
      links: [{ label: 'Open day', to: '/workouts/programs/own.split/plan?week=6&day=d4' }],
      skippable: true,
    });
  });

  it('says what a planned percentage comes to', () => {
    const [curl] = program.slots;
    const slot = {
      ...curl!.slot,
      exercise: 'lib.curl',
      sets: [{ x: 5, reps: '5', percent: '75' }],
    };
    const loads = [{ percent: '75', from_kg: 90, to_kg: 90 }];
    const known = { exercise_id: 'lib.curl', max_of: 'lib.curl', one_rep_max_kg: 120, loads };
    const planOf = (more: object, unit: 'kg' | 'lb' = 'kg') => {
      const today = { ...program, slots: [{ ...curl!, slot }], ...more } as ProgramToday;
      return upNextOf(plan({ program: today }), { ...context, unit }).slots[0]?.plan;
    };
    expect(planOf({ percent_loads: [known] })).toBe('5 × 5 · 75% · 90 kg');
    expect(planOf({ percent_loads: [known] }, 'lb')).toBe('5 × 5 · 75% · 198.4 lb');
    expect(planOf({})).toBe('5 × 5 · 75% 1RM');
  });

  it('shows an exercise as Readiness makes it today beside how it is planned', () => {
    const [curl] = program.slots;
    const other = { ...curl!, slot_id: 'other', slot: { ...curl!.slot, id: 'other' } };
    const today = { ...program, slots: [curl!, other] } as ProgramToday;
    const lighter = { ...curl!.slot, id: curl!.slot_id, sets: [{ x: 2, reps: '8-10', rir: 2 }] };
    const eased = new Map([
      [lighter.id, lighter],
      ['other', other.slot],
    ]);
    const { slots } = upNextOf(plan({ program: today }), { ...context, eased });
    expect(slots.map(({ plan: now, asPlanned }) => [now, asPlanned])).toEqual([
      ['2 × 8-10 · RIR 2', '3 × 8-10 · RIR 1'],
      ['3 × 8-10 · RIR 1', null],
    ]);
    expect(upNextOf(plan({ program: today }), context).slots[0]?.asPlanned).toBeNull();
  });

  it('says the week alone while its length is unknown, and names an easy week', () => {
    const deload = { ...program, week_kind: 'deload' as const };
    const next = upNextOf(plan({ program: deload }), { ...context, weekCount: null });
    expect(next.meta[1]).toBe('Week 6');
    expect(next.weekNote).toBe('Deload week');
  });

  it('says since when a program is paused, and only offers to resume it', () => {
    const paused = { ...program, paused: true, paused_at: '2026-12-12T10:00:00.000Z' };
    expect(upNextOf(plan({ program: paused }), context)).toMatchObject({
      ...{ eyebrow: 'Program paused since Sat, Dec 12', skippable: false, start: null },
      waiting: { programId: 'own.split', startsOn: null },
    });
  });

  it('says when a program meant for a later day begins, and offers to begin it now', () => {
    const later = { ...program, starts_on: '2026-12-28' };
    expect(upNextOf(plan({ program: later }), context)).toMatchObject({
      ...{ eyebrow: 'Program starts Mon, Dec 28', skippable: false, start: null },
      waiting: { programId: 'own.split', startsOn: '2026-12-28' },
    });
    expect(upNextOf(plan({ program }), context).waiting).toBeNull();
  });

  it('says a finished cycle is done', () => {
    const over = { ...program, has_next_day: false, days_done: 30, days_total: 32 };
    const done = upNextOf(plan({ program: over }), context);
    expect(done).toMatchObject({
      ...{ eyebrow: 'Program done', title: 'Split', slots: [] },
      meta: ['30 of 32 workouts done'],
      links: [{ label: 'Look back at the cycle', to: '/workouts/programs/own.split/plan' }],
      done: { programId: program.program_id, cycle: program.cycle },
    });
  });

  it('takes the planned session, then the standing week, then nothing', () => {
    const planned = session({ document: { strength: { routineId: 'r1' } } });
    expect(upNextOf(plan({ planned_sessions: [planned] }), context)).toMatchObject({
      title: 'Pull',
      slots: [{ name: 'Row', plan: '2 × 10' }],
    });
    const cardio = { type: 'easy' as const, modality: 'bike' };
    const document = { title: 'Easy ride', minutes: 45, cardio };
    const ride = session({ kind: 'cardio', document });
    expect(upNextOf(plan({ planned_sessions: [ride] }), context)).toMatchObject({
      title: 'Easy ride',
      meta: ['45 min'],
      start: { from: 'planned', name: 'Easy ride' },
      slots: [],
    });
    // One that says no activity cannot be started, and one started already is not what comes next.
    const vague = session({ id: 'vague', kind: 'cardio', document: { cardio: { type: 'hiit' } } });
    const started = session({ kind: 'cardio', document: { ...document, workoutId: 'w' } });
    const jumps = { cardio: { ...cardio, modality: 'jump-rope' } };
    const rope = session({ id: 'rope', kind: 'cardio', document: jumps });
    expect(upNextOf(plan({ planned_sessions: [vague, started, rope] }), context)).toMatchObject({
      title: 'Jump rope',
      start: { from: 'planned', sessionId: 'rope' },
    });
    expect(upNextOf(plan({ planned_sessions: [vague] }), context).title).toBe('HIIT');
    // The planner's own bike is called as the weekly plan calls it.
    const bike = session({ id: 'bike', kind: 'cardio', document: { cardio } });
    expect(upNextOf(plan({ planned_sessions: [bike] }), context).title).toBe('Stationary bike');
    const standing = { routine_id: 'r1', routine_name: 'Pull', week: [] };
    expect(upNextOf(plan({ week_plan: standing }), context).title).toBe('Pull');
    expect(upNextOf(plan({}), context).title).toBe('Nothing planned');
  });

  it('starts a planned Smart workout as planned, and lets it be seen first', () => {
    const document = {
      minutes: 45,
      strength: { source: 'smart' as const, focus: 'upper' as const },
    };
    const smart = plan({ planned_sessions: [session({ id: 'smart', document })] });
    expect(upNextOf(smart, context)).toMatchObject({
      title: 'Smart workout · Upper',
      start: { from: 'smart', focus: 'upper', minutes: 45, sessionId: 'smart' },
      links: [
        { label: 'See the workout', to: '/workouts/smart?focus=upper&minutes=45&item=smart' },
      ],
    });
    // Of a client a coach sees the plan, not a workout to train.
    expect(upNextOf(smart, { ...context, trains: false }).links).toEqual([
      { label: 'Weekly plan', to: '/workouts/plan' },
    ]);
  });

  it('knows the program day the gym may not have the equipment for', () => {
    const at = { week: 6, dayId: 'd4' };
    expect(upNextOf(plan({ program }), context).programDay).toEqual(at);
    const paused = { ...program, paused: true };
    expect(upNextOf(plan({ program: paused }), context)).toMatchObject({
      ...{ programDay: at, start: null },
    });
    expect(upNextOf(plan({ program }), { ...context, trains: false }).programDay).toBeNull();
  });

  it('offers a Smart workout first where nothing is planned', () => {
    const labels = (over: Partial<typeof context>) =>
      upNextOf(plan({}), { ...context, ...over }).links.map(({ label }) => label);
    expect(labels({})).toEqual(['Smart workout', 'Cardio', 'Plan the week']);
    expect(labels({ managed: true })).toEqual(['Smart workout', 'Cardio', 'Weekly plan']);
    expect(labels({ trains: false })).toEqual(['Plan the week']);
  });
});

describe('today in a planned week', () => {
  const TODAY = '2026-12-23';
  const today = plan({ day: TODAY, program });
  const ofDay = (weekNumber: number, dayId: string) => ({
    title: `Day ${dayId}`,
    strength: { source: 'program' as const, programId: 'own.split', weekNumber, dayId },
  });
  const lifting = (id: string, document: WeekPlanItem['document']) =>
    planItem(id, TODAY, { kind: 'strength', document });
  const next = (items: readonly WeekPlanItem[], patch: Partial<WeekPlan> = {}) =>
    upNextOf(today, { ...context, week: planWeek(items, patch) });

  it('leads with what the accepted week has for today, not with where the program is', () => {
    const run = planItem('run', TODAY);
    expect(next([run])).toMatchObject({
      eyebrow: 'Planned today',
      start: { from: 'planned', sessionId: 'run' },
      ...{ links: [{ label: 'See the session', to: '/workouts/cardio' }], also: [] },
    });
    const other = lifting('d5', ofDay(6, 'd5'));
    expect(next([other]).start).toEqual({
      ...{ from: 'day', programId: 'own.split', week: 6, dayId: 'd5' },
    });
    // Without an accepted plan the program leads and the lifter's own run is the rest of the day.
    expect(next([run], { is_accepted: false })).toMatchObject({
      title: 'Day 4: Arms',
      also: [{ id: 'run', length: '45 min', start: { from: 'planned' } }],
    });
  });

  it('says of the only training of the day that it is done', () => {
    const free = plan({ day: TODAY });
    const of = (item: WeekPlanItem) => upNextOf(free, { ...context, week: planWeek([item]) });
    const run = planItem('run', TODAY, { status: 'done' });
    expect(of(run)).toMatchObject({ eyebrow: 'Done today', start: null });
    const skipped = planItem('run', TODAY, { status: 'skipped' });
    expect(of(skipped)).toMatchObject({ eyebrow: 'Skipped today', start: null });
  });

  it('shows the day of the program with its exercises, and what else today has', () => {
    const items = [lifting('d4', ofDay(6, 'd4')), planItem('run', TODAY)];
    const day = next(items);
    expect(day).toMatchObject({ title: 'Day 4: Arms', slots: [{ name: 'Curl' }] });
    expect(day.also.map(({ id }) => id)).toEqual(['run']);
  });

  it('leaves out what is done, only offered or for another day', () => {
    const items = [
      lifting('d4', ofDay(6, 'd4')),
      planItem('done', TODAY, { status: 'done' }),
      planItem('offered', TODAY, { is_proposed: true }),
      planItem('later', FRIDAY),
      planItem('rest', TODAY, { kind: 'rest', document: {} }),
    ];
    expect(next(items).also).toEqual([]);
  });
});

describe('last time and best', () => {
  const history = (over: object, records: object = {}, repRecords: object[] = []) =>
    ({
      sessions: [{ topWeight: null, topReps: null, meters: null, seconds: null, ...over }],
      repRecords,
      records: {
        heaviestWeight: null,
        mostReps: null,
        longestMeters: null,
        longestSeconds: null,
        ...records,
      },
    }) as unknown as ExerciseHistory;

  it('shows the top set in the unit of the account', () => {
    const curl = history({ topWeight: 35, topReps: 10 }, {}, [{ weight: 37.5, setReps: 8 }]);
    expect(lastTimeOf(curl, 'kg')).toBe('35 kg × 10');
    expect(bestOf(curl, 'kg')).toBe('37.5 kg × 8');
    expect(lastTimeOf(curl, 'lb')).toBe('77.2 lb × 10');
  });

  it('takes the most reps done with the heaviest weight as the best', () => {
    const table = [
      { reps: 1, weight: 72.5, setReps: 8 },
      { reps: 9, weight: 72.5, setReps: 10 },
      { reps: 10, weight: 72.5, setReps: 10 },
      { reps: 11, weight: 60, setReps: 12 },
    ];
    expect(bestOf(history({ topWeight: 72.5, topReps: 10 }, {}, table), 'kg')).toBe('72.5 kg × 10');
  });

  it('shows reps, a distance or a time when there is no weight', () => {
    expect(lastTimeOf(history({ topReps: 12 }), 'kg')).toBe('12 reps');
    expect(lastTimeOf(history({ meters: 5000, seconds: 1500 }), 'kg')).toBe('5.00 km');
    expect(bestOf(history({}, { mostReps: { value: 15 } }), 'kg')).toBe('15 reps');
    expect(bestOf(history({}, { longestSeconds: { value: 90 } }), 'kg')).toBe('1:30');
  });

  it('has nothing to show for an exercise never trained', () => {
    const none = { ...history({}), sessions: [] };
    expect(lastTimeOf(none, 'kg')).toBeNull();
    expect(bestOf(none, 'kg')).toBeNull();
  });
});

describe('a new record', () => {
  it('shows the set behind it and what it beat', () => {
    const record = {
      exercise_id: 'lib.bench',
      exercise_name: 'Bench',
      workout_id: 'w',
      started_at: '2026-12-20T10:00:00Z',
      kinds: ['weight' as const, 'oneRepMax' as const],
      top_weight: 82.5,
      top_reps: 6,
      meters: null,
      seconds: null,
    };
    expect(recordValue(record, 'kg')).toBe('82.5 kg × 6');
    expect(recordKinds(record)).toBe('Heaviest, Est. 1RM');
  });
});
