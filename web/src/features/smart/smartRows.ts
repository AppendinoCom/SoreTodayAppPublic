import type { SmartChange, SmartLift, SmartWorkout } from '../../api/types';
import { t } from '../../text/text';

/** A row of the workout: an exercise, or the cardio before or after the lifting. */
export type SmartRow =
  | { kind: 'lift'; key: string; lift: SmartLift; index: number }
  | { kind: 'cardio'; key: string; cardio: NonNullable<SmartWorkout['cardio']> };

/** The rows in the order they are trained: a warm-up first, other cardio last. */
export function smartRows({ lifts, cardio }: SmartWorkout): SmartRow[] {
  const rows = lifts.map((lift, index): SmartRow => ({
    ...{ kind: 'lift', key: lift.slot_id, lift, index },
  }));
  if (cardio === null) return rows;
  const block: SmartRow = { kind: 'cardio', key: 'cardio', cardio };
  return cardio.placement === 'warmUp' ? [block, ...rows] : [...rows, block];
}

/** The most sets the workout takes of one exercise, as in the app. */
export const MOST_SETS = 6;

const inRange = (count: number): number => Math.min(MOST_SETS, Math.max(1, count));

/** `by` more sets of an exercise than it has when the changes before are done. */
export const moreSets =
  (slotId: string, by: number) =>
  ({ lifts }: SmartWorkout): SmartChange | null => {
    const lift = lifts.find(({ slot_id: id }) => id === slotId);
    if (!lift) return null;
    const count = inRange(lift.work_sets + by);
    return count === lift.work_sets ? null : { kind: 'sets', slot_id: slotId, count };
  };

/** An exercise one place up (-1) or down (1). */
export const movedBy =
  (slotId: string, by: 1 | -1) =>
  ({ lifts }: SmartWorkout): SmartChange | null => {
    const at = lifts.findIndex(({ slot_id: id }) => id === slotId);
    const to = at + by;
    return at < 0 || to < 0 || to >= lifts.length ? null : { kind: 'move', slot_id: slotId, to };
  };

type CardioChoice = Extract<SmartChange, { kind: 'cardio' }>['choice'];

export const CARDIO_CHOICES: readonly { choice: CardioChoice; label: string }[] = [
  { choice: 'auto', label: t('Suggested for your goal') },
  { choice: 'warmUp', label: t('Warm-up cardio') },
  { choice: 'finisher', label: t('Conditioning') },
  { choice: 'zone2', label: t('Zone 2 block') },
  { choice: 'none', label: t('No cardio') },
];
