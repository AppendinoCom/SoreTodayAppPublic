import { useMemo } from 'react';
import type { Drawable, ExerciseMotion, ExerciseMotions } from '../catalog/moves/motion';
import { DatasetAnimation, DatasetStill } from './DatasetPicture';
import { pictureOf, useDatasetIndex } from './datasetIndex';

function useDatasetMotion(exercise: Drawable | undefined): ExerciseMotion | null | undefined {
  const index = useDatasetIndex();
  const picture = useMemo(() => index && pictureOf(exercise, index), [exercise, index]);
  return (
    picture && {
      still: <DatasetStill key={picture.still} picture={picture} />,
      moving: <DatasetAnimation key={picture.still} picture={picture} />,
    }
  );
}

/**
 * The moving pictures of exercises this build brings along: those of the exercise dataset where
 * whoever built it turned them on (docs/EXERCISE_PICTURES.md), none otherwise.
 */
export const exerciseMotions: ExerciseMotions = { useMotion: useDatasetMotion };
