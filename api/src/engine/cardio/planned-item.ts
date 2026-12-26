import { isRecord, type JsonRecord } from '../plan/program-day.js';
import { secondsOfBlock, segmentsOfBlocks, type CardioBlock } from './block.js';
import { knownModality } from './modality.js';
import {
  activityCardio,
  modalityOfActivity,
  plannedMinutes,
  type PlannedActivity,
} from './planned.js';
import { blocksOfSlot } from './slot.js';
import { builtSessionType, templateOfSegments } from './template.js';

/** The cardio of an item of the weekly plan, read from its document and completed in it. */

const recordOf = (value: unknown): JsonRecord => (isRecord(value) ? value : {});
const minutesIn = (document: JsonRecord): number | null =>
  typeof document['minutes'] === 'number' ? document['minutes'] : null;

/** The blocks an item was built from (`cardio.segments`); null when it was not. */
export function builtBlocksOf(document: JsonRecord): CardioBlock[] | null {
  const { segments } = recordOf(document['cardio']);
  if (!Array.isArray(segments) || segments.length === 0) return null;
  // One by one they are what a slot has as its sets, so they read the same way.
  return blocksOfSlot({ sets: segments });
}

const minutesOfBlocks = (blocks: readonly CardioBlock[]): number =>
  Math.max(1, Math.round(blocks.reduce((sum, block) => sum + secondsOfBlock(block), 0) / 60));

/**
 * The document with what its cardio session leaves unsaid, written the way the app stores it: the
 * session an activity starts as when there is none; the type, activity and length of a built one,
 * so an app that does not read the parts starts one like it.
 */
export function withCardio(document: JsonRecord): JsonRecord {
  const { activity, cardio } = document;
  const planned = isRecord(activity) ? (activity as unknown as PlannedActivity) : null;
  const blocks = builtBlocksOf(document);
  if (blocks !== null) return withBuilt(document, planned, blocks);
  if (planned === null || cardio !== undefined) return document;
  const session = activityCardio(planned, minutesIn(document));
  return session === null ? document : { ...document, cardio: session };
}

function withBuilt(
  document: JsonRecord,
  activity: PlannedActivity | null,
  blocks: readonly CardioBlock[],
): JsonRecord {
  const modality = activity === null ? null : modalityOfActivity(activity);
  const type = builtSessionType(templateOfSegments(segmentsOfBlocks(blocks)), blocks);
  return {
    ...document,
    minutes: minutesIn(document) ?? minutesOfBlocks(blocks),
    cardio: { type, ...(modality !== null && { modality }), ...recordOf(document['cardio']) },
  };
}

/** The minutes a cardio item stands for: its own, those of its parts, else its distance's. */
export function cardioMinutesOf(document: JsonRecord): number {
  const minutes = minutesIn(document);
  if (minutes !== null) return minutes;
  const blocks = builtBlocksOf(document);
  if (blocks !== null) return minutesOfBlocks(blocks);
  const km = recordOf(document['activity'])['distanceKm'];
  const modality = knownModality(recordOf(document['cardio'])['modality']);
  if (typeof km !== 'number' || modality === null) return 0;
  return Math.round(plannedMinutes(modality.id, null, km));
}
