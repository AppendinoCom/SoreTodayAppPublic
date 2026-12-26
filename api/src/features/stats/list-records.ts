import type { UserTransaction } from '../../db/user-scope.js';
import { estimatedBandLoad } from '../../engine/bands/band-load.js';
import type { BandedExercise } from '../../engine/bands/band-role.js';
import {
  choiceProgressOf,
  choiceRecordsOf,
  type ChoiceSet,
} from '../../engine/bands/choice-progress.js';
import { easiestFirst, placeOf, type ChoiceScale } from '../../engine/bands/choice-scale.js';
import { exerciseScale } from '../../engine/bands/exercise-scale.js';
import { isRecord } from '../../engine/plan/program-day.js';
import type { WeighIn } from '../../engine/stats/body-weight.js';
import type { TrainingLog } from './progress-log.js';

/** The records of an exercise whose load is picked from a list: a band, a pin, a level. */

export interface ListRecordsDeps {
  /** What each exercise is called and needs, by id. */
  infos(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, BandedExercise>>;
  weighIns(trx: UserTransaction): Promise<WeighIn[]>;
  /** The documents of the lifter's routines in their order. */
  routines(trx: UserTransaction): Promise<unknown[]>;
  /** The weights and bands of the gym trained at now, as it stores them. */
  gymWeights(trx: UserTransaction): Promise<unknown>;
}

const daysOf = (document: unknown): unknown[] =>
  isRecord(document) && Array.isArray(document['days']) ? document['days'] : [];

interface Session {
  workoutId: string;
  startedAt: string;
  sets: TrainingLog['workouts'][number]['exercises'][number]['sets'];
}

const sessionsOf = (log: TrainingLog, exerciseId: string): Session[] =>
  log.workouts.flatMap(({ id, startedAt, exercises }) =>
    exercises
      .filter((exercise) => exercise.exerciseId === exerciseId)
      .map(({ sets }) => ({ workoutId: id, startedAt, sets })),
  );

const recordView = (scale: ChoiceScale, { label, reps, session }: ChoiceSet<Session>) => ({
  ...{ label, reps, workoutId: session.workoutId, startedAt: session.startedAt },
  color: scale.values[placeOf(scale.values, label) ?? -1]?.color ?? null,
});

/** The workouts drawn as steps on the list, as many as the app draws. */
const MOST_STEPS = 12;

/** The hardest value of each of the last workouts, by its place among the values, easiest first. */
const stepsOf = (sessions: readonly Session[], scale: ChoiceScale) => ({
  values: easiestFirst(scale).map(({ label, color }) => ({ label, color: color ?? null })),
  points: choiceProgressOf(sessions, scale)
    .slice(-MOST_STEPS)
    .map(({ difficulty, reps, session }) => ({
      ...{ value: difficulty, reps },
      ...{ workoutId: session.workoutId, startedAt: session.startedAt },
    })),
});

/** Null for an exercise with no set on a list. */
export async function listRecordsView(
  deps: ListRecordsDeps,
  trx: UserTransaction,
  log: TrainingLog,
  exerciseId: string,
) {
  const sessions = sessionsOf(log, exerciseId);
  if (!sessions.some(({ sets }) => sets.some((set) => set.weightText !== null))) return null;
  const weights = await deps.gymWeights(trx);
  const exercise = (await deps.infos(trx, [exerciseId])).get(exerciseId);
  const plans = [
    ...log.workouts.map((workout) => workout.plan).toReversed(),
    ...[...log.documents.values()].flatMap(daysOf),
    ...(await deps.routines(trx)),
  ];
  const scale = exerciseScale(exerciseId, exercise, plans, weights);
  if (scale === null) return null;
  const { hardest, mostReps } = choiceRecordsOf(sessions, scale);
  if (hardest === null) return null;
  const weighIns = await deps.weighIns(trx);
  const bodyweight = weighIns.findLast(({ day }) => day <= log.today)?.kilograms ?? null;
  return {
    hardest: {
      ...recordView(scale, hardest),
      estimatedWeight: estimatedBandLoad({
        ...{ role: scale.band, label: hardest.label, weights, bodyweight },
      }),
    },
    mostReps: mostReps.map((set) => recordView(scale, set)),
    steps: stepsOf(sessions, scale),
  };
}
