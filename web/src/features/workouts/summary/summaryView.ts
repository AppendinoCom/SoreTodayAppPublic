import type { WorkoutRecord, WorkoutSummary } from '../../../api/types';
import { UNKNOWN_EXERCISE } from '../../../catalog/exerciseName';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { amountChange, percentChange, recordLabel, recordValue } from '../../../stats/words';
import type { Units } from '../../../stats/words';
import { t } from '../../../text/text';

/** How the summary of a workout reads. */

type Totals = WorkoutSummary['totals'];

/** How each figure compares with the time before: "+2", "+4%"; nothing where it is the same. */
export function changesFrom(now: Totals, before: Totals | undefined): Record<string, string> {
  if (before === undefined) return {};
  const minutes = ({ duration_seconds: seconds }: Totals) => Math.round((seconds ?? 0) / 60);
  const longer = minutes(now) - minutes(before);
  const sets = now.work_sets - before.work_sets;
  const volume = before.volume > 0 && now.volume > 0 ? now.volume / before.volume - 1 : 0;
  return {
    ...(minutes(before) > 0 &&
      longer !== 0 && {
        Duration: t('{minutes} min', { minutes: amountChange(longer, 0) }),
      }),
    ...(before.work_sets > 0 && sets !== 0 && { Sets: amountChange(sets, 0) }),
    ...(Math.round(volume * 100) !== 0 && { Volume: percentChange(volume) }),
  };
}

export interface NewBest {
  exerciseId: string;
  name: string;
  records: { kind: WorkoutRecord['kind']; label: string; value: string; before: string | null }[];
}

/** "85 kg × 5" for a weight lifted, else the value alone. */
function valueOf({ kind, value, weight, reps }: WorkoutRecord, units: Units): string {
  if (kind === 'weight' && reps !== null)
    return `${formatWeightOf(value, units.weight, 2)} × ${reps}`;
  if (kind === 'reps' && weight !== null)
    return `${recordValue(kind, value, units)} · ${formatWeightOf(weight, units.weight, 2)}`;
  return recordValue(kind, value, units);
}

/** The records of a workout, exercise by exercise in its order. */
export function newBests(records: readonly WorkoutRecord[], units: Units): NewBest[] {
  const byExercise = new Map<string, NewBest>();
  for (const record of records) {
    const { exercise_id: exerciseId, kind, previous } = record;
    const best = byExercise.get(exerciseId) ?? {
      ...{ exerciseId, name: record.name ?? UNKNOWN_EXERCISE, records: [] },
    };
    const before = recordValue(kind, previous, units);
    best.records.push({
      ...{ kind, label: recordLabel(kind), value: valueOf(record, units) },
      // As many reps with more weight: the reps were not fewer before.
      before: before === recordValue(kind, record.value, units) ? null : before,
    });
    byExercise.set(exerciseId, best);
  }
  return [...byExercise.values()];
}
