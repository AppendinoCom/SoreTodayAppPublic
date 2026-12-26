import { z } from 'zod';

/**
 * The words the app files exercises under. The API stores any text, but the app counts volume and
 * recovery only for muscles it knows and finds a gym's exercises only by equipment it knows, so a
 * tool takes no others (api/src/engine/stats/muscles.ts, api/src/engine/library/gym-items.ts).
 */

export const MUSCLES = [
  ...(['Chest', 'Back', 'Lats', 'Mid Back', 'Lower Back', 'Traps', 'Neck'] as const),
  ...(['Shoulders', 'Front Delts', 'Side Delts', 'Rear Delts'] as const),
  ...(['Biceps', 'Triceps', 'Forearms', 'Abs', 'Obliques', 'Serratus'] as const),
  ...(['Legs', 'Quads', 'Hamstrings', 'Glutes', 'Adductors', 'Abductors'] as const),
  ...(['Hip Flexors', 'Calves', 'Cardio', 'Full Body'] as const),
] as const;

/** What an exercise lists that it is done with; the items of a gym are finer. */
export const EXERCISE_EQUIPMENT = [
  ...(['bodyweight', 'barbell', 'dumbbell', 'kettlebell', 'ez-bar', 'trap-bar'] as const),
  ...(['cable', 'machine', 'smith-machine', 'sled-machine', 'band', 'pull-up-bar'] as const),
  ...(['dip-station', 'bench', 'added-weight', 'stability-ball', 'medicine-ball'] as const),
  ...(['bosu', 'foam-roller', 'ab-wheel', 'rope', 'cardio-machine', 'other'] as const),
] as const;

export const muscle = z.enum(MUSCLES);
export const exerciseEquipment = z.enum(EXERCISE_EQUIPMENT);
