import type { PlanCheck, PlanCheckWeek, PlanFinding } from '../api/types';
import { programPlanPath, routinePlanPath } from '../programs/paths';
import { weekdayOf } from './checkText';
import { planText } from '../text/planTexts';
import { t } from '../text/text';

/** Where in the plan a finding is, and the page that shows it. */

export interface Place {
  week: number | null;
  dayId: string | null;
  slotId: string | null;
  exerciseId: string | null;
}

/** The day a finding is about and what gives it the most sets there; else what does in the week. */
export function placeOf(finding: PlanFinding): Place {
  const [first] = finding.causes;
  const dayId = finding.day_id ?? first?.day_id ?? null;
  const cause = finding.causes.find((each) => each.day_id === dayId);
  return {
    ...{ week: finding.week, dayId },
    slotId: cause?.slot_id ?? null,
    exerciseId: cause?.exercise_id ?? null,
  };
}

type Cause = PlanCheckWeek['muscles'][number]['causes'][number];

/** Where an exercise that feeds a muscle is. */
export const placeOfCause = (cause: Cause, week: number): Place => ({
  ...{ week, dayId: cause.day_id, slotId: cause.slot_id, exerciseId: cause.exercise_id },
});

/** The name of the place: `Week 8 · Push · Bench Press`; null for the plan as a whole. */
export function placeText(place: Place, check: PlanCheck): string | null {
  const week = check.weeks.find((each) => each.week_number === place.week) ?? check.weeks[0];
  const day = week?.days.find((each) => each.day_id === place.dayId);
  const isLong = check.weeks.length > 1 && place.week !== null;
  const parts = [
    isLong && t('Week {week}', { week: place.week }),
    // The same routine may be on two days of the week.
    day && weekdayOf(check.subject.kind, day),
    check.subject.kind !== 'routine' && day && planText(day.name),
    place.exerciseId !== null && check.exercise_names[place.exerciseId],
  ].filter(Boolean);
  return parts.length === 0 ? null : parts.join(' · ');
}

const query = (entries: Record<string, string | number | null>): string => {
  const params = new URLSearchParams();
  for (const [key, value] of Object.entries(entries))
    if (value !== null) params.set(key, String(value));
  return params.size === 0 ? '' : `?${params.toString()}`;
};

/** The page of a place of a saved plan: its editor, or where the plan is only read. */
export function pathOfPlace(place: Place, check: PlanCheck, isRead: boolean): string {
  const { kind, id } = check.subject;
  const { week, dayId, slotId } = place;
  if (kind === 'program' && id !== null) {
    if (isRead) return programPlanPath(id, week ?? undefined, dayId ?? undefined);
    return `/workouts/programs/${encodeURIComponent(id)}${query({ week, day: dayId, slot: slotId })}`;
  }
  const day = check.weeks[0]?.days.find((each) => each.day_id === dayId);
  const routineId = kind === 'routine' ? id : (day?.routine_id ?? null);
  // What the whole week lacks is put right where its routines are picked.
  if (routineId === null) return '/workouts/plan';
  if (isRead) return routinePlanPath(routineId);
  return `/workouts/routines/${encodeURIComponent(routineId)}${query({ slot: slotId })}`;
}

/** Where the full check of a saved plan is. */
export function checkPath({ kind, id }: PlanCheck['subject']): string {
  if (kind === 'week' || id === null) return '/workouts/plan/check';
  return `/workouts/${kind}s/${encodeURIComponent(id)}/check`;
}
