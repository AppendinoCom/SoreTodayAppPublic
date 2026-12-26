import { isRecord, type JsonRecord } from '../plan/program-day.js';
import { segmentsOfBlocks } from './block.js';
import { knownModality } from './modality.js';
import { startMinutes, type PlannedActivity } from './planned.js';
import { builtBlocksOf, withCardio } from './planned-item.js';
import type { CardioSegment } from './segment.js';
import { afterLiftingSegments, plannedSegments } from './session.js';
import { SESSION_TYPES, type SessionType } from './template.js';

/** What a cardio item of the weekly plan is trained as. */
export interface PlannedStart {
  /** The exercise the activity is trained with. */
  exerciseId: string;
  /** What the activity is called. */
  activity: string;
  segments: CardioSegment[];
}

const isType = (value: unknown): value is SessionType =>
  (SESSION_TYPES as readonly unknown[]).includes(value);

/**
 * The session a cardio item starts as (the app's `planner_start.dart`): the parts it was built
 * from, a block right after lifting without a warm-up, else one laid out from its type, activity
 * and length. Null when it does not say an activity and a type known here.
 */
export function plannedStart(stored: JsonRecord): PlannedStart | null {
  const document = withCardio(stored);
  const cardio = isRecord(document['cardio']) ? document['cardio'] : {};
  const modality = knownModality(cardio['modality']);
  if (modality === null) return null;
  const start = { exerciseId: modality.exerciseId, activity: modality.name };
  const blocks = builtBlocksOf(document);
  if (blocks !== null) return { ...start, segments: segmentsOfBlocks(blocks) };
  const { type } = cardio;
  if (!isType(type)) return null;
  const activity = isRecord(document['activity']) ? document['activity'] : { type: '' };
  const own = document['minutes'];
  const minutes = startMinutes(
    activity as unknown as PlannedActivity,
    typeof own === 'number' ? own : null,
  );
  const segments =
    cardio['afterLifting'] === true
      ? afterLiftingSegments(minutes)
      : plannedSegments(type, modality.id, minutes);
  return { ...start, segments };
}
