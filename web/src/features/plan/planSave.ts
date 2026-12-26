import type { PlannedSession } from '../../api/types';
import { ApiProblem } from '../../api/client';
import { addDays, startOfWeek } from '../../lib/format';
import {
  documentOf,
  kindOf,
  onlyMoved,
  type BuiltSession,
  type PlanContext,
  type PlanForm,
} from './planItem';

/** What saving needs of the API client. */
export interface PlanApi {
  get<T>(path: string, query?: Record<string, string>): Promise<T>;
  put<T>(path: string, body: unknown): Promise<T>;
  delete(path: string): Promise<unknown>;
}

export interface PlanSave {
  form: PlanForm;
  /** The form as it opened. */
  before: PlanForm;
  existing: PlannedSession | null;
  /** The session built from blocks; null for one that is not. */
  built: BuiltSession | null;
  /** Whether its blocks are other than the item had. */
  rebuilt: boolean;
  context: PlanContext;
  /** The items of the day it goes to. */
  sameDay: readonly PlannedSession[];
  today: string;
  newId: () => string;
}

const itemPath = (id: string) => `/v1/planned-sessions/${encodeURIComponent(id)}`;

/** After what the day has, as the app adds it. */
const nextOrder = (sameDay: readonly PlannedSession[], id: string | undefined): number =>
  Math.max(-1, ...sameDay.filter((s) => s.id !== id).map((s) => s.sort_order)) + 1;

/**
 * What the item takes the place of: a rest day the lifter keeps takes the day from what the
 * planner put there, anything else takes it from the planner's rest day. Only this week from today
 * on, where the app has a plan of its own.
 */
export function displaced({
  form,
  existing,
  sameDay,
  today,
}: Pick<PlanSave, 'form' | 'existing' | 'sameDay' | 'today'>): PlannedSession[] {
  const planned = form.day >= today && startOfWeek(form.day) === startOfWeek(today);
  if (!planned) return [];
  return sameDay.filter(
    (item) =>
      item.id !== existing?.id &&
      !item.document.fixed &&
      (form.pick === 'rest' || item.kind === 'rest'),
  );
}

/** Whether an item has a row of its own; a week of a series has one only once it was changed. */
async function isStored(api: PlanApi, id: string): Promise<boolean> {
  try {
    await api.get(itemPath(id));
    return true;
  } catch (error) {
    if (error instanceof ApiProblem && error.status === 404) return false;
    throw error;
  }
}

type Body = Pick<PlannedSession, 'day' | 'kind' | 'sort_order' | 'document'>;

/** Changes every week of a series: its template, on its own day and repeat. */
async function saveSeries(api: PlanApi, seriesId: string, body: Body): Promise<void> {
  const template = await api.get<PlannedSession>(itemPath(seriesId));
  const activity = { ...body.document.activity!, repeat: template.document.activity?.repeat };
  for (const key of ['done', 'skipped', 'proposals'] as const) delete activity[key];
  const document = { ...body.document, activity };
  delete document.seriesId;
  delete document.workoutId;
  await api.put(itemPath(seriesId), {
    day: template.day,
    kind: body.kind,
    sort_order: template.sort_order,
    document,
  });
}

/** What is stored of the item; one only moved to another day stays as it is. */
function bodyOf(input: PlanSave, id: string): Body {
  const { form, before, existing, context, sameDay, built } = input;
  const place = {
    day: form.day,
    sort_order: existing?.day === form.day ? existing.sort_order : nextOrder(sameDay, id),
  };
  if (existing && !form.weekly && !input.rebuilt && onlyMoved(form, before))
    return { ...place, kind: existing.kind, document: existing.document };
  const document = documentOf(form, context, { existing: existing?.document, built });
  if (!existing && form.weekly && document.activity)
    document.activity = { ...document.activity, repeat: { every: 'week' } };
  return { ...place, kind: kindOf(form), document };
}

/** Saves an item of the plan, new or changed, with everything that goes with it. */
export async function savePlanItem(api: PlanApi, input: PlanSave): Promise<void> {
  const { form, existing } = input;
  const id = existing?.id ?? input.newId();
  const body = bodyOf(input, id);
  const seriesId = existing?.document.seriesId;
  if (seriesId && form.weekly) {
    await saveSeries(api, seriesId, body);
    if (await isStored(api, id)) await api.put(itemPath(id), body);
    return;
  }
  for (const item of displaced(input)) await api.delete(itemPath(item.id));
  await api.put(itemPath(id), body);
}

/** What of an item is written back when it is marked. */
export type MarkedItem = Pick<PlannedSession, 'id' | 'day' | 'kind' | 'sort_order' | 'document'>;

/** Marks an item as done or skipped (or neither), the lifter's word on the day. */
export function markPlanItem(
  api: PlanApi,
  item: MarkedItem,
  mark: { done?: boolean; skipped?: boolean },
): Promise<unknown> {
  const activity = { ...item.document.activity! };
  delete activity.done;
  delete activity.skipped;
  return api.put(itemPath(item.id), {
    day: item.day,
    kind: item.kind,
    sort_order: item.sort_order,
    document: { ...item.document, activity: { ...activity, ...mark } },
  });
}

/**
 * Takes an item off the plan. A week of a series is skipped and the series kept; with `following`
 * the series ends before that week.
 */
export async function removePlanItem(
  api: PlanApi,
  item: MarkedItem,
  following: boolean,
): Promise<void> {
  const { seriesId, activity } = item.document;
  if (!seriesId || !activity) {
    await api.delete(itemPath(item.id));
    return;
  }
  if (!following) {
    await markPlanItem(api, item, { skipped: true });
    return;
  }
  await endSeries(api, seriesId, item.day);
}

/** The most days one read of the plan covers. */
const READ_DAYS = 62;

/** Ends a series before `day`: its later weeks go, those changed on their own too. */
async function endSeries(api: PlanApi, seriesId: string, day: string): Promise<void> {
  const template = await api.get<PlannedSession>(itemPath(seriesId));
  if (template.day >= day) await api.delete(itemPath(seriesId));
  else {
    const until = addDays(day, -1);
    const activity = { ...template.document.activity!, repeat: { every: 'week' as const, until } };
    await api.put(itemPath(seriesId), {
      day: template.day,
      kind: template.kind,
      sort_order: template.sort_order,
      document: { ...template.document, activity },
    });
  }
  // What is still listed of the series has a row of its own.
  const range = { from: day, to: addDays(day, READ_DAYS - 1) };
  const { sessions } = await api.get<{ sessions: PlannedSession[] }>('/v1/planned-sessions', range);
  for (const item of sessions)
    if (item.document.seriesId === seriesId) await api.delete(itemPath(item.id));
}
