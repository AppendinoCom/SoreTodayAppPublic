import type { ExerciseProgress, RecordKind } from '../../../api/types';
import { recordLabel, recordValue, type Units } from '../../../stats/words';
import { dayOf } from '../../../stats/moment';

type Records = ExerciseProgress['records'];

/** The bests in the app's order, with the kind each is a record of. */
const ORDER: readonly { key: keyof Records; kind: RecordKind }[] = [
  { key: 'heaviest_weight', kind: 'weight' },
  { key: 'best_one_rep_max', kind: 'oneRepMax' },
  { key: 'most_reps', kind: 'reps' },
  { key: 'best_session_volume', kind: 'volume' },
  { key: 'longest_meters', kind: 'distance' },
  { key: 'longest_seconds', kind: 'duration' },
  { key: 'fastest_pace', kind: 'pace' },
];

/** The bests an exercise has, in words. */
export const recordRows = (records: Records, units: Units) =>
  ORDER.flatMap(({ key, kind }) => {
    const best = records[key];
    if (best === null) return [];
    return [
      {
        kind,
        label: recordLabel(kind),
        value: recordValue(kind, best.value, units),
        day: dayOf(best.started_at),
        workoutId: best.workout_id,
      },
    ];
  });
