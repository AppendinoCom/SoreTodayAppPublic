import { describe, expect, it } from 'vitest';
import { exercisesOfPlan, planVolume } from './plan-volume.js';

const muscles: Record<string, { primary: string[]; secondary: string[] }> = {
  bench: { primary: ['Chest'], secondary: ['Triceps'] },
  curl: { primary: ['Hamstrings'], secondary: [] },
  run: { primary: ['Quads'], secondary: [] },
};
const musclesOf = (id: string) => muscles[id] ?? { primary: [], secondary: [] };
const slot = (id: string, exercise: string, sets: number, extra: object = {}) => ({
  id,
  exercise,
  warmups: [{ x: 2, reps: '10', rest: 30 }],
  sets: [{ x: sets, reps: '8', rest: 60 }],
  ...extra,
});
const setsOf = (week: ReturnType<typeof planVolume>[number] | undefined, muscle: string) =>
  week?.muscles.find((entry) => entry.muscle === muscle)?.sets ?? 0;

describe('what a program asks for', () => {
  it('counts planned sets by the rule of the weekly volume', () => {
    const [week] = planVolume(
      {
        days: [
          {
            id: 'd1',
            name: 'Push',
            slots: [
              slot('a', 'bench', 3, { extensions: [{ x: 2, type: 'drop' }] }),
              slot('b', 'run', 1, { input: 'distance' }),
            ],
          },
          { id: 'd2', name: 'Rest' },
        ],
      },
      musclesOf,
    );
    // Three working sets whole and two drops half; the triceps take half of that.
    expect(setsOf(week, 'Chest')).toBe(4);
    expect(setsOf(week, 'Triceps')).toBe(2);
    // A run covers a distance and trains no muscle set by set, but it is a set of the week.
    expect(setsOf(week, 'Quads')).toBe(0);
    expect(week?.workSets).toBe(6);
    expect(week?.days).toMatchObject([
      { dayId: 'd1', exercises: 2, workSets: 6 },
      { dayId: 'd2', exercises: 0, workSets: 0, minutes: 0 },
    ]);
    expect(week?.days[0]?.minutes).toBeGreaterThan(0);
  });

  it('reads every week with its own changes', () => {
    const program = {
      days: [
        {
          id: 'd1',
          name: 'Legs',
          slots: [slot('a', 'curl', 4), { ...slot('b', 'bench', 2), weeks: [2] }],
        },
      ],
      weeks: [{}, { patches: { a: { sets: [{ x: 6, reps: '8' }] } } }],
    };
    const weeks = planVolume(program, musclesOf);
    expect(weeks.map((week) => setsOf(week, 'Hamstrings'))).toEqual([4, 6]);
    expect(weeks.map((week) => setsOf(week, 'Chest'))).toEqual([0, 2]);
    expect(exercisesOfPlan(program).sort()).toEqual(['bench', 'curl']);
  });

  it('tells when a muscle falls well under the normal weeks before', () => {
    const at = (sets: number) => ({ patches: { a: { sets: [{ x: sets, reps: '8' }] } } });
    const weeks = planVolume(
      {
        days: [{ id: 'd1', name: 'Legs', slots: [slot('a', 'curl', 8)] }],
        weeks: [{ kind: 'intro', ...at(3) }, {}, {}, at(4), { label: 'Deload', ...at(2) }, at(6)],
      },
      musclesOf,
    );
    expect(weeks.map((week) => week.drops)).toEqual([
      [],
      [],
      [],
      [{ muscle: 'Hamstrings', sets: 4, usual: 8 }],
      [],
      [],
    ]);
  });

  it('says nothing of a muscle that never had much', () => {
    const weeks = planVolume(
      {
        days: [{ id: 'd1', name: 'Legs', slots: [{ ...slot('a', 'curl', 3), weeks: [1] }] }],
        weeks: [{}, {}],
      },
      musclesOf,
    );
    expect(weeks[1]?.drops).toEqual([]);
  });
});
