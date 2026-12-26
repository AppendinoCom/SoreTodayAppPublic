import type { JsonValue } from '../../../api/types';
import { fromMeters, toMeters } from '../../../cardio/amounts';
import { TEMPLATE_LABEL } from '../../../cardio/labels';
import type {
  ActivityId,
  CardioActivity,
  CardioRequest,
  CardioSession,
  CardioTemplate,
} from '../../../cardio/types';
import type { StartRequest } from '../../../live/start/startRequest';
import type { DistanceUnit } from '../../../prefs/appPrefs';
import { goalUnit, type FreeCardio } from './freeCardio';
import { t } from '../../../text/text';

/**
 * How each activity was last started, as the app keeps it (its `StartChoice`): the way, and the
 * goal and the built session last set, each kept even when another way was used since.
 */
export const LAST_STARTS = 'cardioStarts';

type Json = Record<string, JsonValue>;
export type StartWay = 'justGo' | 'goal' | 'guided';
export type Goal = Pick<FreeCardio, 'kind' | 'value'>;

export interface LastStart {
  way: StartWay;
  goal: Goal | null;
  /** The session built last, as a request the API lays out again. */
  built: CardioRequest | null;
  minutes: number | null;
}

const objectOf = (value: JsonValue | undefined): Json =>
  typeof value === 'object' && value !== null && !Array.isArray(value) ? value : {};
const positive = (value: JsonValue | undefined): number | null =>
  typeof value === 'number' && value > 0 ? value : null;

const isTemplate = (value: JsonValue | undefined): value is CardioTemplate =>
  typeof value === 'string' && value in TEMPLATE_LABEL;

/** The goal in the activity's own unit; null for none and for what is no goal. */
function goalOf(
  value: JsonValue | undefined,
  activity: ActivityId,
  unit: DistanceUnit,
): Goal | null {
  const { kind, value: amount } = objectOf(value);
  const size = positive(amount);
  if (size === null || (kind !== 'time' && kind !== 'distance')) return null;
  const own = goalUnit(activity, unit);
  return { kind, value: kind === 'time' || own === 'm' ? size : fromMeters(size, own) };
}

function builtOf({ template, segments, minutes }: Json): CardioRequest | null {
  const named = isTemplate(template) ? { template } : {};
  if (Array.isArray(segments) && segments.length > 0) return { ...named, slot: { sets: segments } };
  const length = positive(minutes);
  return isTemplate(template) && length !== null ? { template, minutes: length } : null;
}

/** The last start of an activity out of the setting; Just go for one never started. */
export function lastStartOf(
  setting: JsonValue | undefined,
  activity: ActivityId,
  unit: DistanceUnit,
): LastStart {
  const stored = objectOf(objectOf(setting)[activity]);
  const goal = goalOf(stored['goal'], activity, unit);
  const built = builtOf(stored);
  const way = stored['way'];
  return {
    way: way === 'guided' || (way === 'goal' && goal !== null) ? way : 'justGo',
    goal,
    built,
    minutes: positive(stored['minutes']),
  };
}

/** The setting with how `activity` was started now; what the other ways last had stays. */
const withStart = (setting: JsonValue | undefined, activity: ActivityId, now: Json): Json => {
  const all = objectOf(setting);
  return { ...all, [activity]: { ...objectOf(all[activity]), ...now } };
};

/** Remembers a start without a session: just going, or towards a goal. */
export function withFreeStart(
  setting: JsonValue | undefined,
  { activity, kind, value }: FreeCardio,
  unit: DistanceUnit,
): Json {
  if (kind === 'none' || value === null) return withStart(setting, activity, { way: 'justGo' });
  const own = goalUnit(activity, unit);
  const amount = kind === 'time' || own === 'm' ? value : toMeters(value, own);
  return withStart(setting, activity, { way: 'goal', goal: { kind, value: amount } });
}

const minutesOf = ({ seconds }: Pick<CardioSession, 'seconds'>): number => Math.round(seconds / 60);

/** Remembers a session built here. */
export const withBuiltStart = (
  setting: JsonValue | undefined,
  activity: ActivityId,
  session: CardioSession,
): Json =>
  withStart(setting, activity, {
    way: 'guided',
    template: session.template,
    minutes: minutesOf(session),
    segments: session.segments as unknown as JsonValue,
  });

/** `Fat burn · 37 min`. */
export const builtName = (session: Pick<CardioSession, 'template' | 'seconds'>): string =>
  t('{session} · {minutes} min', {
    session: TEMPLATE_LABEL[session.template],
    minutes: minutesOf(session),
  });

export const builtStart = (session: CardioSession, { id }: CardioActivity): StartRequest => ({
  ...{ from: 'cardio', name: builtName(session) },
  cardio: { activity: id, segments: session.segments },
});

const USUAL_MINUTES = 30;
/** What is left of a session on a day Readiness made lighter, and how short and long it may be. */
const EASED = { share: 0.75, min: 5, max: 120 };

/** What the builder opens on; a day made lighter starts from an easier, shorter session. */
export function firstBuild({ built, minutes }: LastStart, isLighter: boolean): CardioRequest {
  if (!isLighter) return built ?? { template: 'fatBurn', minutes: USUAL_MINUTES };
  const eased = Math.round(((minutes ?? USUAL_MINUTES) * EASED.share) / 5) * 5;
  return { template: 'fatBurn', minutes: Math.min(EASED.max, Math.max(EASED.min, eased)) };
}
