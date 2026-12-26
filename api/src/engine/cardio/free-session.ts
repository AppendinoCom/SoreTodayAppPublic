import type { SessionGoal } from './guide.js';
import { modalityOf, type ModalityId } from './modality.js';
import type { CardioSegment } from './segment.js';

/** Easy, so it reads as an easy session until the lifter says how it felt. */
const FREE_EFFORT = 4;

/**
 * A session started freely (the app's `freeCardioSession`): one steady part that carries the goal
 * and is as long as it. A distance only where the activity covers one.
 */
export function freeSegments(modality: ModalityId, goal: SessionGoal): CardioSegment[] {
  const { kind, value } = goal;
  const isOpen =
    value === null || kind === 'none' || (kind === 'distance' && !modalityOf(modality).hasDistance);
  const cardio = { kind: 'steady', effort: FREE_EFFORT } as const;
  if (isOpen) return [{ cardio: { ...cardio, goal: { kind: 'none' } } }];
  const amount = kind === 'time' ? { seconds: Math.round(value) } : { meters: value };
  return [{ ...amount, cardio: { ...cardio, goal: { kind, value } } }];
}
