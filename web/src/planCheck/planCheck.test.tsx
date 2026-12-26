import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it, vi } from 'vitest';
import type { PlanCheck, PlanCheckWeek, PlanFinding } from '../api/types';
import { checkedForText, countWords, dayLabels } from './checkText';
import { FindingList } from './FindingList';
import { crowdedDayOf } from './MuscleSets';
import { checkPath, pathOfPlace, placeOf, placeText } from './places';

const bench = { day_id: 'd1', slot_id: 's1', exercise_id: 'bench', sets: 5 };
const fly = { day_id: 'd2', slot_id: 's7', exercise_id: 'fly', sets: 3 };

const finding = (over: Partial<PlanFinding> = {}): PlanFinding => ({
  ...{ check: 'muscle_volume', name: 'Weekly sets', status: 'worth_a_look', is_guideline: false },
  ...{ title: 'Chest: 8 sets a week', text: 'Below the range.', fix: 'Add about 2 sets.' },
  ...{ weeks: 'In weeks 2–3', week: 2, muscle: 'chest', day_id: null, other_day_id: null },
  ...{ causes: [bench, fly] },
  ...over,
});

const day = (id: string, name: string, position: number, sets: number, routine: string | null) => ({
  ...{ day_id: id, routine_id: routine, name, position, sets: 10, minutes: 50 },
  ...{ minutes_status: 'on_target' as const },
  muscles: [{ muscle: 'chest' as const, sets, in_a_row: null }],
});

const week = (number: number): PlanCheckWeek =>
  ({
    ...{ week_number: number, kind: 'normal', sets: 20, status: 'worth_a_look' },
    muscles: [],
    days: [day('d1', 'Push', 0, 13, 'r1'), day('d2', 'Upper', 3, 3, 'r2')],
    ...{ balances: [], movements: [], reps: { heavy: 0, moderate: 0, light: 0 } },
    not_classified: [],
  }) as PlanCheckWeek;

const plan = (kind: PlanCheck['subject']['kind'], weeks = 1): PlanCheck => ({
  subject: { kind, id: kind === 'week' ? null : 'plan 1', name: 'My plan' },
  checked_for: { goal: 'buildMuscle', level: 'intermediate', session_minutes: 60 },
  is_empty: false,
  counts: { on_target: 6, worth_a_look: 1, holding_back: 0 },
  ...{ findings: [finding()], on_target: [], shown_week: 1 },
  weeks: Array.from({ length: weeks }, (_, index) => week(index + 1)),
  exercise_names: { bench: 'Bench Press', fly: 'Cable Fly' },
});

describe('where a finding is', () => {
  it('is the exercise that gives the muscle the most', () => {
    expect(placeOf(finding())).toEqual({
      ...{ week: 2, dayId: 'd1', slotId: 's1', exerciseId: 'bench' },
    });
  });

  it('is on the day the finding names', () => {
    expect(placeOf(finding({ day_id: 'd2' }))).toMatchObject({ dayId: 'd2', slotId: 's7' });
    expect(placeOf(finding({ day_id: 'd9' }))).toMatchObject({ dayId: 'd9', slotId: null });
  });

  it('is the plan where nothing in it is the cause', () => {
    const whole = placeOf(finding({ causes: [], week: null }));
    expect(placeText(whole, plan('program', 8))).toBeNull();
    expect(pathOfPlace(whole, plan('week'), false)).toBe('/workouts/plan');
  });

  it('is named by week, day and exercise as far as the plan has them', () => {
    const place = placeOf(finding());
    expect(placeText(place, plan('program', 8))).toBe('Week 2 · Push · Bench Press');
    expect(placeText(place, plan('program'))).toBe('Push · Bench Press');
    expect(placeText(place, plan('week'))).toBe('Mon · Push · Bench Press');
    expect(placeText(place, plan('routine'))).toBe('Bench Press');
  });

  it('opens the editor there', () => {
    const place = placeOf(finding());
    expect(pathOfPlace(place, plan('program', 8), false)).toBe(
      '/workouts/programs/plan%201?week=2&day=d1&slot=s1',
    );
    expect(pathOfPlace(place, plan('week'), false)).toBe('/workouts/routines/r1?slot=s1');
    expect(pathOfPlace(place, plan('routine'), false)).toBe('/workouts/routines/plan%201?slot=s1');
  });

  it('opens the plan to read for who may not change it', () => {
    const place = placeOf(finding());
    expect(pathOfPlace(place, plan('program', 8), true)).toContain('/plan%201/plan');
    expect(pathOfPlace(place, plan('week'), true)).toBe('/workouts/routines/r1/plan');
  });
});

describe('the words of the check', () => {
  it('counts what there is, worst first', () => {
    const counts = { on_target: 6, worth_a_look: 2, holding_back: 1 };
    expect(countWords(counts).map(({ text }) => text)).toEqual([
      ...['1 holding you back', '2 worth a look', '6 on target'],
    ]);
    expect(countWords({ ...counts, holding_back: 0 })).toHaveLength(2);
  });

  it('says what it was checked for', () => {
    expect(checkedForText(plan('week').checked_for)).toBe(
      'Checked for Build muscle · Intermediate',
    );
  });

  it('labels days by weekday, by name, or by number where there is no room', () => {
    const { days } = week(1);
    expect(dayLabels('week', days, false)).toEqual(['Mon', 'Thu']);
    expect(dayLabels('program', days, true)).toEqual(['Push', 'Upper']);
    expect(dayLabels('program', days, false)).toEqual(['1', '2']);
  });

  it('has a page for each kind of plan', () => {
    expect(checkPath(plan('week').subject)).toBe('/workouts/plan/check');
    expect(checkPath(plan('program').subject)).toBe('/workouts/programs/plan%201/check');
    expect(checkPath(plan('routine').subject)).toBe('/workouts/routines/plan%201/check');
  });
});

describe('a muscle whose week is in the range', () => {
  const chest = { muscle: 'chest', sets: 16, min: 10, max: 20, causes: [] } as const;

  it('names the day with too many of its sets', () => {
    const entry = { ...chest, causes: [], status: 'worth_a_look' as const };
    expect(crowdedDayOf(entry, week(1))).toBe('13 sets on Push');
  });

  it('has nothing to add where the bar says it', () => {
    const entry = { ...chest, causes: [] };
    expect(crowdedDayOf({ ...entry, status: 'on_target' }, week(1))).toBeNull();
    expect(crowdedDayOf({ ...entry, sets: 22, status: 'worth_a_look' }, week(1))).toBeNull();
  });
});

describe('the list of findings', () => {
  it('links to the part of a saved plan', () => {
    const check = plan('program', 8);
    const html = renderToStaticMarkup(
      <MemoryRouter>
        <FindingList check={check} opens={{ to: (place) => pathOfPlace(place, check, false) }} />
      </MemoryRouter>,
    );
    expect(html).toContain('href="/workouts/programs/plan%201?week=2&amp;day=d1&amp;slot=s1"');
    for (const text of ['Worth a look', 'Chest: 8 sets a week', 'Add about 2 sets.'])
      expect(html).toContain(text);
    expect(html).not.toContain('A guideline is not a grade');
  });

  it('opens the place in the editor it is in', () => {
    const html = renderToStaticMarkup(
      <FindingList
        check={{ ...plan('program', 8), findings: [finding({ is_guideline: true })] }}
        opens={{ run: vi.fn() }}
      />,
    );
    expect(html).toContain('<button');
    expect(html).not.toContain('href');
    expect(html).toContain('In weeks 2–3 · Guideline');
    expect(html).toContain('A guideline is not a grade');
  });
});
