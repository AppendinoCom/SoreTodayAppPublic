/**
 * The standing week and the moves of a week, as the app reads them
 * (`app/lib/domain/week_plan/week_plan.dart`). Days are `2026-12-05`, weekdays 1 (Monday) to 7.
 */

export interface DayMove {
  from: string;
  to: string;
  movedAt: string;
}

/** Weekday of a calendar day, 1 (Monday) to 7 (Sunday). */
export function weekdayOf(day: string): number {
  const weekday = new Date(`${day}T00:00:00Z`).getUTCDay();
  return weekday === 0 ? 7 : weekday;
}

/** The calendar day `count` days after `day` (before, when negative). */
export function addDays(day: string, count: number): string {
  const date = new Date(`${day}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() + count);
  return date.toISOString().slice(0, 10);
}

/** Monday of the week of `day`. */
export function weekStart(day: string): string {
  return addDays(day, 1 - weekdayOf(day));
}

/** A day of a week once its moves are applied. */
export interface ScheduledDay {
  day: string;
  /** The routine to train; null is a rest day. */
  routineId: string | null;
  /** The day whose workout was moved here. */
  movedFrom: string | null;
  /** The day this day's own workout was moved to. */
  movedTo: string | null;
}

/** The moves within the week of `day`: older ones are over. */
export const movesOfWeek = <T extends DayMove>(moves: readonly T[], day: string): T[] => {
  const monday = weekStart(day);
  return moves.filter((move) => weekStart(move.from) === monday && weekStart(move.to) === monday);
};

/** Whether the workout of `from` may go to `to`: within the week of `today`, not into the past. */
export const canMoveDay = (from: string, to: string, today: string): boolean =>
  from !== to &&
  weekStart(from) === weekStart(today) &&
  weekStart(to) === weekStart(today) &&
  to >= today;

/**
 * The seven days of the week of `day`, Monday first, as the standing week has them and that week's
 * moves changed them: a move takes the workout of `from` to `to`; when `to` has one of its own,
 * the two days trade. Moves of other weeks are ignored; a week's moves apply in order.
 */
export function weekSchedule(
  routineByWeekday: ReadonlyMap<number, string>,
  moves: readonly DayMove[],
  day: string,
): ScheduledDay[] {
  const monday = weekStart(day);
  const days = Array.from({ length: 7 }, (_, index) => addDays(monday, index));
  /** The day of the week the workout now on each day was planned for. */
  const origins = new Map(days.map((d) => [d, d]));
  for (const { from, to } of movesOfWeek(moves, day).sort((a, b) =>
    a.movedAt.localeCompare(b.movedAt),
  )) {
    const origin = origins.get(from) ?? from;
    origins.set(from, origins.get(to) ?? to);
    origins.set(to, origin);
  }
  const plannedFor = (d: string) => routineByWeekday.get(weekdayOf(d)) ?? null;
  return days.map((d) => {
    const origin = origins.get(d) ?? d;
    const routineId = plannedFor(origin);
    const wentTo = days.find((other) => other !== d && origins.get(other) === d);
    return {
      day: d,
      routineId,
      movedFrom: origin !== d && routineId !== null ? origin : null,
      movedTo: plannedFor(d) === null ? null : (wentTo ?? null),
    };
  });
}

/** The routine of each day of the week of `day`, after its moves (`weekSchedule`). */
export const plannedWeek = (
  routineByWeekday: ReadonlyMap<number, string>,
  moves: readonly DayMove[],
  day: string,
): { day: string; routineId: string | null }[] =>
  weekSchedule(routineByWeekday, moves, day).map(({ day: d, routineId }) => ({
    day: d,
    routineId,
  }));
