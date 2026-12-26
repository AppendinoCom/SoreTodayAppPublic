import type { CoachClientCalendar } from '../../../api/types';
import type { CardioCatalogue } from '../../../cardio/types';
import { plannedName } from '../../../programs/plannedName';
import { statusText } from '../../../programs/plannedStatus';
import { t } from '../../../text/text';

export type CalendarWorkout = CoachClientCalendar['workouts'][number];
export type CalendarSession = CoachClientCalendar['planned'][number];

/** What the calendar holds for one day. */
export interface CalendarDayItems {
  workouts: CalendarWorkout[];
  planned: CalendarSession[];
  /** Rest days the plan has, which the month leaves out. */
  rest: CalendarSession[];
  notes: CoachClientCalendar['notes'];
}

/**
 * The day's workouts, notes and the planned sessions still open. A planned session a workout
 * replaced is left out, so a day never shows the same session twice: the one the workout was
 * started from (`document.workoutId`, the app's rule), else a strength session of the same title
 * that day, for a workout logged without starting it from the plan.
 */
export function itemsOf(calendar: CoachClientCalendar | undefined, day: string): CalendarDayItems {
  const workouts = (calendar?.workouts ?? []).filter((w) => w.day === day);
  const ofDay = (calendar?.planned ?? []).filter((p) => p.day === day);
  const planned = ofDay.filter((p) => p.kind !== 'rest');
  return {
    workouts,
    planned: openPlanned(planned, workouts),
    rest: ofDay.filter((p) => p.kind === 'rest'),
    notes: (calendar?.notes ?? []).filter((n) => n.day === day),
  };
}

function openPlanned(planned: CalendarSession[], workouts: CalendarWorkout[]): CalendarSession[] {
  const unpaired = new Set(workouts.map((w) => w.id));
  const open: CalendarSession[] = [];
  const byStart = planned.filter((p) => {
    const id = p.document.workoutId;
    if (id === undefined || id === null || !unpaired.has(id)) return true;
    unpaired.delete(id);
    return false;
  });
  for (const session of byStart) {
    const twin = workouts.find(
      (w) => unpaired.has(w.id) && session.kind === 'strength' && sameTitle(w.title, session),
    );
    if (twin === undefined) open.push(session);
    else unpaired.delete(twin.id);
  }
  return open;
}

function sameTitle(title: string, session: CalendarSession): boolean {
  const planned = session.document.title?.trim().toLowerCase();
  return planned !== undefined && planned !== '' && planned === title.trim().toLowerCase();
}

/** A planned session as one short line: what the plan calls it, else its kind. */
export function plannedTitle(
  session: CalendarSession,
  catalogue: CardioCatalogue | undefined,
): string {
  // The client's routines are not read here: a session of one carries its title.
  const name = plannedName(session.document, { catalogue, routineName: () => undefined });
  if (name?.trim()) return name.trim();
  if (session.kind === 'rest') return t('Rest day');
  return session.kind === 'cardio' ? t('Cardio') : t('Strength');
}

/** Missed, skipped, done or still planned, as the API counts it; a rest day gone by says nothing. */
export const plannedState = (session: CalendarSession): string | null =>
  statusText(session) ?? (session.status === 'done' ? null : t('Planned'));
