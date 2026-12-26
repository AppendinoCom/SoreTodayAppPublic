import { readFileSync } from 'node:fs';
import { afterEach, describe, expect, it } from 'vitest';
import type { PlanCheck, PlanFinding } from '../api/types';
import { setExerciseNames, shownExerciseName } from '../catalog/shownExercises';
import { setPlanTexts } from '../text/planTexts';
import { setLanguage } from '../text/text';
import { checkName, findingReader } from './findingText';

interface SharedFinding {
  title: string;
  body: string;
  fix: string | null;
  weeks?: string | null;
}

interface SharedCase {
  expected: { findings: SharedFinding[] };
}

const shared = JSON.parse(
  readFileSync(new URL('../../../fixtures/plan-check.json', import.meta.url), 'utf8'),
) as { cases: SharedCase[] };

/** A language that has every text: the English one with a mark in front. */
const MARKED = new Proxy<Record<string, string>>(
  {},
  { get: (_, text) => (typeof text === 'string' ? `§${text}` : undefined) },
);

const found = (over: Partial<PlanFinding>): PlanFinding => ({
  ...{ check: 'muscle_volume', name: 'Weekly sets', status: 'worth_a_look', is_guideline: false },
  ...{ title: '', text: '', fix: null, weeks: null, week: null, muscle: null },
  ...{ day_id: null, other_day_id: null, causes: [] },
  ...over,
});

const check = (days: string[], exercises: Record<string, string> = {}) =>
  ({
    weeks: [{ days: days.map((name, index) => ({ day_id: String(index), name })) }],
    exercise_names: exercises,
  }) as unknown as PlanCheck;

afterEach(() => {
  setLanguage('en', {});
  setPlanTexts({});
  setExerciseNames({});
});

describe('the sentences of the plan check', () => {
  it('are all known, as the shared cases have them', () => {
    setLanguage('de', MARKED);
    const say = findingReader(check([]));
    const all = shared.cases.flatMap(({ expected }) => expected.findings);
    expect(all.length).toBeGreaterThan(20);
    for (const { title, body, fix, weeks } of all) {
      const said = say(found({ title, text: body, fix, weeks: weeks ?? null }));
      for (const text of [said.title, said.text, said.fix, said.weeks])
        if (text !== null) expect(text, title).toMatch(/^§/);
    }
  });

  it('take their numbers, days and exercises along', () => {
    setLanguage('sk', {
      '{muscle} on {day} and {nextDay}': '{muscle}: {day} a {nextDay}',
      'Build {exercise} up to about {sets} a week.': '{exercise}: asi {sets} týždenne.',
      'In weeks {weeks}': 'V týždňoch {weeks}',
    });
    setPlanTexts({ 'Day 1: Squat and Press': 'Deň 1: Drep a tlak' });
    setExerciseNames({ '0025': 'Tlak na lavičke' });
    const names = { 'lib.0025': shownExerciseName('lib.0025', 'Barbell Bench Press') };
    const say = findingReader(check(['Day 1: Squat and Press', 'Pull'], names));
    expect(
      say(
        found({
          title: 'Quads on Day 1: Squat and Press and Pull',
          fix: 'Build Barbell Bench Press up to about 7.5 sets a week.',
          weeks: 'In weeks 1–3, 5',
        }),
      ),
    ).toMatchObject({
      title: 'Quads: Deň 1: Drep a tlak a Pull',
      fix: 'Tlak na lavičke: asi 7,5 sets týždenne.',
      weeks: 'V týždňoch 1–3, 5',
    });
  });

  it('stay as the server wrote them where they are new, and in English', () => {
    const said = found({ title: 'A new kind of finding', text: 'Why.' });
    expect(findingReader(check([]))(said)).toBe(said);
    setLanguage('de', MARKED);
    expect(findingReader(check([]))(said)).toMatchObject({ title: said.title, text: said.text });
    expect(checkName('Something new')).toBe('Something new');
  });
});
