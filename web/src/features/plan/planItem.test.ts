import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/planned-activities.json';
import type { PlannedSession, Routine } from '../../api/types';
import { TEST_CATALOGUE } from '../../cardio/testCatalogue';
import {
  blankForm,
  builtOf,
  documentOf,
  formOf,
  kindOf,
  onlyMoved,
  sessionRequestOf,
  SMART,
  type Choice,
  type PlanContext,
  type PlanForm,
} from './planItem';

const push = { id: 'r-push', name: 'Push day', document: { id: 'r-push', name: 'Push day' } };
const context: PlanContext = {
  catalogue: TEST_CATALOGUE,
  routines: [push] as unknown as Routine[],
  fromKm: (km) => km,
  toKm: (km) => km,
};
const item = (kind: string, document: object): PlannedSession =>
  ({ id: 'p1', day: '2026-12-24', kind, sort_order: 0, document }) as PlannedSession;

interface SharedCase {
  name: string;
  pick: string;
  distance_km?: number;
  minutes?: number;
  effort: string;
  importance?: string;
  weekly?: boolean;
  title?: string;
  strength?: { source: string; routineId?: string };
  kind: string;
  document: Record<string, unknown> & { activity: Record<string, unknown> };
}
const cases = shared.cases as unknown as SharedCase[];
const built = shared.built as unknown as SharedCase[];

const formFor = (c: SharedCase): PlanForm => ({
  ...blankForm('2026-12-24'),
  pick: c.pick as Choice,
  distance: c.distance_km === undefined ? '' : String(c.distance_km),
  minutes: c.minutes === undefined ? '' : String(c.minutes),
  effort: c.effort as PlanForm['effort'],
  importance: (c.importance ?? 'routine') as PlanForm['importance'],
  name: c.title ?? '',
  workout: c.strength ? (c.strength.routineId ?? SMART) : '',
});

/** What the form writes: the repeat goes in on saving, the cardio session comes from the API. */
function written({ document }: SharedCase) {
  const activity = { ...document.activity };
  delete activity['repeat'];
  const rest: Record<string, unknown> = { ...document, activity };
  delete rest['cardio'];
  return rest;
}

describe('an item of the plan as the app stores it', () => {
  it.each(cases)('writes $name', (c) => {
    expect(documentOf(formFor(c), context)).toEqual(written(c));
    expect(kindOf(formFor(c))).toBe(c.kind);
  });

  it.each(cases)('reads $name back into the form', (c) => {
    const form = formOf(item(c.kind, c.document), context);
    expect(form).toMatchObject({ pick: c.pick, effort: c.effort, built: false });
    expect(documentOf(form, context, { existing: c.document as never })).toEqual(written(c));
  });
});

describe('a session built from blocks', () => {
  const read = (c: SharedCase) => item(c.kind, c.document);

  it.each(built)('keeps every field of the plan and its parts: $name', (c) => {
    const session = read(c);
    const form = formOf(session, context);
    expect(form).toMatchObject({ pick: c.pick, effort: c.effort, built: true });
    expect(form.distance).toBe(c.distance_km === undefined ? '' : String(c.distance_km));
    const { cardio, ...rest } = c.document as SharedCase['document'] & { cardio: object };
    const sent: Record<string, unknown> = { ...cardio };
    delete sent['modality'];
    const blocks = builtOf(session.document);
    expect(documentOf(form, context, { existing: session.document, built: blocks })).toEqual({
      ...rest,
      cardio: sent,
    });
    expect(kindOf(form)).toBe('cardio');
  });

  it('is a plain plan again without its blocks', () => {
    const session = read(built[0]!);
    const form = { ...formOf(session, context), built: false };
    const document = documentOf(form, context, { existing: session.document });
    expect(document).not.toHaveProperty('cardio');
    expect(document).toMatchObject({ minutes: 15, activity: { type: 'ride', modality: 'bike' } });
    expect(builtOf(document)).toBeNull();
  });
});

describe('changing an item', () => {
  it('keeps the workout it started, its answers and its series', () => {
    const existing = {
      workoutId: 'w1',
      seriesId: 's1',
      activity: {
        type: 'run' as const,
        done: true,
        proposals: { 'day:2026-12-25': 'lighter' as const },
      },
    };
    const document = documentOf({ ...blankForm('2026-12-24'), minutes: '30' }, context, {
      existing,
    });
    expect(document).toMatchObject({ workoutId: 'w1', seriesId: 's1', minutes: 30 });
    expect(document.activity).toMatchObject({
      done: true,
      proposals: { 'day:2026-12-25': 'lighter' },
    });
  });

  it("keeps the program's day until another workout is picked", () => {
    const strength = { source: 'program' as const, programId: 'p', dayId: 'd1', weekNumber: 2 };
    const session = item('strength', { title: 'Upper A', strength, minutes: 60 });
    const form = formOf(session, context);
    const longer = documentOf({ ...form, minutes: '75' }, context, { existing: session.document });
    expect(longer).toMatchObject({ title: 'Upper A', minutes: 75, strength });
    const smart = documentOf({ ...form, workout: SMART }, context, { existing: session.document });
    expect(smart.strength).toEqual({ source: 'smart' });
    expect(smart.title).toBeUndefined();
  });

  it('tells a move from a change', () => {
    const before = blankForm('2026-12-24');
    expect(onlyMoved({ ...before, day: '2026-12-25' }, before)).toBe(true);
    expect(onlyMoved({ ...before, minutes: '20' }, before)).toBe(false);
  });

  it('reads an item written without an activity', () => {
    const base = item('cardio', { minutes: 25, cardio: { type: 'easy', modality: 'bike' } });
    expect(formOf(base, context)).toMatchObject({ pick: 'bike', effort: 'easy', minutes: '25' });
    expect(formOf(item('cardio', { cardio: { type: 'hiit' } }), context).pick).toBe('sport');
  });
});

it('asks what the phone starts only for cardio', () => {
  const form = { ...blankForm('2026-12-24'), minutes: '40', distance: '5' };
  expect(sessionRequestOf(form, context)).toEqual({
    activity: { type: 'run', distanceKm: 5, effort: 'moderate' },
    minutes: 40,
  });
  expect(sessionRequestOf({ ...form, pick: 'jump-rope' }, context)?.activity).not.toHaveProperty(
    'distanceKm',
  );
  expect(sessionRequestOf({ ...form, pick: 'rest' }, context)).toBeNull();
});
