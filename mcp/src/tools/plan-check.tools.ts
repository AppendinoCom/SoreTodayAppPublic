import { z } from 'zod';
import { withoutEmpty } from '../compact.js';
import { tool } from './tool.js';

/** The plan check: how a plan measures up against the lifter's goal. */

interface ApiFinding {
  name: string;
  status: string;
  is_guideline: boolean;
  title: string;
  text: string;
  fix: string | null;
  weeks: string | null;
  day_id: string | null;
  causes: { slot_id: string; exercise_id: string; sets: number }[];
}

interface ApiWeek {
  week_number: number;
  muscles: { muscle: string; sets: number; min: number | null; max: number | null }[];
  days: { name: string; sets: number; minutes: number }[];
  movements: { name: string; sets: number }[];
  reps: Record<string, number>;
}

interface ApiCheck {
  subject: { kind: string; id: string | null; name: string | null };
  checked_for: Record<string, unknown>;
  is_empty: boolean;
  counts: Record<string, number>;
  findings: ApiFinding[];
  on_target: { name: string }[];
  shown_week: number;
  weeks: ApiWeek[];
  exercise_names: Record<string, string>;
}

/** The most that feed a finding; the rest say little. */
const FED_BY = 5;

const findingOf = (finding: ApiFinding, names: Record<string, string>) =>
  withoutEmpty({
    check: finding.name,
    status: finding.status,
    guideline: finding.is_guideline ? true : undefined,
    title: finding.title,
    why: finding.text,
    fix: finding.fix,
    weeks: finding.weeks,
    fed_by: finding.causes
      .slice(0, FED_BY)
      .map(({ exercise_id, sets }) => `${names[exercise_id] ?? exercise_id}: ${sets}`),
  });

const weekOf = (week: ApiWeek) => ({
  week: week.week_number,
  sets_per_muscle: Object.fromEntries(
    week.muscles.map(({ muscle, sets, min, max }) => [
      muscle,
      min === null || max === null ? `${sets}` : `${sets} (for the goal ${min}–${max})`,
    ]),
  ),
  days: week.days.map(({ name, sets, minutes }) => `${name}: ${sets} sets, ${minutes} min`),
  movements: Object.fromEntries(week.movements.map(({ name, sets }) => [name, sets])),
  reps: week.reps,
});

function compactCheck(check: ApiCheck): Record<string, unknown> {
  const shown = check.weeks.find((week) => week.week_number === check.shown_week);
  return withoutEmpty({
    plan: check.subject,
    checked_for: check.checked_for,
    empty: check.is_empty ? 'No exercise in it yet, so there is nothing to check.' : undefined,
    counts: check.is_empty ? undefined : check.counts,
    findings: check.findings.map((finding) => findingOf(finding, check.exercise_names)),
    on_target: check.on_target.map(({ name }) => name),
    typical_week: check.is_empty || shown === undefined ? undefined : weekOf(shown),
  });
}

const id = z.string().min(1);

export const checkPlan = tool({
  name: 'check_plan',
  title: 'Check a plan',
  description:
    "How a plan measures up against the lifter's goal and experience (get_training_profile), as the app's plan check says it: what to look at, worst first, with why and what would help, the checks on target, and the sets per muscle, days, movements and reps of a typical week. Give one of program_id, routine_id (only what a single session can say) or week_plan; with none, the program the lifter follows, else their week of routines. A guideline is no grade: research sets no firm standard for it.",
  access: 'read',
  input: z.object({
    program_id: id.optional(),
    routine_id: id.optional(),
    week_plan: z
      .boolean()
      .optional()
      .describe('The week of routines, whatever program they follow'),
  }),
  async run({ api }, { program_id, routine_id, week_plan }) {
    const of = (path: string) => api.get<ApiCheck>(path).then(compactCheck);
    if (program_id !== undefined) return of(`v1/programs/${encodeURIComponent(program_id)}/check`);
    if (routine_id !== undefined) return of(`v1/routines/${encodeURIComponent(routine_id)}/check`);
    if (week_plan === true) return of('v1/routine-week/check');
    const { check } = await api.get<{ check: ApiCheck | null }>('v1/plan-check');
    return check === null
      ? { plan: null, note: 'The lifter follows no program and has no week of routines.' }
      : compactCheck(check);
  },
});

export const planCheckTools = [checkPlan];
