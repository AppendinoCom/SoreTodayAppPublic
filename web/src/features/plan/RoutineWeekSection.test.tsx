import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it, vi } from 'vitest';
import type { Routine, RoutineWeek, RoutineWeekDay } from '../../api/types';
import { dayRemark, moveMenu, RoutineWeekSection } from './RoutineWeekSection';

vi.mock('../../routines/useRoutineChoices', () => ({
  useRoutineChoices: (routines: readonly Routine[]) =>
    routines.map(({ id, name }) => ({ value: id, label: name })),
}));

const DAYS = [21, 22, 23, 24, 25, 26, 27].map((day) => `2026-12-${day}`);
const [, , , THURSDAY = '', FRIDAY = '', SATURDAY = ''] = DAYS;
const AHEAD = DAYS.slice(2);

const day = (at: string, name: string | null, patch: Partial<RoutineWeekDay> = {}) => ({
  day: at,
  routine_id: name && name.toLowerCase(),
  routine_name: name,
  moved_from: null,
  moved_to: null,
  is_trained: false,
  can_move_to: name ? AHEAD.filter((other) => other !== at) : [],
  ...patch,
});

const week = (patch: Partial<RoutineWeek> = {}): RoutineWeek => ({
  today: AHEAD[0] ?? '',
  is_managed: false,
  follows_program: false,
  weekdays: DAYS.map((at, index) => ({
    weekday: index + 1,
    routine_id: at === THURSDAY ? 'push' : null,
    routine_name: at === THURSDAY ? 'Push' : null,
  })),
  days: DAYS.map((at) => day(at, at === THURSDAY ? 'Push' : null)),
  has_moves: false,
  ...patch,
});

describe('moving a workout within the week', () => {
  it('sends a workout to another day and asks for one on a rest day', () => {
    const shown = week();
    const change = vi.fn();
    const from = moveMenu(day(THURSDAY, 'Push'), shown, change);
    expect(from[0]?.heading).toBe('Move Push to');
    expect(from.map(({ label }) => label)).toContain('Friday, December 25 · Rest day');
    from.at(-1)?.onSelect();
    expect(change).toHaveBeenLastCalledWith({ type: 'move', from: THURSDAY, to: DAYS[6] });
    const to = moveMenu(day(FRIDAY, null), shown, change);
    expect(to.map(({ label }) => label)).toEqual(['Thursday, December 24 · Push']);
    to[0]?.onSelect();
    expect(change).toHaveBeenLastCalledWith({ type: 'move', from: THURSDAY, to: FRIDAY });
  });

  it('says what is different about a day', () => {
    expect(dayRemark(day(FRIDAY, 'Push'))).toBeNull();
    expect(dayRemark(day(FRIDAY, 'Push', { moved_from: THURSDAY }))).toBe('Moved from Thursday');
    expect(dayRemark(day(THURSDAY, null, { moved_to: SATURDAY }))).toBe('Moved to Saturday');
    expect(dayRemark(day(THURSDAY, 'Push', { is_trained: true }))).toBe('Done');
    // A workout outside the plan does not make a rest day done.
    expect(dayRemark(day(THURSDAY, null, { is_trained: true }))).toBeNull();
  });
});

describe('the section of routines by day', () => {
  const routines = [{ id: 'push', name: 'Push', folder: null }] as unknown as Routine[];
  const show = (shown: RoutineWeek, patch = {}) =>
    renderToStaticMarkup(
      <MemoryRouter>
        <RoutineWeekSection
          {...{ week: shown, routines, readOnly: false, isAccepted: false, isBusy: false }}
          onChange={() => undefined}
          {...patch}
        />
      </MemoryRouter>,
    );

  it('has a routine to pick for each weekday, and no picker for who only reads', () => {
    expect(show(week()).match(/<select/g)).toHaveLength(7);
    expect(show(week())).toContain('1 training day a week');
    const read = show(week({ has_moves: true }), { readOnly: true });
    expect(read).not.toContain('<select');
    expect(read).not.toContain('Undo this week');
    expect(show(week({ has_moves: true }))).toContain('Undo this week');
  });

  it('is folded while a program runs and asks for a routine first', () => {
    const waiting = show(week({ follows_program: true }));
    expect(waiting).not.toContain('<select');
    expect(waiting).toContain('Show');
    expect(show(week(), { routines: [] })).toContain('/workouts/routines/new');
  });

  it('tells that a planned week takes the change in only once it is planned again', () => {
    expect(show(week())).not.toContain('plan the rest again');
    expect(show(week(), { isAccepted: true })).toContain('plan the rest again');
  });
});
