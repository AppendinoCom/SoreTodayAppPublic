import { describe, expect, it } from 'vitest';
import type { SmartLift, SmartProposal, SmartWorkout } from '../../api/types';
import { movedBy, moreSets, smartRows } from './smartRows';
import {
  adviceText,
  aheadText,
  basisText,
  cardioText,
  dayWord,
  heldText,
  loadText,
  readinessText,
  setsText,
  sizeText,
  whenText,
  whyText,
} from './smartText';
import { askedParams, readAsked, wishOf } from './smartWish';

const TODAY = '2026-12-23';

const lift = (id: string, over: Partial<SmartLift> = {}): SmartLift => ({
  ...{ slot_id: id, exercise_id: `ex-${id}`, name: `Lift ${id}` },
  ...{ movement_id: null, thumbnail_url: null },
  ...{ equipment: [], muscle: 'Side Delts', superset: null, work_sets: 3, work_sets_before: 3 },
  ...{ warmup_sets: 0, reps: '8-12', rir: null, rest_seconds: 90, load: null },
  ...over,
});

const cardio: NonNullable<SmartWorkout['cardio']> = {
  ...{ placement: 'zone2', minutes: 20, exercise_id: 'bike', name: 'Stationary Bike' },
  before: null,
};

const workout = (over: Partial<SmartWorkout> = {}): SmartWorkout => ({
  plan: { day: TODAY, minutes: 60, readiness: null } as unknown as SmartWorkout['plan'],
  ...{ title: 'Upper', lifts: [lift('a'), lift('b')], cardio: null },
  ...{ work_sets: 6, work_sets_before: 6, estimated_minutes: 52, estimated_minutes_before: 52 },
  ...over,
});

const advice = (over: Partial<SmartProposal['advice']>): SmartProposal['advice'] => ({
  ...{ day: TODAY, reason: 'nothingYet', workout_id: null, planned: null },
  ...{ done_today: [], from_week_plan: false },
  ...over,
});

const proposal = (over: Partial<SmartProposal> = {}): SmartProposal => ({
  ...{ today: TODAY, advice: advice({}), goal: 'buildMuscle', has_profile: true, gym: null },
  ...{ minutes: 60, minutes_choices: [60], focus: null, muscles: [], again_today: false },
  ...{ plan_as_usual: false, targets: [], ahead: { change: null, planned: [] }, workout: null },
  ...over,
});

const names = { catalogue: undefined, routineName: () => undefined };

describe('what the address asks for', () => {
  const read = (text: string) => readAsked(new URLSearchParams(text));

  it('goes there and back, with only what does not go without saying', () => {
    const address = 'focus=muscles&muscles=Chest%2CSide+Delts&minutes=45&shuffle=2&again=1&item=p';
    const asked = read(address);
    expect(asked).toMatchObject({ choice: 'muscles', muscles: ['Chest', 'Side Delts'] });
    expect(String(new URLSearchParams(askedParams(asked)))).toBe(address);
    expect(askedParams(read(''))).toEqual({});
  });

  it('takes nothing it does not know', () => {
    const asked = read('focus=everything&muscles=Chest,Tail&minutes=-5&shuffle=x&usual=yes');
    expect(asked).toEqual({
      ...{ choice: 'auto', muscles: ['Chest'], minutes: null, shuffles: 0 },
      ...{ planAsUsual: false, againToday: false, item: null },
    });
  });

  it('becomes the wish of the API; no muscle picked yet asks for none', () => {
    expect(wishOf(read('focus=upper&minutes=60&item=p&usual=1'), TODAY)).toEqual({
      ...{ today: TODAY, focus: 'upper', minutes: 60, plan_as_usual: true },
    });
    expect(wishOf(read('focus=muscles'), TODAY)).toEqual({ today: TODAY });
    expect(wishOf(read('focus=muscles&muscles=Abs'), TODAY).muscles).toEqual(['Abs']);
  });
});

describe('the rows of the workout', () => {
  it('puts a warm-up first and other cardio last', () => {
    const keys = (block: SmartWorkout['cardio']) =>
      smartRows(workout({ cardio: block })).map(({ key }) => key);
    expect(keys(null)).toEqual(['a', 'b']);
    expect(keys({ ...cardio, placement: 'warmUp' })).toEqual(['cardio', 'a', 'b']);
    expect(keys({ ...cardio, placement: 'finisher' })).toEqual(['a', 'b', 'cardio']);
  });

  it('changes an exercise as it stands once the changes before are done', () => {
    const now = workout({ lifts: [lift('a', { work_sets: 5 }), lift('b', { work_sets: 1 })] });
    expect(moreSets('a', 1)(now)).toEqual({ kind: 'sets', slot_id: 'a', count: 6 });
    expect(moreSets('a', 3)(now)).toMatchObject({ count: 6 });
    expect(moreSets('b', -1)(now)).toBeNull();
    expect(moreSets('gone', 1)(now)).toBeNull();
    expect(movedBy('b', -1)(now)).toEqual({ kind: 'move', slot_id: 'b', to: 0 });
    expect(movedBy('b', 1)(now)).toBeNull();
    expect(movedBy('gone', 1)(now)).toBeNull();
  });
});

describe('the words of the workout', () => {
  it('names a day by how near it is', () => {
    const days = [TODAY, '2026-12-24', '2026-12-26', '2026-12-30'];
    expect(days.map((day) => dayWord(day, TODAY))).toEqual([
      ...['today', 'tomorrow', 'Saturday', 'Dec 30'],
    ]);
    expect(days.map((day) => whenText(day, TODAY))).toEqual([
      ...['today', 'tomorrow', 'on Saturday', 'in 7 days'],
    ]);
  });

  it('says why the workout is for its day', () => {
    const done = { workout_id: 'w', minutes: 50, meters: 0, covers_day: true };
    const upper = { ...done, kind: 'lifting' as const, name: 'Upper', modality: null };
    const run = { ...done, kind: 'cardio' as const, name: null, modality: 'run' as const };
    const text = (over: Partial<SmartProposal['advice']>) =>
      adviceText(proposal({ advice: advice({ day: '2026-12-25', ...over }) }), undefined);
    expect(adviceText(proposal(), undefined)).toBe("For today: you haven't lifted yet today.");
    expect(text({ reason: 'doneToday', done_today: [upper] })).toBe(
      'For Friday: you already trained Upper today.',
    );
    expect(text({ reason: 'doneToday', done_today: [{ ...upper, name: null }] })).toBe(
      'For Friday: you already trained today.',
    );
    const walk = { ...run, modality: 'walk' as const, name: 'Walk', covers_day: false };
    expect(text({ reason: 'trainedToday', done_today: [walk, { ...run, name: 'Run' }] })).toBe(
      "For Friday: today's run already counts as today's training.",
    );
    const known = proposal({ advice: advice({ from_week_plan: true, done_today: [upper] }) });
    expect(basisText(known)).toBe(
      'Based on what you trained today, your recovery and your week plan.',
    );
    expect(basisText(proposal())).toBe('Based on your recovery.');
  });

  it('says how big it is and why it was chosen', () => {
    expect(sizeText(workout())).toBe('2 exercises · 6 sets · about 52 of 60 min');
    const eased = workout({ work_sets_before: 8, lifts: [lift('a')] });
    expect(sizeText(eased)).toBe('1 exercise · 6 sets (was 8) · about 52 of 60 min');
    const why = (over: Partial<SmartProposal>) => whyText(proposal(over), workout());
    expect(why({})).toBe('Recommended upper: fresh muscles with the most left to do this week');
    expect(why({ focus: 'upper' })).toBe('Your upper day');
    expect(why({ muscles: ['Chest'] })).toBe('The muscles you picked');
  });

  it('says the sets, the weight and where it comes from', () => {
    const row = lift('a', { rir: 2, warmup_sets: 2 });
    expect(setsText(row, 'rir')).toBe('3 × 8-12 · RIR 2 · 2 warm-ups');
    expect(setsText(row, null)).toBe('3 × 8-12 · 2 warm-ups');
    const load = { kilograms: 62.5, source: 'related' as const, is_held: false };
    expect(loadText(lift('a', { load }), 'kg')).toEqual({
      ...{ weight: '62.5 kg', source: 'from a similar lift' },
    });
    expect(loadText(row, 'kg')).toBeNull();
    expect(cardioText(cardio).line).toBe('20 min easy in zone 2 to finish');
    const shorter = { ...cardio, before: { placement: 'finisher' as const, minutes: 25 } };
    expect(cardioText(shorter).line).toBe('20 min easy in zone 2 to finish (was 25 min)');
  });

  it('says what the Readiness answer changed and which steps wait', () => {
    const plan = (readiness: object) =>
      ({ ...workout().plan, readiness }) as unknown as SmartWorkout['plan'];
    expect(readinessText(workout())).toBeNull();
    expect(readinessText(workout({ plan: plan({ level: 'hold', score: 61 }) }))).toBe(
      'Readiness 61: same weights as last time',
    );
    const lighter = plan({ level: 'lighter', score: null });
    const before = { placement: 'finisher' as const, minutes: 10 };
    expect(readinessText(workout({ plan: lighter, cardio: { ...cardio, before } }))).toBe(
      'Fewer sets, no added weight, easy cardio: your answer for today',
    );
    const held = { kilograms: 50, source: 'progression' as const, is_held: true };
    expect(heldText(workout())).toBeNull();
    const lifts = ['a', 'b', 'c'].map((id) => lift(id, { load: held }));
    expect(heldText(workout({ lifts }))).toContain('on Lift a, Lift b and Lift c;');
  });

  it('says what the plans ahead changed', () => {
    const planned = {
      ...{ id: 'p', day: '2026-12-24', kind: 'strength' as const },
      document: { strength: { source: 'smart' as const, focus: 'lower' } },
    };
    const change = (over: object) =>
      aheadText(
        proposal({
          ahead: {
            change: { kind: 'lighterLegs', planned, done: null, ...over },
            planned: [],
          } as SmartProposal['ahead'],
        }),
        names,
      );
    expect(change({})).toBe('Lighter on legs: Smart workout · Lower tomorrow');
    expect(change({ kind: 'harder' })).toBe('A little more today: rest day tomorrow');
    const run = { ...{ workout_id: 'w', kind: 'cardio', name: 'Run', modality: 'run' } };
    expect(change({ kind: 'noCardio', planned: null, done: run })).toBe(
      'No cardio block: Run today',
    );
    expect(aheadText(proposal(), names)).toBeNull();
  });
});
