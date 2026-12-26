import { createContext, useContext } from 'react';
import type { LiveExercise, LiveSet, LiveWorkout } from '../../api/types';
import type { TypedSetMap } from '../../live/outbox/typedSets';
import type { SetUnits } from '../../live/sets/setText';
import type { CardioTraining } from './cardio/cardioTraining';
import type { Training } from './training';

/** What every part of the page of a workout in progress works with. */
export interface LivePageValue {
  workout: LiveWorkout;
  units: SetUnits;
  typed: TypedSetMap;
  training: Training;
  cardio: CardioTraining;
  /** The rows of the sets heavier than ever. */
  records: ReadonlyMap<string, unknown>;
  allowExtraSets: boolean;
  /** Whether what to load for an exercise is worth a button. */
  hasPlates(exercise: LiveExercise): boolean;
  /** The exercise the lifter is at: its history stands beside the sets. */
  chosen: string | null;
  choose(exerciseKey: string): void;
  /** Brings an exercise into view. */
  show(exerciseKey: string): void;
  openPlates(exercise: LiveExercise, line: LiveSet): void;
  openHistory(exercise: LiveExercise): void;
  /** What to do instead of the exercise. */
  openSwap(exercise: LiveExercise): void;
  /** How its sets are planned. */
  openSets(exercise: LiveExercise): void;
  /** How it is done, and the technique of its last sets. */
  openMovement(exercise: LiveExercise): void;
  /** The lifter's notes on it. */
  openNotes(exercise: LiveExercise): void;
}

export const LivePageContext = createContext<LivePageValue | null>(null);

export function useLivePage(): LivePageValue {
  const context = useContext(LivePageContext);
  if (!context) throw new Error('useLivePage must be used on the page of a workout');
  return context;
}

export const blockId = (exerciseKey: string): string => `exercise-${exerciseKey}`;
