import { deletedRow, writeMoment } from '../../../db/row-writer.js';
import {
  BACKUP_FORMAT,
  BACKUP_VERSION,
  type BackupPosition,
  type BackupSet,
  type BackupWorkout,
} from '../../../engine/backup/backup-format.js';
import { backupToBatch, childId } from '../../../engine/backup/backup-to-rows.js';
import type { OldAppHistory } from '../../../engine/import/old-app/old-app-export.js';
import { instantOf } from '../../../engine/sync/instant.js';
import { jsonEqual } from '../../../engine/sync/json-equal.js';
import type { IncomingRow, RowData } from '../../../engine/sync/rows.js';
import type { DecodedRow } from '../../../model/decode.js';
import { ROW_DATA } from '../../../model/rows.js';
import type { StoredWorkout } from '../history-import.repository.js';
import {
  changed,
  mergedWorkout,
  whole,
  type RowsContext,
  type WantedSet,
} from '../history-rows.js';

/** The rows an import from the old app writes, against what the account has. */

const placeOf = (at: BackupPosition | undefined) => ({
  ...{ program_id: at?.program ?? null, cycle: at?.cycle ?? null },
  ...{ week_number: at?.week ?? null, day_id: at?.day ?? null },
});

const wantedSet = (set: BackupSet): WantedSet => ({
  ...{ type: set.type ?? 'working', index: set.index },
  data: {
    weight: set.weight ?? null,
    weight_text: set.weightText?.slice(0, 200) ?? null,
    reps: whole(set.reps ?? null),
    ...{ seconds: null, meters: null, cardio: null },
    rir: set.rir ?? null,
    rest_seconds_actual: whole(set.rest ?? null),
    ...{ logged_at: set.at, modified_at: set.modifiedAt ?? null },
  },
});

/** A workout of the old app's log. One the phone brought before has the same exercises. */
export const oldWorkoutRows = (
  context: RowsContext,
  { id, startedAt, completedAt, position, exercises }: BackupWorkout,
  stored?: StoredWorkout,
): IncomingRow[] =>
  mergedWorkout(
    context,
    {
      id,
      data: { started_at: startedAt, completed_at: completedAt ?? null, ...placeOf(position) },
      exercises: exercises.map(({ exercise, slot, sets }, index) => ({
        ...{ key: exercise, id: childId.workoutExercise(id, index) },
        data: { exercise_id: exercise, slot_id: slot ?? null },
        sets: sets.map(wantedSet),
      })),
    },
    stored,
    (row) => row.data.exercise_id,
  );

/** What the account has of the things an export brings besides workouts, deleted rows too. */
export interface StoredPlan {
  exercises: ReadonlyMap<string, DecodedRow<'exercises'>>;
  program: DecodedRow<'programs'> | undefined;
  /** The run of the program and every one the lifter follows. */
  runs: DecodedRow<'program_runs'>[];
  /** The live swaps of the program. */
  swaps: DecodedRow<'slot_changes'>[];
  notes: ReadonlyMap<string, DecodedRow<'exercise_notes'>>;
  resets: ReadonlyMap<string, DecodedRow<'progress_resets'>>;
  settings: ReadonlyMap<string, DecodedRow<'settings'>>;
}

/** The program becomes the one the lifter follows, in the cycle of the export. */
function runRows(
  context: RowsContext,
  { program, cycle }: OldAppHistory,
  runs: StoredPlan['runs'],
): IncomingRow[] {
  const own = runs.find(({ id }) => id === program.id);
  const others = runs.filter(
    ({ id, deleted, data }) => id !== program.id && !deleted && data.is_active,
  );
  const kept = own && !own.deleted ? own.data : null;
  const data = {
    started_at: kept?.started_at ?? instantOf(context.now()),
    ...{ skipped_days: kept?.skipped_days ?? [], paused_at: kept?.paused_at ?? null },
    ...{ cycle, is_active: true },
    ...{ next_week_number: null, next_day_id: null, next_set_at: null },
  };
  return [
    ...others.flatMap((run) =>
      changed(context, 'program_runs', run.id, { ...run.data, is_active: false }, run),
    ),
    ...changed(context, 'program_runs', program.id, data, own),
  ];
}

/** The swaps of the export in the place of those the program has; equal ones are left alone. */
function swapRows(
  context: RowsContext,
  wanted: readonly RowData[],
  stored: StoredPlan['swaps'],
): IncomingRow[] {
  const left = [...stored];
  const fresh = wanted
    .map((data) => ROW_DATA.slot_changes.parse(data))
    .filter((data) => {
      const at = left.findIndex((row) => jsonEqual(row.data, data));
      if (at >= 0) left.splice(at, 1);
      return at < 0;
    });
  return [
    ...left.map(({ id, updatedAt }) =>
      deletedRow('slot_changes', id, writeMoment(context.now, updatedAt)),
    ),
    ...fresh.flatMap((data) => changed(context, 'slot_changes', context.newId(), data)),
  ];
}

/** Everything an export writes but its workouts. */
export function planRows(
  context: RowsContext,
  history: OldAppHistory,
  stored: StoredPlan,
): IncomingRow[] {
  const { settings, exercises, program, changes, notes, progressResets } = history;
  const batch = backupToBatch({
    ...{ format: BACKUP_FORMAT, version: BACKUP_VERSION, exportedAt: instantOf(context.now()) },
    ...{ settings, exercises, notes, progressResets, programs: [{ program, changes }] },
    ...{ routines: [], workouts: [], gyms: [] },
  });
  const rowsOf = (collection: keyof typeof batch) => batch[collection] ?? [];
  return [
    // An exercise the lifter has under the id stays theirs, as with a shared plan.
    ...rowsOf('exercises').flatMap(({ id, data }) => {
      const known = stored.exercises.get(id);
      return known && !known.deleted ? [] : changed(context, 'exercises', id, data, known);
    }),
    ...rowsOf('programs').flatMap(({ id, data }) =>
      changed(context, 'programs', id, data, stored.program),
    ),
    ...runRows(context, history, stored.runs),
    ...swapRows(
      context,
      rowsOf('slot_changes').map(({ data }) => data),
      stored.swaps,
    ),
    ...rowsOf('exercise_notes').flatMap(({ id, data }) => {
      const known = stored.notes.get(id);
      const sort_order = known && !known.deleted ? known.data.sort_order : null;
      return changed(context, 'exercise_notes', id, { ...data, sort_order }, known);
    }),
    ...rowsOf('progress_resets').flatMap(({ id, data }) =>
      changed(context, 'progress_resets', id, data, stored.resets.get(id)),
    ),
    ...rowsOf('settings').flatMap(({ id, data }) =>
      changed(context, 'settings', id, data, stored.settings.get(id)),
    ),
  ];
}
