import type { ReactNode } from 'react';
import type { CatalogExercise } from '../../api/types';

/**
 * The seam between this web and the moving pictures of exercises a build of it brings along. The
 * web knows these types and the one file that fills them, `src/drawn/index.tsx`; where the
 * pictures come from it never asks.
 */
export interface ExerciseMotions {
  /**
   * How the exercise is done: null when there is nothing to see of it, undefined until that is
   * known, so that nothing else is loaded in its place meanwhile.
   */
  useMotion(exercise: Drawable | undefined): ExerciseMotion | null | undefined;
}

/** What is known of an exercise wherever its picture is shown. */
export type Drawable = Pick<CatalogExercise, 'name' | 'movement_id' | 'thumbnail_url'>;

export interface ExerciseMotion {
  /** One moment of it, filling the box of a row. Nothing in it moves. */
  still: ReactNode;
  /** The whole of it, over and over, as wide as its place. */
  moving: ReactNode;
}
