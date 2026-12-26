import { describe, expect, it } from 'vitest';
import type { CardioGuide } from '../../api/types';
import { exercise, line, loggedAs, workout } from '../testWorkout';
import { doneSession, doneSessionText } from './doneSession';
import { nextText, placeText, targetText } from './guideText';
import { newClock, pressed } from './partClock';
import { beepsAhead } from './partCues';
import { leadsCardio, partValues, resultByPart, sessionOf, shares } from './session';
import { plannedResult, shownSession } from './shownSession';

type Part = CardioGuide['parts'][number];

const part = (kind: Part['kind'], more: Partial<Part>): Part => ({
  ...{ kind, seconds: null, meters: null, estimated_seconds: more.seconds ?? 0 },
  ...{ effort: 4, zone_from: 2, zone_to: 2, pace: null, incline: null },
  ...{ round: null, block: { at: 1, of: 2 } },
  ...more,
});

const hard = { effort: 8, zone_from: 4, zone_to: 4 };
const round = (at: number) => ({ round: { at, of: 2 }, block: { at: 2, of: 2 } });
const parts = [
  part('warmup', { seconds: 300 }),
  part('work', { seconds: 60, ...hard, ...round(1) }),
  part('recovery', { seconds: 90, ...round(1) }),
  part('work', { seconds: 60, ...hard, ...round(2) }),
];
const guide: CardioGuide = { parts, run_walk: false, goal: null };
const lines = () => [
  line('warmup', 0, { planned: { seconds: 300 } }),
  ...[0, 1, 2].map((at) => line('working', at, { planned: { seconds: 60 } })),
];
const rower = (more = {}) => exercise('row', lines(), { guide, input_mode: 'distance', ...more });

const NOW = Date.parse('2026-12-22T18:00:00.000Z');
const at = (seconds: number) => NOW + seconds * 1000;
const by = { bounds: [120, 140, 155, 168], style: 'per500m', unit: 'km' } as const;

describe('a workout with cardio', () => {
  it('has a timer beside its own, led part by part or plain', () => {
    const bench = exercise('bench', [line('working', 0)]);
    const run = exercise('run', [line('working', 0)], { input_mode: 'distance' });
    expect(leadsCardio(workout([bench]))).toBe(false);
    expect(leadsCardio(workout([bench, rower()]))).toBe(true);
    expect(leadsCardio(workout([run]))).toBe(true);
  });
});

describe('a cardio session in a workout', () => {
  it('is led while it has parts left, and only as it was planned', () => {
    expect(sessionOf(rower())).toMatchObject({ guide, isPlain: false });
    expect(sessionOf(rower({ skipped: true }))).toBeNull();
    expect(sessionOf(exercise('bench', [line('working', 0)]))).toBeNull();
    const done = lines().map((each) => ({ ...each, logged: loggedAs(each.type, each.set_index) }));
    expect(sessionOf(rower({ lines: done }))).toBeNull();
  });

  it('times the set plain cardio is at towards what is planned', () => {
    const plain = exercise(
      'row',
      [
        line('working', 0, { logged: loggedAs('working', 0) }),
        line('working', 1, { planned: { seconds: 1800 } }),
      ],
      { input_mode: 'distance' },
    );
    const session = sessionOf(plain)!;
    expect(session).toMatchObject({
      isPlain: true,
      guide: { goal: { kind: 'time', value: 1800 } },
    });
    expect(session.lines.map((each) => each.set_index)).toEqual([1]);
    const clock = pressed(newClock(session.guide.parts), session.guide.parts, 'start', NOW);
    expect(shownSession(session, clock, at(60), by)).toMatchObject({
      ...{ counter: '1:00', lines: ['Goal 30:00'] },
    });
    expect(shownSession(session, clock, at(1801), by).lines).toEqual(['Goal 30:00 reached']);
  });

  it('says the part, what to keep to, how long and what is next', () => {
    const session = sessionOf(rower())!;
    const clock = pressed(newClock(parts), parts, 'start', NOW);
    const later = pressed(clock, parts, 'next', at(100));
    expect(shownSession(session, later, at(110), by)).toEqual({
      ...{ counter: '0:50', label: 'Work', kind: 'work', place: 'Round 1 of 2 · 3:20 to go' },
      lines: ['Zone 4 · 155–167 bpm · Effort 8/10', 'Next: 1:30 Rest'],
    });
    const over = pressed(later, parts, 'finish', at(130));
    expect(shownSession(session, over, at(500), by)).toMatchObject({
      ...{ counter: '2:10', label: 'Session ended' },
    });
    expect(plannedResult(session, newClock(parts), NOW)).toEqual({ seconds: 510, meters: null });
  });

  it('names a pace as the activity is measured', () => {
    const paced = part('work', { ...hard, pace: [280, 300], meters: 400, incline: 1.5 });
    const target = (style: 'perDistance' | 'speed') =>
      targetText(paced, { bounds: null, style, unit: 'km' });
    expect(target('perDistance')).toBe(
      'Zone 4 · Only a few words at a time · Effort 8/10 · 4:40–5:00 /km · 1.5 % incline',
    );
    expect(target('speed')).toContain('12–12.9 km/h');
    expect(placeText(parts[0]!)).toBe('Block 1 of 2');
    expect(nextText({ parts: [paced, paced], run_walk: true, goal: null }, 0, 'km')).toBe(
      'Next: 400 m Run',
    );
    expect(nextText(guide, 3, 'km')).toBe('Last segment');
  });
});

describe('what a session is logged as', () => {
  it('takes the distance of a part only where it had no time', () => {
    expect(partValues(61, { seconds: 60, meters: 200 }, null)).toEqual({
      ...{ seconds: 61, meters: null },
    });
    expect(partValues(95, { seconds: null, meters: 400 }, null)).toEqual({
      ...{ seconds: 95, meters: 400 },
    });
    const goal = { kind: 'distance', value: 5000 } as const;
    expect(partValues(1500, { seconds: null, meters: null }, goal).meters).toBe(5000);
  });

  it('shares a whole out so the parts add up to it', () => {
    expect(shares(100, [1, 1, 1])).toEqual([33, 34, 33]);
    expect(shares(5, [])).toEqual([]);
    const details = { hr: 148, kcal: 320 };
    const all = resultByPart(parts, { done: [] }, { seconds: 1020, meters: 3001, details });
    expect(all.map(({ seconds }) => seconds)).toEqual([600, 120, 180, 120]);
    expect(all.reduce((sum, { meters }) => sum + (meters ?? 0), 0)).toBe(3001);
    expect(all.map(({ cardio }) => cardio)).toEqual([
      ...[{ hr: 148 }, { hr: 148 }, { hr: 148 }],
      { hr: 148, kcal: 320 },
    ]);
  });

  it('keeps the times of the clock and logs only what was reached', () => {
    const done = { done: [300, 42] };
    const some = resultByPart(parts, done, { seconds: 342, meters: null, details: {} });
    expect(some.map(({ seconds, meters }) => [seconds, meters])).toEqual([
      [300, null],
      [42, null],
    ]);
  });

  it('leaves parts by distance their own metres', () => {
    const mixed = [part('work', { meters: 400 }), part('recovery', { seconds: 90 })];
    const done = { done: [100, 90] };
    const of = (meters: number) =>
      resultByPart(mixed, done, { seconds: 190, meters, details: {} }).map((one) => one.meters);
    expect(of(600)).toEqual([400, 200]);
    // Less than planned was done: then the time says how it was shared.
    expect(of(380)).toEqual([200, 180]);
  });

  it('reads as one session once it is done', () => {
    const logged = (at: number, some: object, cardio: object) =>
      line('working', at, { logged: { ...loggedAs('working', at, some), cardio } as never });
    const done = doneSession({
      lines: [
        logged(0, { seconds: 600, meters: 2000 }, { hr: 150 }),
        logged(1, { seconds: 200, meters: 500 }, { hr: 110, kcal: 200 }),
        line('working', 2),
      ],
    })!;
    expect(done).toEqual({
      ...{ seconds: 800, meters: 2500, parts: 2 },
      details: { hr: 140, kcal: 200 },
    });
    const activity = {
      ...{ metrics: ['heartRate' as const, 'calories' as const], has_stroke: false },
      pace_style: 'per500m' as const,
    };
    expect(doneSessionText(done, activity, 'km')).toBe(
      '2.5 km · 13:20 · 2:40 /500 m · 140 bpm · 200 kcal',
    );
    expect(doneSession({ lines: lines() })).toBeNull();
  });
});

describe('the beeps of a session', () => {
  it('counts down to each next part and is silent at the end', () => {
    const clock = pressed(newClock(parts), parts, 'start', NOW);
    const beeps = beepsAhead(clock, guide, at(298.5));
    expect(beeps.slice(0, 3)).toEqual([
      { beep: 'lastTick', inSeconds: 0.5 },
      ...[{ beep: 'end', inSeconds: 1.5 }],
      { beep: 'lastTick', inSeconds: 58.5 },
    ]);
    expect(beeps.filter(({ beep }) => beep === 'end').map((each) => each.inSeconds)).toEqual([
      ...[1.5, 61.5, 151.5],
    ]);
    expect(beepsAhead(pressed(clock, parts, 'pause', at(10)), guide, at(20))).toEqual([]);
  });

  it('stops at a part by distance, and sounds a goal by time once', () => {
    const waits = [part('work', { meters: 400 }), part('recovery', { seconds: 90 })];
    const start = (of: typeof parts) => pressed(newClock(of), of, 'start', NOW);
    expect(beepsAhead(start(waits), { parts: waits, goal: null }, NOW)).toEqual([]);
    const open = [part('steady', {})];
    const goal = { kind: 'time', value: 600 } as const;
    expect(beepsAhead(start(open), { parts: open, goal }, at(100))).toEqual([
      { beep: 'end', inSeconds: 500 },
    ]);
    expect(beepsAhead(start(open), { parts: open, goal }, at(700))).toEqual([]);
  });
});
