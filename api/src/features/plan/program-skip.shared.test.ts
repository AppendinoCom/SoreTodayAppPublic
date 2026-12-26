import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { runProgress, type Position, type RunWorkout } from '../../engine/plan/run-position.js';
import {
  leftoverAnswerOf,
  leftoverBehaviorOf,
  leftoverKey,
  leftoverPrompt,
  weekLeftover,
} from '../../engine/plan/week-leftover.js';

interface SkipCase {
  name: string;
  now: string;
  utcOffsetMinutes: number;
  firstWeekday: number;
  weeks?: number;
  program?: Record<string, unknown> & { weeks: unknown[] };
  workouts: { at: string; day: string; done?: boolean }[];
  skipped: { cycle: number; day: string }[];
  next: string | null;
  status: Record<string, string>;
  leftover: { week: number; days: string[]; nextWeekDay: string | null } | null;
}

/** The cases the app reads too (`fixtures/program-skip.json`); the app is the reference. */
const shared = JSON.parse(
  readFileSync(new URL('../../../../fixtures/program-skip.json', import.meta.url), 'utf8'),
) as {
  program: Record<string, unknown> & { weeks: unknown[] };
  cases: SkipCase[];
  prompts: {
    cases: { leftover: boolean; behavior: unknown; answer: unknown; prompt: string }[];
  };
};

const at = (position: string): Position => {
  const [week, day] = position.split('/');
  return { weekNumber: Number(week), dayId: day ?? '' };
};
const name = (p: Position) => `${p.weekNumber}/${p.dayId}`;

describe('skipping days and the leftover of a week, on the shared cases', () => {
  it.each(shared.cases)('$name', (c) => {
    const base = c.program ?? shared.program;
    const program = { ...base, weeks: base.weeks.slice(0, c.weeks ?? base.weeks.length) };
    const workouts: RunWorkout[] = c.workouts.map((w) => ({
      startedAt: w.at,
      completedAt: w.done === false ? null : w.at,
      programId: 'p',
      cycle: 1,
      weekNumber: at(w.day).weekNumber,
      dayId: at(w.day).dayId,
    }));
    const progress = runProgress(
      program,
      [],
      {
        programId: 'p',
        cycle: 1,
        pointer: null,
        skipped: c.skipped.map((s) => ({ cycle: s.cycle, ...at(s.day) })),
      },
      workouts,
    );
    expect(progress.next === null ? null : name(progress.next)).toBe(c.next);
    for (const [day, status] of Object.entries(c.status)) {
      expect([day, progress.statusOf(at(day))]).toEqual([day, status]);
    }
    const leftover = weekLeftover(progress, c.now, {
      utcOffsetMinutes: c.utcOffsetMinutes,
      firstWeekday: c.firstWeekday,
    });
    expect(
      leftover === null
        ? null
        : {
            week: leftover.weekNumber,
            days: leftover.days.map(name),
            nextWeekDay: leftover.nextWeekDay === null ? null : name(leftover.nextWeekDay),
          },
    ).toEqual(c.leftover);
  });

  it.each(shared.prompts.cases)('$behavior $answer → $prompt', (c) => {
    const leftover = { weekNumber: 1, days: [{ weekNumber: 1, dayId: 'd4' }], nextWeekDay: null };
    expect(
      leftoverPrompt(c.leftover ? leftover : null, {
        key: leftoverKey('p', 1, 1),
        behavior: leftoverBehaviorOf(c.behavior),
        answer: leftoverAnswerOf(c.answer),
        today: '2026-12-21',
      }),
    ).toBe(c.prompt);
  });
});
