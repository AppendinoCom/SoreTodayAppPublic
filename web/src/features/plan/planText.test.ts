import { describe, expect, it } from 'vitest';
import type { PlannedSession } from '../../api/types';
import { TEST_CATALOGUE } from '../../cardio/testCatalogue';
import { choiceGroups } from './ActivityList';
import { blankForm } from './planItem';
import { itemText, type PlanWords } from './planText';
import { cardioDayOf, formOfLink, freeDay, newItemPath, withSuggestion } from './planWeek';

const words: PlanWords = { catalogue: TEST_CATALOGUE, routines: [], unit: 'km' };
const item = (kind: string, document: object, day = '2026-12-24') =>
  ({ id: 'a', day, kind, sort_order: 0, document }) as PlannedSession;
const said = (session: PlannedSession, how = words) => {
  const { kind, what, how: line, state } = itemText(session, how);
  return [kind, what.replaceAll('\u00a0', ' '), line, state];
};

describe('an item of the week in words', () => {
  it('names the activity, how far, how long and how hard', () => {
    const activity = { type: 'run', distanceKm: 10, effort: 'hard', importance: 'key' };
    const run = item('cardio', { minutes: 50, seriesId: 's', activity });
    expect(said(run)).toEqual([
      'cardio',
      'Run outside · 10 km · 50 min',
      'Key · Hard · Weekly',
      null,
    ]);
    expect(said(run, { ...words, unit: 'mi' })[1]).toBe('Run outside · 6.21 mi · 50 min');
  });

  it('says what the planner put there, a block after lifting too', () => {
    const cardio = { type: 'easy', modality: 'bike', afterLifting: true };
    expect(said(item('cardio', { minutes: 15, cardio }))).toEqual([
      'cardio',
      'Stationary bike · 15 min',
      'After lifting · Easy',
      null,
    ]);
    expect(said(item('rest', {}))).toEqual(['rest', '', '', null]);
  });

  it('tells the rounds of a built session and what became of an item', () => {
    const part = (kind: string, seconds: number) => ({ seconds, cardio: { kind, block: 1 } });
    const segments = [part('work', 30), part('recovery', 60), part('work', 30)];
    const activity = { type: 'ride', modality: 'bike', effort: 'hard' };
    const cardio = { type: 'intervals', modality: 'bike', segments };
    expect(said(item('cardio', { minutes: 2, cardio, activity }))).toEqual([
      'cardio',
      'Stationary bike · 2 min',
      'Hard · 2 × 0:30 / 1:00',
      null,
    ]);
    const football = { title: 'Football', activity: { type: 'sport', skipped: true } };
    expect(said(item('cardio', football))).toEqual(['cardio', 'Football', 'Moderate', 'skipped']);
    expect(said(item('strength', { title: 'Push', workoutId: 'w' }))[3]).toBe('done');
  });
});

describe('the week a session goes to', () => {
  it('counts from today, from its start ahead and from its end behind', () => {
    expect(cardioDayOf('2026-12-21', '2026-12-23')).toBe('2026-12-23');
    expect(cardioDayOf('2026-12-28', '2026-12-23')).toBe('2026-12-28');
    expect(cardioDayOf('2026-12-14', '2026-12-23')).toBe('2026-12-20');
  });

  it('offers the first free day', () => {
    const on = (day: string, kind: 'rest' | 'cardio', is_own = true, is_proposed = false) => ({
      ...{ day, kind, is_own, is_proposed },
    });
    const taken = [on('2026-12-23', 'rest'), on('2026-12-24', 'cardio', false)];
    expect(freeDay('2026-12-21', '2026-12-23', taken)).toBe('2026-12-25');
    // The planner's rest day and what it only offers make room.
    const offered = [on('2026-12-23', 'rest', false), on('2026-12-23', 'cardio', false, true)];
    expect(freeDay('2026-12-21', '2026-12-23', offered)).toBe('2026-12-23');
    expect(freeDay('2026-12-21', '2026-12-27', [on('2026-12-27', 'rest')])).toBe('2026-12-27');
    expect(freeDay('2026-12-14', '2026-12-23', [])).toBeNull();
  });

  it('carries the suggestion into the form', () => {
    const suggestion = { activity: 'bike', minutes: 30, effort: 'easy' } as const;
    const query = new URLSearchParams(newItemPath('2026-12-25', suggestion).split('?')[1]);
    const form = formOfLink(query, '2026-12-25', TEST_CATALOGUE);
    expect(form).toMatchObject({ day: '2026-12-25', pick: 'bike', minutes: '30', effort: 'easy' });
    const lifting = { ...blankForm('2026-12-25'), pick: 'strength' as const };
    expect(withSuggestion(lifting, { ...suggestion, activity: null }).pick).toBe('run');
    expect(formOfLink(new URLSearchParams('minutes=-4&activity=x'), 'd', TEST_CATALOGUE)).toEqual(
      blankForm('d'),
    );
  });
});

it('lists the activities the lifter does first and the ones they do not last', () => {
  const groups = choiceGroups(TEST_CATALOGUE, { skipped: ['swim'] }, 'your');
  expect(groups.map(({ label }) => label)).toEqual(['Cardio', 'Other', 'Not in your activities']);
  expect(groups[0]?.choices.map(({ id }) => id)).not.toContain('swim');
  expect(groups[2]?.choices.map(({ name }) => name)).toEqual(['Swim']);
  expect(choiceGroups(TEST_CATALOGUE, undefined, 'your')).toHaveLength(2);
  const ofClient = choiceGroups(TEST_CATALOGUE, { skipped: ['swim'] }, 'their');
  expect(ofClient.at(-1)?.label).toBe('Not in their activities');
});
