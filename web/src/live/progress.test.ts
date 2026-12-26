import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import type { CardioGuide } from '../api/types';
import { blocksOf, isAllDone, progressOf, progressText, shortProgressText } from './progress';
import { exercise, line, loggedAs, workout } from './testWorkout';

type Part = CardioGuide['parts'][number];

/** The blocks of the session in the shared case: a warm-up, two rounds, a cool-down. */
const PLACES = [1, 2, 2, 2, 3];
const guide = (places: number[]): CardioGuide => ({
  parts: places.map((at) => ({ block: { at, of: 3 } }) as Part),
  ...{ run_walk: false, goal: null },
});

/** `working0* working1` of the shared cases as the lines of an exercise. */
const linesOf = (text: string) =>
  text.split(' ').map((each) => {
    const [, type, at, logged] = /^([a-z]+)(\d+)(\*?)$/.exec(each)!;
    const place = [type!, Number(at)] as const;
    return line(...place, { logged: logged ? loggedAs(...place) : null });
  });

const { cases } = JSON.parse(
  readFileSync(new URL('../../../fixtures/workout-sheet.json', import.meta.url), 'utf8'),
) as {
  cases: { sheets: [string, string][]; done: number; total: number; blocks?: [number, number] }[];
};

const rower = (text: string, more = {}) =>
  exercise('rower', linesOf(text), { guide: guide(PLACES), input_mode: 'distance', ...more });
const ALL = 'warmup0* working0* working1* working2* working3*';

describe('how far a workout is', () => {
  it('counts a cardio session by its blocks as the app and the API do', () => {
    const { sheets, done, total, blocks } = cases.find((each) => each.blocks)!;
    const exercises = sheets.map(([key, text]) =>
      key === 'c1/rower' ? rower(text) : exercise(key, linesOf(text)),
    );
    expect(progressOf(exercises)).toEqual({ done, total });
    expect(blocksOf(exercises)).toEqual({ done: blocks![0], total: blocks![1] });
    const shown = workout(exercises, { done_sets: done, total_sets: total });
    expect(progressText(shown)).toBe('1 of 3 sets · 1 of 3 blocks');
    expect(shortProgressText(shown)).toBe('1 of 3');
  });

  it('names only what the workout has', () => {
    const lifting = [exercise('bench', linesOf('working0'))];
    expect(progressText(workout(lifting, { total_sets: 1 }))).toBe('0 of 1 sets');
    expect(progressText(workout([rower(ALL)]))).toBe('3 of 3 blocks');
    expect(shortProgressText(workout([rower(ALL)]))).toBe('3 of 3');
    expect(progressText(workout([]))).toBe('');
    expect(shortProgressText(workout([]))).toBe('');
  });

  it('counts a session started freely, one part, as a set', () => {
    const free = exercise('run', linesOf('working0'), { guide: guide([1]) });
    expect(progressOf([free])).toEqual({ done: 0, total: 1 });
    expect(blocksOf([free])).toBeNull();
  });

  it('is all done once nothing asked for is left', () => {
    const bench = exercise('bench', linesOf('working0*'));
    const sets = { done_sets: 1, total_sets: 1 };
    const left = 'warmup0* working0 working1 working2 working3';
    expect(isAllDone(workout([bench, rower(left)], sets))).toBe(false);
    expect(isAllDone(workout([bench, rower(left, { skipped: true })], sets))).toBe(true);
    expect(isAllDone(workout([rower(ALL)]))).toBe(true);
    expect(isAllDone(workout([]))).toBe(false);
  });
});
