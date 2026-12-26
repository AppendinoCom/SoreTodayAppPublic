import { exerciseMotions } from '../../drawn';
import type { Drawable, ExerciseMotion } from './motion';

/** How the exercise is done, from the pictures this build brings along (`motion.ts`). */
export const useMove = (exercise: Drawable | undefined): ExerciseMotion | null | undefined =>
  exerciseMotions.useMotion(exercise);
