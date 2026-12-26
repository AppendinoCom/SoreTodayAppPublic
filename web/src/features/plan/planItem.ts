import type { PlannedSession, PlannedSessionDocument, Routine } from '../../api/types';
import type { CardioActivity, CardioCatalogue, CardioRequest } from '../../cardio/types';
import { parseDistance } from '../../cardio/amounts';
import { plannedActivityOf } from '../../cardio/plannedActivity';

/** An item of the weekly plan as the form has it, and the document the app reads. */

/** What can be planned besides a cardio activity of the catalogue. */
export const OTHER_PICKS = ['strength', 'sport', 'hardDay', 'rest'] as const;
export type OtherChoice = (typeof OTHER_PICKS)[number];
/** A cardio activity by its catalogue id, or one of {@link OTHER_PICKS}. */
export type Choice = CardioActivity['id'] | OtherChoice;
export type Effort = 'easy' | 'moderate' | 'hard';
export type Importance = 'routine' | 'key' | 'race';

/** Lifting without a routine, made on the day, or left as the plan has it. */
export const FREE = '';
export const SMART = '@smart';
export const AS_PLANNED = '@planned';

export interface PlanForm {
  pick: Choice;
  day: string;
  /** New: it repeats every week. A week of a series: the change is for every week. */
  weekly: boolean;
  minutes: string;
  distance: string;
  name: string;
  effort: Effort;
  importance: Importance;
  /** The workout of lifting: a routine's id, {@link FREE}, {@link SMART} or {@link AS_PLANNED}. */
  workout: string;
  /** The session is made of blocks; its length is then theirs. */
  built: boolean;
}

type Document = PlannedSessionDocument;
type Activity = NonNullable<Document['activity']>;
type PlannedCardio = NonNullable<Document['cardio']>;

export const blankForm = (day: string): PlanForm => ({
  pick: 'run',
  day,
  weekly: false,
  minutes: '',
  distance: '',
  name: '',
  effort: 'moderate',
  importance: 'routine',
  workout: FREE,
  built: false,
});

export const isCardioPick = (pick: Choice): boolean =>
  !(OTHER_PICKS as readonly string[]).includes(pick);

/** A session built from blocks, as an item of the plan keeps it. */
export interface BuiltSession {
  type?: PlannedCardio['type'];
  /** Its parts one by one, in the shape of a slot's planned sets. */
  segments: NonNullable<PlannedCardio['segments']>;
  minutes?: number;
}

/** The blocks an item was built from; null when it was not. */
export function builtOf({ cardio, minutes }: Document): BuiltSession | null {
  const { type, segments } = cardio ?? {};
  if (!segments?.length) return null;
  return { ...(type && { type }), segments, ...(minutes && { minutes }) };
}

function pickOf(session: PlannedSession, catalogue: CardioCatalogue): Choice {
  if (session.kind !== 'cardio') return session.kind;
  const type = session.document.activity?.type;
  const activity = plannedActivityOf(session.document, catalogue);
  if (activity) return activity.id;
  return type === 'hardDay' ? 'hardDay' : 'sport';
}

function workoutOf({ strength }: Document): string {
  if (!strength) return FREE;
  if (strength.source === 'program') return AS_PLANNED;
  return strength.routineId ?? (strength.source === 'smart' ? SMART : FREE);
}

const textOf = (value: number | undefined): string => (value ? String(value) : '');

/** The form of an item, its distance in the lifter's unit. */
export function formOf(session: PlannedSession, context: PlanContext): PlanForm {
  const { catalogue, fromKm } = context;
  const { document, day, kind } = session;
  const { activity, minutes, title } = document;
  const { distanceKm, effort, importance } = activity ?? {};
  return {
    ...blankForm(day),
    pick: pickOf(session, catalogue),
    minutes: textOf(minutes),
    distance: textOf(distanceKm && fromKm(distanceKm)),
    name: title ?? '',
    effort: effort ?? (kind === 'cardio' ? 'easy' : 'moderate'),
    importance: importance ?? 'routine',
    workout: workoutOf(document),
    built: builtOf(document) !== null,
  };
}

/** What a form needs to be read and written. */
export interface PlanContext {
  catalogue: CardioCatalogue;
  routines: readonly Routine[];
  /** Kilometres in the lifter's unit and back. */
  fromKm: (km: number) => number;
  toKm: (distance: number) => number;
}

const minutesOf = (text: string): number | null => {
  const minutes = Math.round(Number(text.trim().replace(',', '.')));
  return text.trim() !== '' && minutes > 0 && minutes <= 1440 ? minutes : null;
};

/** Whether the item is a session built from blocks. */
export const isBuilt = (form: PlanForm): boolean => form.built && isCardioPick(form.pick);

/** The activity a form means, as the app writes it: nothing that goes without saying. */
export function plannedActivity(form: PlanForm, { catalogue, toKm }: PlanContext): Activity {
  const picked = catalogue.activities.find(({ id }) => id === form.pick);
  if (form.pick === 'rest') return { type: 'rest', effort: 'easy' };
  const rest = {
    effort: form.effort,
    ...(form.importance !== 'routine' && { importance: form.importance }),
  };
  if (!picked) return { type: form.pick as OtherChoice, ...rest };
  const distance = picked.has_distance ? parseDistance(form.distance) : null;
  return {
    type: picked.planned_as.type as Activity['type'],
    ...(picked.planned_as.modality && { modality: picked.planned_as.modality }),
    ...(distance !== null && { distanceKm: toKm(distance) }),
    ...rest,
  };
}

/** The session the phone starts a planned cardio activity as; null when it is not cardio. */
export function sessionRequestOf(form: PlanForm, context: PlanContext): CardioRequest | null {
  if (!isCardioPick(form.pick) && form.pick !== 'sport') return null;
  const minutes = minutesOf(form.minutes);
  return {
    activity: plannedActivity(form, context),
    ...(minutes !== null && { minutes }),
  };
}

function strengthOf(form: PlanForm, existing: Document | undefined): Pick<Document, 'strength'> {
  if (form.pick !== 'strength' || form.workout === FREE) return {};
  if (form.workout === SMART) return { strength: { source: 'smart' } };
  if (form.workout !== AS_PLANNED && form.workout !== existing?.strength?.routineId)
    return { strength: { source: 'routine', routineId: form.workout } };
  return { ...(existing?.strength && { strength: existing.strength }) };
}

/** What of an item says how it went or belongs to the app stays when its plan changes. */
function kept(existing: Document | undefined): { document: Document; activity: Partial<Activity> } {
  const { workoutId, seriesId, activity } = existing ?? {};
  const { proposals, done, skipped } = activity ?? {};
  return {
    document: { ...(workoutId && { workoutId }), ...(seriesId && { seriesId }) },
    activity: {
      ...(proposals && { proposals }),
      ...(done && { done }),
      ...(skipped && { skipped }),
    },
  };
}

/** The name kept with an item: its routine's or program day's, or that of a sport. */
function titleOf(
  form: PlanForm,
  { routines }: PlanContext,
  strength: Document['strength'],
  existing: Document | undefined,
): string {
  const routine = routines.find(({ id }) => id === strength?.routineId);
  if (routine) return routine.name;
  if (form.pick === 'strength') return form.workout === AS_PLANNED ? (existing?.title ?? '') : '';
  return form.pick === 'sport' || form.pick === 'hardDay' ? form.name.trim() : '';
}

interface DocumentExtras {
  existing?: Document | undefined;
  /** The session built from blocks. */
  built?: BuiltSession | null;
}

/**
 * The document of an item, in the shape the app writes (`PlannedSession.ofActivity`): the lifter's
 * own, so the planner never moves it. Blocks go along as `cardio.segments`; the rest of the
 * session is filled in by the API.
 */
export function documentOf(
  form: PlanForm,
  context: PlanContext,
  { existing, built = null }: DocumentExtras = {},
): Document {
  const { strength } = strengthOf(form, existing);
  const title = titleOf(form, context, strength, existing);
  const length = form.pick === 'rest' ? null : (built?.minutes ?? minutesOf(form.minutes));
  const stays = kept(existing);
  return {
    ...(title && { title }),
    ...(length !== null && { minutes: length }),
    reason: 'yourPlan',
    ...(strength && { strength }),
    ...(built && { cardio: { ...(built.type && { type: built.type }), segments: built.segments } }),
    ...stays.document,
    fixed: true,
    activity: { ...plannedActivity(form, context), ...stays.activity },
  };
}

/** The kind an item is stored under. */
export const kindOf = ({ pick }: PlanForm): PlannedSession['kind'] =>
  pick === 'strength' || pick === 'rest' ? pick : 'cardio';

/** Whether only the day of an item changed: its document then stays as it is. */
export const onlyMoved = (form: PlanForm, before: PlanForm): boolean =>
  JSON.stringify({ ...form, day: '' }) === JSON.stringify({ ...before, day: '' });
