import type { PlannedSession } from '../../api/types';
import { isFocus } from '../../smart/smartPath';
import type { StartRequest } from './startRequest';

type Item = PlannedSession['document'];

const isOver = ({ activity }: Item): boolean => Boolean(activity?.done || activity?.skipped);

/** Lifting: its program day, its routine, a free workout, or the page of a Smart one. */
function liftingStart({ strength, activity, minutes }: Item, id: string): StartRequest | null {
  if (!strength) return activity ? { from: 'empty' } : null;
  const { source, focus, routineId, programId, weekNumber, dayId } = strength;
  if (source === 'smart')
    return {
      ...{ from: 'smart', sessionId: id, minutes: minutes || null },
      focus: isFocus(focus) ? focus : null,
    };
  if (source === 'routine' && routineId) return { from: 'routine', routineId };
  if (source === 'program' && programId && weekNumber && dayId)
    return { from: 'day', programId, week: weekNumber, dayId };
  return null;
}

/**
 * How an item of the weekly plan is started, as the app starts it. Null when it is not to be: a
 * rest day, a day gone by, one done or skipped. A cardio workout is called `name`, or by its activity without one.
 */
export function plannedStart(
  { id, day, kind, document }: Pick<PlannedSession, 'id' | 'day' | 'kind' | 'document'>,
  today: string,
  name: string | null,
): StartRequest | null {
  if (kind === 'rest' || day < today || isOver(document)) return null;
  if (kind === 'strength') return liftingStart(document, id);
  const { cardio, workoutId } = document;
  if (!cardio?.modality) return null;
  return { from: 'planned', sessionId: id, name, workoutId: workoutId ?? null };
}
