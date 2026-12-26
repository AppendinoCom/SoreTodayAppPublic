import { isRecord } from '../plan/program-day.js';
import type { BandedExercise } from './band-role.js';
import { scaleFrom, type ChoiceScale } from './choice-scale.js';
import { slotScale } from './gym-bands.js';

/**
 * The list an exercise is logged on, for its records (the app's `choiceScaleFor` and
 * `exerciseChoiceScaleProvider`): of the first of `plans` that has it picked from one, else the band
 * ladder of an exercise whose load is a band. Null for an exercise whose load is typed.
 */
export function exerciseScale(
  exerciseId: string,
  exercise: BandedExercise | undefined,
  plans: Iterable<unknown>,
  weights: unknown,
): ChoiceScale | null {
  for (const plan of plans) {
    const slots = isRecord(plan) && Array.isArray(plan['slots']) ? plan['slots'] : [];
    const slot = slots
      .filter(isRecord)
      .find(
        (each) =>
          each['exercise'] === exerciseId &&
          each['input'] === 'choice' &&
          scaleFrom(each['choices']).values.length > 0,
      );
    if (slot !== undefined) return slotScale(slot, exercise, weights);
  }
  return slotScale({}, exercise, weights);
}
