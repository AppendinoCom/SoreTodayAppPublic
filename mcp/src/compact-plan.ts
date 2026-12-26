import { withoutEmpty } from './compact.js';

/**
 * Plans, trimmed for a language model: a set is a line of text, a program one week at a time.
 */

type JsonRecord = Record<string, unknown>;

const isRecord = (value: unknown): value is JsonRecord =>
  typeof value === 'object' && value !== null && !Array.isArray(value);
const records = (value: unknown): JsonRecord[] =>
  Array.isArray(value) ? value.filter(isRecord) : [];

/** A planned set in a line: `3 x 8-10, 75%, RIR 2, rest 120 s`. */
export function setLine(set: JsonRecord): string {
  const { type, x, reps, percent, rir, rest, holdSeconds, seconds, meters } = set;
  const known = (value: unknown, text: string) =>
    value === undefined || value === null || value === '' ? [] : [text];
  const sets = typeof x === 'number' ? x : 1;
  const count = type === undefined || sets > 1 ? `${sets} x ` : '';
  return [
    ...known(type, String(type)),
    ...(reps === undefined && sets === 1 ? [] : [`${count}${String(reps ?? '')}`.trim()]),
    ...known(percent, `${String(percent)}%`),
    ...known(rir, `RIR ${String(rir)}`),
    ...known(holdSeconds, `hold ${String(holdSeconds)} s`),
    ...known(seconds, `${String(seconds)} s`),
    ...known(meters, `${String(meters)} m`),
    ...['weightChange', 'rom', 'technique'].flatMap((key) => known(set[key], String(set[key]))),
    ...(typeof rest === 'number' && rest > 0 ? [`rest ${rest} s`] : []),
  ].join(', ');
}

export interface ApiCatalogPlan {
  id: string;
  type: string;
  name: string;
  summary: string;
  weeks: number;
  cycle_days: number | null;
  days_per_week: { fewest: number; most: number } | null;
  levels: string[];
  audience: string;
  goals: string[];
  equipment: string[];
  is_owned: boolean;
  owned_program_id: string | null;
}

interface ApiPlanWeek {
  number: number;
  label: string | null;
  note: string | null;
  kind: string;
}

export interface ApiCatalogPlanDetail extends ApiCatalogPlan {
  description: string | null;
  techniques: { id: string; name: string; description: string | null }[];
  week_list: ApiPlanWeek[];
  week: ApiPlanWeek & { days: { id: string; name: string; note?: string; slots: JsonRecord[] }[] };
  exercises: { id: string; name: string }[];
}

/** A ready-made plan as a line of a list. */
export function catalogPlanSummary(plan: ApiCatalogPlan) {
  const { fewest, most } = plan.days_per_week ?? { fewest: 0, most: 0 };
  return withoutEmpty({
    id: plan.id,
    name: plan.name,
    type: plan.type,
    weeks: plan.weeks || null,
    week_takes_days: plan.cycle_days,
    days_per_week: most === 0 ? null : fewest === most ? `${most}` : `${fewest}-${most}`,
    levels: plan.levels,
    audience: plan.audience === 'all' ? null : plan.audience,
    owned: plan.is_owned || null,
    owned_program_id: plan.owned_program_id,
  });
}

function weekLine({ number, label, kind }: ApiPlanWeek): string {
  const isTold = kind === 'normal' || label?.toLowerCase().includes(kind);
  return [`${number}`, ...(label === null ? [] : [label]), ...(isTold ? [] : [kind])].join(' · ');
}

/** One week of a ready-made plan; `isFirstLook` also tells what the plan is and how it works. */
export function catalogPlanDetail(plan: ApiCatalogPlanDetail, isFirstLook: boolean) {
  const names = new Map(plan.exercises.map(({ id, name }) => [id, name]));
  const nameOf = (id: unknown) => (typeof id === 'string' ? (names.get(id) ?? id) : null);
  const slotOf = (slot: JsonRecord) =>
    withoutEmpty({
      exercise: nameOf(slot['exercise']),
      warmup_sets: records(slot['warmups']).length || null,
      sets: [...records(slot['sets']), ...records(slot['extensions'])].map(setLine),
      percent_of: nameOf(slot['percentOf']),
      superset: slot['superset'] ?? null,
      technique: slot['technique'] ?? null,
      note: slot['note'] ?? null,
    });
  const used = JSON.stringify(plan.week.days);
  return withoutEmpty({
    ...catalogPlanSummary(plan),
    ...(isFirstLook && {
      summary: plan.summary,
      description: plan.description,
      goals: plan.goals,
      equipment: plan.equipment,
      week_list: plan.weeks === 0 ? [] : plan.week_list.map(weekLine),
    }),
    techniques: plan.techniques
      .filter(({ id }) => used.includes(JSON.stringify(id)))
      .map(({ id, name, description }) => withoutEmpty({ id, name, description })),
    week: plan.weeks === 0 ? null : plan.week.number,
    week_note: plan.week.note,
    days: plan.week.days.map((day) =>
      withoutEmpty({
        id: day.id,
        name: day.name,
        note: day.note ?? null,
        rest: day.slots.length === 0 || null,
        slots: day.slots.map(slotOf),
      }),
    ),
  });
}

/** A program's document with what one week uses of it: its slots and its own patches. */
export function documentOfWeek(document: JsonRecord, week: number): JsonRecord {
  const isInWeek = ({ weeks }: JsonRecord) => !Array.isArray(weeks) || weeks.includes(week);
  const own = records(document['weeks'])[week - 1];
  return {
    ...document,
    days: records(document['days']).map((day) => ({
      ...day,
      slots: records(day['slots']).filter(isInWeek),
    })),
    weeks: own === undefined ? [] : [own],
  };
}
