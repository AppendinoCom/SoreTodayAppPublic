import { swumMeters, type CardioMetrics } from './metrics.js';
import { modalityOf, type ModalityId } from './modality.js';
import { cardioRoutine } from './slot.js';

/** A cardio session logged after the fact (the app's `cardio_entry.dart`). */
export interface CardioEntry {
  modality: ModalityId;
  /** ISO moment. */
  start: string;
  seconds: number;
  /** What was covered; ignored for an activity without a distance. */
  meters?: number | null;
  metrics?: CardioMetrics | null;
}

export interface CardioEntryWorkout {
  id: string;
  name: string;
  startedAt: string;
  completedAt: string;
  plan: Record<string, unknown>;
  exerciseId: string;
  slotId: string;
  set: { seconds: number; meters: number; cardio: CardioMetrics | null };
}

/** An effort of this much or more was hard work, not an easy session. */
const HARD_EFFORT = 7;
const USUAL_EFFORT = 4;

/**
 * The distance it is logged with: the one typed, else for a swim the pool's length times the
 * lengths. An activity without a distance logs 0 m, so it still counts as cardio everywhere.
 */
export function loggedMeters(entry: CardioEntry): number {
  if (!modalityOf(entry.modality).hasDistance) return 0;
  if (typeof entry.meters === 'number' && entry.meters > 0) return entry.meters;
  return swumMeters(entry.metrics ?? null) ?? 0;
}

/**
 * The entry as a finished workout with one logged set. Its plan is one part at the effort the
 * lifter gave, so the session reads as easy or hard by that effort.
 */
export function entryWorkout(entry: CardioEntry, id: string, name: string): CardioEntryWorkout {
  const effort = entry.metrics?.effort ?? USUAL_EFFORT;
  const kind = effort >= HARD_EFFORT ? 'work' : 'steady';
  const { exerciseId } = modalityOf(entry.modality);
  const hasMetrics = Object.keys(entry.metrics ?? {}).length > 0;
  return {
    id,
    name,
    startedAt: entry.start,
    completedAt: new Date(Date.parse(entry.start) + entry.seconds * 1000).toISOString(),
    plan: cardioRoutine({
      id,
      name,
      exerciseId,
      segments: [{ seconds: entry.seconds, cardio: { kind, effort } }],
    }),
    exerciseId,
    slotId: `${id}-cardio`,
    set: {
      seconds: entry.seconds,
      meters: loggedMeters(entry),
      cardio: hasMetrics ? (entry.metrics ?? null) : null,
    },
  };
}
