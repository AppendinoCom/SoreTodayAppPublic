import { z } from 'zod';
import { ApiCallError, type ApiClient } from '../api-client.js';
import { plannedSession, type ApiPlannedSession } from '../compact.js';
import { cardioTarget } from './cardio-target.js';
import { tool } from './tool.js';

const id = z.string().min(1).max(200);
const day = z.iso.date();
const kind = z
  .enum(['strength', 'cardio', 'rest'])
  .describe('strength or cardio session, or rest: an explicit rest day');

const KINDS_NOTE =
  'Each item is a strength session (a program day, a routine or a smart pick), a cardio session (type, modality, heart-rate zone) or a rest item, which marks an explicit rest day. A day without items is simply unplanned. Several items of one day stand in their order (0 first).';

const path = (sessionId: string) => `v1/planned-sessions/${encodeURIComponent(sessionId)}`;

export const getWeekPlan = tool({
  name: 'get_week_plan',
  title: 'Get the weekly plan',
  description: `The weekly plan by day: the week (Monday to Sunday) of \`day\` (today by default), or the days from \`from\` to \`to\` (at most 62). ${KINDS_NOTE} \`reason\` is a code saying why it is planned (programNext, zone2Base, restAfterHard, …); \`workout_id\` is the workout started from it. An activity's \`importance\` is routine, key (the 48 hours before it stay free of heavy work for what it loads) or race (also lighter lifting in the two weeks before); one that repeats weekly shows each week with the id \`<series_id>@<day>\`.`,
  access: 'read',
  input: z.object({
    day: day.optional().describe('YYYY-MM-DD, a day of the week to show; today by default'),
    from: day.optional().describe('YYYY-MM-DD; give it with to'),
    to: day.optional().describe('YYYY-MM-DD; give it with from'),
  }),
  async run({ api, today }, { day: inWeek, from, to }) {
    const query =
      from !== undefined || to !== undefined ? { from, to } : { day: inWeek ?? today() };
    const { sessions } = await api.get<{ sessions: ApiPlannedSession[] }>(
      'v1/planned-sessions',
      query,
    );
    return { sessions: sessions.map(plannedSession) };
  },
});

const strength = z
  .looseObject({
    source: z.enum(['program', 'routine', 'smart']).optional(),
    programId: z.string().max(200).optional(),
    weekNumber: z.number().int().optional(),
    dayId: z.string().max(200).optional(),
    routineId: z.string().max(200).optional(),
    focus: z.enum(['fullBody', 'upper', 'lower', 'push', 'pull', 'legs']).optional(),
    easyWeek: z.enum(['intro', 'deload']).optional(),
    legHeavy: z.boolean().optional(),
  })
  .describe(
    'What the strength session trains: a program day (programId, weekNumber, dayId), a routine (routineId) or a smart pick (focus)',
  );

const cardio = z
  .looseObject({
    type: z
      .enum(['easy', 'long', 'tempo', 'intervals', 'hills', 'hiit', 'recoveryWalk', 'runWalk'])
      .optional(),
    modality: z.string().max(100).optional().describe('e.g. run, bike, row'),
    zone: z.number().int().min(1).max(5).optional().describe('Heart-rate zone 1 to 5'),
    afterLifting: z
      .boolean()
      .optional()
      .describe('A block right after the lifting of its day, not a session of its own'),
    segments: z
      .array(
        z.looseObject({
          seconds: z.number().int().min(1).optional(),
          meters: z.number().positive().optional(),
          cardio: cardioTarget,
        }),
      )
      .min(1)
      .optional()
      .describe(
        'Only for a session built part by part: every part in order, warm-ups first, each with its seconds or meters; repeats are written out. Left out, the app lays the session out from the type and the minutes',
      ),
  })
  .describe(
    'The cardio session: type, modality, heart-rate zone, whether it follows the lifting, and its parts when it is built from them',
  );

const sessionInput = z.object({
  session_id: id.optional().describe('Id of the item to change; a new item when left out'),
  day: day.optional().describe('YYYY-MM-DD; needed for a new item'),
  kind: kind.optional().describe('strength, cardio or rest; needed for a new item'),
  sort_order: z.number().int().min(0).optional().describe('Place within the day, 0 first'),
  title: z.string().max(500).optional().describe('Name of the routine or program day'),
  minutes: z.number().int().min(0).max(1440).optional(),
  reason: z.string().max(60).optional().describe('A reason code, e.g. added'),
  strength: strength.optional(),
  cardio: cardio.optional(),
  workout_id: id.optional().describe('The workout started from it'),
});

type SessionInput = z.output<typeof sessionInput>;

async function existing(api: ApiClient, sessionId: string): Promise<ApiPlannedSession | null> {
  try {
    return await api.get<ApiPlannedSession>(path(sessionId));
  } catch (error) {
    if (error instanceof ApiCallError && error.status === 404) return null;
    throw error;
  }
}

/** A document without the parts of its cardio when they no longer add up to its minutes. */
function withoutParts(document: ApiPlannedSession['document'], minutes: number) {
  const { cardio } = document;
  if (cardio === undefined || document.minutes === minutes) return document;
  const rest: Record<string, unknown> = { ...cardio };
  delete rest['segments'];
  return { ...document, cardio: rest };
}

/** The item to store: the given fields over the stored ones; another kind starts its details anew. */
function merged(input: SessionInput, stored: ApiPlannedSession | null) {
  const dayOf = input.day ?? stored?.day;
  const kindOf = input.kind ?? stored?.kind;
  if (dayOf === undefined || kindOf === undefined)
    throw new Error('A new planned session needs a day and a kind');
  const details = Object.fromEntries(
    Object.entries({
      title: input.title,
      minutes: input.minutes,
      reason: input.reason,
      strength: input.strength,
      cardio: input.cardio,
      workoutId: input.workout_id,
    }).filter(([, value]) => value !== undefined),
  );
  const same = stored !== null && stored.kind === kindOf ? stored.document : {};
  const kept = input.minutes === undefined ? same : withoutParts(same, input.minutes);
  return {
    day: dayOf,
    kind: kindOf,
    sort_order: input.sort_order ?? stored?.sort_order ?? 0,
    document: { ...kept, ...details },
  };
}

export const planSession = tool({
  name: 'plan_session',
  title: 'Plan a session or a rest day',
  description: `Puts an item on the weekly plan, or changes one (session_id from get_week_plan): only the fields given change. ${KINDS_NOTE} Use kind rest to mark a day as an explicit rest day.`,
  access: 'write',
  input: sessionInput,
  async run({ api }, input) {
    const sessionId = input.session_id ?? crypto.randomUUID();
    const stored = input.session_id === undefined ? null : await existing(api, sessionId);
    const body = merged(input, stored);
    return plannedSession(await api.send<ApiPlannedSession>('PUT', path(sessionId), body));
  },
});

export const removePlannedSession = tool({
  name: 'remove_planned_session',
  title: 'Remove a planned session',
  description:
    'Takes an item (a strength or cardio session, or a rest day) off the weekly plan. Workouts already trained stay.',
  access: 'delete',
  input: z.object({ session_id: id }),
  async run({ api }, { session_id }) {
    await api.send('DELETE', path(session_id));
    return { removed: session_id };
  },
});

const activityInput = z.object({
  session_id: id.optional().describe('Id of the activity to change; a new one when left out'),
  day: day.describe('YYYY-MM-DD, the day of the activity'),
  type: z
    .enum(['run', 'ride', 'swim', 'hike', 'sport', 'strength', 'hardDay', 'rest'])
    .describe(
      'run, ride, swim, hike, sport, strength (a session of their own), hardDay (any other hard day) or rest',
    ),
  modality: z
    .string()
    .max(100)
    .optional()
    .describe(
      'The cardio machine or way when more exact than the type: treadmill (run), bike, air-bike or cycle (ride), walk (hike), rowing, elliptical, stairs, ski-erg or jump-rope (sport)',
    ),
  distance_km: z.number().min(0).max(1000).optional().describe('How far, in km'),
  minutes: z.number().int().min(0).max(1440).optional().describe('How long'),
  effort: z.enum(['easy', 'moderate', 'hard']).optional().describe('moderate by default'),
  name: z.string().max(200).optional().describe('Name of a sport, e.g. Football'),
  done: z.boolean().optional().describe('The lifter did it'),
  skipped: z.boolean().optional().describe('The lifter will not do it'),
  importance: z
    .enum(['routine', 'key', 'race'])
    .optional()
    .describe(
      'routine by default; key keeps the 48 hours before it free of heavy work for what it loads; race also makes the lifting of the two weeks before it lighter',
    ),
  repeat_weekly: z
    .boolean()
    .optional()
    .describe(
      "A new activity that repeats every week on its weekday, e.g. every Wednesday. To change or skip one week, pass that week's session_id (`<series_id>@<day>`)",
    ),
});

const ACTIVITY_KINDS: Record<string, 'strength' | 'cardio' | 'rest'> = {
  strength: 'strength',
  rest: 'rest',
};

/** The series an id `<series>@<YYYY-MM-DD>` is one week of. */
function seriesOf(sessionId: string): string | undefined {
  const at = sessionId.lastIndexOf('@');
  return at > 0 ? sessionId.slice(0, at) : undefined;
}

const withoutUndefined = (entries: Record<string, unknown>) =>
  Object.fromEntries(Object.entries(entries).filter(([, value]) => value !== undefined));

/** The activity document of `input`, keeping what `base` had that the input does not set. */
function activityOf(
  input: z.output<typeof activityInput>,
  base: ApiPlannedSession | null,
  seriesId: string | undefined,
) {
  const kept = (base?.document.activity ?? {}) as Record<string, unknown>;
  const weekly = input.repeat_weekly === true && seriesId === undefined;
  return withoutUndefined({
    type: input.type,
    modality: input.modality ?? (input.type === kept['type'] ? kept['modality'] : undefined),
    distanceKm: input.distance_km,
    effort: input.effort ?? 'moderate',
    importance: input.importance ?? kept['importance'],
    repeat: weekly ? { every: 'week' } : undefined,
    proposals: kept['proposals'],
    done: input.done,
    skipped: input.skipped,
  });
}

/** The built session of an activity whose way, distance and length stay as they were. */
function builtCardio(
  input: z.output<typeof activityInput>,
  activity: Record<string, unknown>,
  base: ApiPlannedSession | null,
) {
  const { cardio, minutes, activity: before } = base?.document ?? {};
  const kept = (before ?? {}) as Record<string, unknown>;
  const same =
    activity['type'] === kept['type'] &&
    activity['modality'] === kept['modality'] &&
    (input.minutes === undefined || input.minutes === minutes);
  return same && cardio !== undefined && 'segments' in cardio ? cardio : undefined;
}

export const planActivity = tool({
  name: 'plan_activity',
  title: 'Plan an activity of the lifter',
  description:
    "Puts an activity the lifter plans themselves on the weekly plan, e.g. a 10 km run tomorrow, a football match every Wednesday, a key ride, a race or a rest day, or changes one (session_id from get_week_plan). Such items are fixed: the app's planner plans the week around them and never moves them, and the Smart workout of the days before spares what they will need (legs before a long run). A key one or a race may make the app propose a change to a program day, which the lifter accepts or declines in the app; nothing moves by itself. A workout logged or imported that matches replaces its estimate.",
  access: 'write',
  input: activityInput,
  async run({ api }, input) {
    const sessionId = input.session_id ?? crypto.randomUUID();
    const stored = input.session_id === undefined ? null : await existing(api, sessionId);
    const seriesId = seriesOf(sessionId);
    // A week of a series not changed before starts from its series.
    const base = stored ?? (seriesId === undefined ? null : await existing(api, seriesId));
    const activity = activityOf(input, base, seriesId);
    const details = withoutUndefined({
      minutes: input.minutes ?? base?.document.minutes,
      title: input.name ?? base?.document.title,
      cardio: builtCardio(input, activity, base),
      seriesId,
    });
    const body = {
      day: input.day,
      kind: ACTIVITY_KINDS[input.type] ?? 'cardio',
      sort_order: stored?.sort_order ?? 0,
      document: { ...details, reason: 'yourPlan', fixed: true, activity },
    };
    return plannedSession(await api.send<ApiPlannedSession>('PUT', path(sessionId), body));
  },
});

export const weekPlanTools = [getWeekPlan, planSession, planActivity, removePlannedSession];
