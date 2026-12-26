/** Where a program is read week by week, or one day of it on its own. */
export function programPlanPath(programId: string, week?: number, dayId?: string): string {
  const query = new URLSearchParams();
  if (week !== undefined) query.set('week', String(week));
  if (dayId !== undefined) query.set('day', dayId);
  const asked = query.size > 0 ? `?${query.toString()}` : '';
  return `/workouts/programs/${encodeURIComponent(programId)}/plan${asked}`;
}

/** Where the lifter sees what a newer version of their program changes. */
export const programUpdatePath = (programId: string): string =>
  `/workouts/programs/${encodeURIComponent(programId)}/update`;

/** Where a routine is read. */
export const routinePlanPath = (routineId: string): string =>
  `/workouts/routines/${encodeURIComponent(routineId)}/plan`;
