import type { PlannedSession, Routine } from '../../api/types';
import { fromMeters } from '../../cardio/amounts';
import type { CardioCatalogue } from '../../cardio/types';
import { formatMinutes } from '../../lib/format';
import type { DistanceUnit } from '../../prefs/appPrefs';
import { TYPE_LABEL } from '../../cardio/labels';
import { roundsText } from '../../cardio/slotText';
import { plannedStart } from '../../live/start/plannedStart';
import type { StartRequest } from '../../live/start/startRequest';
import { plannedName } from '../../programs/plannedName';
import { builtOf } from './planItem';
import { t, tc } from '../../text/text';

/** What naming an item of the plan takes. */
export interface PlanWords {
  catalogue: CardioCatalogue | undefined;
  routines: readonly Routine[];
  unit: DistanceUnit;
}

/** An item of the week: a row of the plan or one the planner offers. */
export type PlanEntry = Pick<PlannedSession, 'id' | 'day' | 'kind' | 'document'>;

export interface ItemText {
  kind: PlannedSession['kind'];
  /** `Rowing machine · 40 min`; empty for a plain rest day. */
  what: string;
  /** `Key · Hard · 8 × 0:30 / 0:30 · Weekly`: how much it matters, how hard, its rounds. */
  how: string;
  state: 'done' | 'skipped' | null;
}

const EFFORT = { easy: t('Easy'), moderate: t('Moderate'), hard: t('Hard') } as const;
const IMPORTANCE = { key: tc('importance', 'Key'), race: t('Race') } as const;
const nameOf = ({ document }: PlanEntry, { catalogue, routines }: PlanWords): string | null =>
  plannedName(document, {
    catalogue,
    routineName: (id) => routines.find((routine) => routine.id === id)?.name,
  });

/** How hard: of the lifter's own activity its effort, of the planner's cardio its kind and zone. */
function effortOf({ document: { activity, cardio }, kind }: PlanEntry): string {
  if (activity) return kind === 'rest' ? '' : EFFORT[activity.effort ?? 'moderate'];
  const type = TYPE_LABEL[cardio?.type as keyof typeof TYPE_LABEL];
  return [type, cardio?.zone && t('Zone {zone}', { zone: cardio.zone })]
    .filter(Boolean)
    .join(' · ');
}

function howOf(session: PlanEntry): string {
  const { activity, cardio, seriesId } = session.document;
  const importance = activity?.importance;
  return [
    cardio?.afterLifting === true && t('After lifting'),
    importance && importance !== 'routine' && IMPORTANCE[importance],
    effortOf(session),
    roundsText(builtOf(session.document)?.segments ?? []),
    seriesId && t('Weekly'),
  ]
    .filter(Boolean)
    .join(' · ');
}

const whole = (part: string): string => part.replace(/(\d) /g, '$1\u00a0');

/** An item of the plan in words, as the app says it. */
export function itemText(session: PlanEntry, words: PlanWords): ItemText {
  const { document } = session;
  const { activity, minutes } = document;
  const km = activity?.distanceKm;
  const what = [
    nameOf(session, words),
    km && `${fromMeters(km * 1000, words.unit)} ${words.unit}`,
    minutes !== undefined && minutes > 0 && formatMinutes(minutes),
  ];
  return {
    kind: session.kind,
    // The number stays with its unit when a narrow day wraps.
    what: what
      .map((part) => (part ? whole(part) : ''))
      .filter(Boolean)
      .join(' · '),
    how: howOf(session),
    state: activity?.skipped ? 'skipped' : activity?.done || document.workoutId ? 'done' : null,
  };
}

/** What starting an item begins, called as the plan calls it; null when it is not to be started. */
export function itemStart(
  session: PlanEntry,
  words: PlanWords,
  today: string,
): StartRequest | null {
  const { what } = itemText(session, words);
  return plannedStart(session, today, what.replaceAll('\u00a0', ' ') || null);
}
