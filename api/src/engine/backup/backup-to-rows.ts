import type { Collection } from '../sync/collections.js';
import type { RowData } from '../sync/rows.js';
import type {
  AppBackup,
  BackupDayMove,
  BackupExercise,
  BackupPosition,
  BackupProgram,
  BackupWorkout,
} from './backup-format.js';
import { wellnessRowsOf } from './wellness-backup.js';

/** A live row as a device pushes it, in the wire shape of `POST /v1/sync/push`. */
export interface BatchRow {
  id: string;
  updated_at: string;
  deleted: false;
  data: RowData;
}

export type Batch = Partial<Record<Collection, BatchRow[]>>;

/**
 * Ids of rows the backup file does not carry ids for. They are made from the parent's id and the
 * place, so turning the same backup into rows twice gives the same rows. The app's own sync client
 * sends the ids of its database instead.
 */
export const childId = {
  workoutExercise: (workoutId: string, position: number) => `${workoutId}#${position}`,
  loggedSet: (exerciseRowId: string, type: string, index: number) =>
    `${exerciseRowId}#${type}#${index}`,
  slotChange: (programId: string, index: number) =>
    `${programId}#${String(index).padStart(4, '0')}`,
  /** A day move of a backup, which carries no id; the app's database gives its own. */
  dayMove: (move: BackupDayMove) => `${move.from}>${move.to}@${move.movedAt}`,
  /** The id the app gives a note (`ExerciseRepository._noteId`). */
  note: (exerciseId: string, createdAt: string) => `${exerciseId}@${createdAt}`,
};

const position = (value: BackupPosition | undefined) => ({
  program_id: value?.program ?? null,
  cycle: value?.cycle ?? null,
  week_number: value?.week ?? null,
  day_id: value?.day ?? null,
});

function exerciseData(exercise: BackupExercise): RowData {
  return {
    name: exercise.name,
    primary_muscles: exercise.muscles ?? [],
    secondary_muscles: exercise.secondaryMuscles ?? [],
    equipment: exercise.equipment ?? [],
    video_url: exercise.video ?? null,
    note: exercise.note ?? null,
    substitution_ids: exercise.subs ?? [],
    input_mode: exercise.input ?? null,
    source: exercise.custom ? 'own' : exercise.source === 'library' ? 'library' : 'program',
    library_id: exercise.libraryId ?? null,
    instructions: exercise.steps ?? [],
    is_archived: exercise.archived ?? false,
  };
}

function programRows(entry: BackupProgram, row: (data: RowData, id: string) => BatchRow) {
  const id = entry.program.id;
  const run = entry.run;
  return {
    programs: [
      row(
        {
          name: entry.program.name,
          document: entry.program,
          // Left out of the file when the program is unchanged; the server always holds it.
          original: entry.original === undefined ? entry.program : entry.original,
        },
        id,
      ),
    ],
    program_runs: run
      ? [
          row(
            {
              cycle: run.cycle,
              is_active: run.active,
              started_at: run.startedAt,
              paused_at: run.pausedAt ?? null,
              next_week_number: run.next?.week ?? null,
              next_day_id: run.next?.day ?? null,
              next_set_at: run.next?.setAt ?? null,
              skipped_days: (run.skipped ?? []).map((s) => ({
                cycle: s.cycle,
                week_number: s.week,
                day_id: s.day,
                skipped_at: s.at,
              })),
            },
            id,
          ),
        ]
      : [],
    slot_changes: (entry.changes ?? []).map((change, index) =>
      row(
        {
          program_id: id,
          slot_id: change.slot,
          cycle: change.cycle,
          week_number: change.week,
          day_id: change.day,
          patch: change.patch ?? null,
          changed_at: change.changedAt ?? null,
        },
        childId.slotChange(id, index),
      ),
    ),
  };
}

function workoutExerciseData(
  workoutId: string,
  exercise: BackupWorkout['exercises'][number],
  position: number,
): RowData {
  return {
    workout_id: workoutId,
    position,
    exercise_id: exercise.exercise,
    slot_id: exercise.slot ?? null,
    skipped: exercise.skipped ?? false,
    extra_sets: exercise.extraSets ?? null,
    removed_sets: exercise.removedSets ?? null,
    completed_at: exercise.completedAt ?? null,
  };
}

function workoutRows(workout: BackupWorkout, row: (data: RowData, id: string) => BatchRow) {
  const exercises = workout.exercises.map((exercise, index) => ({
    exercise,
    id: childId.workoutExercise(workout.id, index),
    index,
  }));
  return {
    workouts: [
      row(
        {
          started_at: workout.startedAt,
          completed_at: workout.completedAt ?? null,
          ...position(workout.position),
          plan: workout.plan ?? null,
          routine_id: workout.routine ?? null,
          name: workout.name ?? null,
          exercise_order: workout.order ?? null,
          slot_patches: workout.slotPatches ?? null,
          imported_from: workout.importedFrom ?? null,
          readiness: workout.readiness ?? null,
          note: workout.note ?? null,
          paused_seconds: workout.pausedSeconds ?? 0,
          paused_at: workout.pausedAt ?? null,
        },
        workout.id,
      ),
    ],
    workout_exercises: exercises.map(({ exercise, id, index }) =>
      row(workoutExerciseData(workout.id, exercise, index), id),
    ),
    logged_sets: exercises.flatMap(({ exercise, id }) =>
      exercise.sets.map((set) => {
        const type = set.type ?? 'working';
        return row(
          {
            workout_exercise_id: id,
            type,
            set_index: set.index,
            weight: set.weight ?? null,
            weight_text: set.weightText ?? null,
            reps: set.reps ?? null,
            seconds: set.seconds ?? null,
            rir: set.rir ?? null,
            rest_seconds_actual: set.rest ?? null,
            meters: set.meters ?? null,
            cardio: set.cardio ?? null,
            logged_at: set.at,
            modified_at: set.modifiedAt ?? null,
          },
          childId.loggedSet(id, type, set.index),
        );
      }),
    ),
  };
}

function weekRows(backup: AppBackup, row: (data: RowData, id: string) => BatchRow): Batch {
  return {
    week_plan_days: Object.entries(backup.weekPlan ?? {}).map(([weekday, routineId]) =>
      row({ routine_id: routineId }, weekday),
    ),
    day_moves: (backup.dayMoves ?? []).map((move) =>
      row({ from_day: move.from, to_day: move.to, moved_at: move.movedAt }, childId.dayMove(move)),
    ),
    body_weights: (backup.weighIns ?? []).map((weighIn) =>
      row({ day: weighIn.day, kilograms: weighIn.kg }, weighIn.id),
    ),
    body_measurements: (backup.bodyMeasurements ?? []).map((measurement) =>
      row(
        { day: measurement.day, kind: measurement.kind, value: measurement.value },
        measurement.id,
      ),
    ),
    planned_sessions: plannedSessionRows(backup, row),
  };
}

/** The items of the weekly plan; `order` is their place within the day. */
function plannedSessionRows(
  backup: AppBackup,
  row: (data: RowData, id: string) => BatchRow,
): BatchRow[] {
  return (backup.plannedSessions ?? []).map((session) =>
    row(
      {
        day: session.day,
        kind: session.kind,
        sort_order: session.order,
        document: session.document,
        created_at: session.createdAt,
        edited_at: session.updatedAt,
      },
      session.id,
    ),
  );
}

function append(batch: Batch, parts: Batch): void {
  for (const [collection, rows] of Object.entries(parts) as [Collection, BatchRow[]][]) {
    batch[collection] = [...(batch[collection] ?? []), ...rows];
  }
}

/** The routines in their order and folders, and the folders in theirs. */
function routineRows(backup: AppBackup, row: (data: RowData, id: string) => BatchRow): Batch {
  return {
    routine_folders: (backup.routineFolders ?? []).map((folder, index) =>
      row(
        {
          name: folder.name,
          sort_order: index,
          created_at: backup.exportedAt,
          edited_at: backup.exportedAt,
        },
        folder.id,
      ),
    ),
    routines: backup.routines.map((entry, index) =>
      row(
        {
          name: entry.routine.name,
          document: entry.routine,
          sort_order: index,
          created_at: entry.createdAt,
          edited_at: entry.updatedAt,
          folder_id: entry.folderId ?? null,
        },
        entry.routine.id,
      ),
    ),
  };
}

/**
 * Turns a backup of the app into one push batch: every row live, written at the moment of the
 * export. This is also what the app sends the first time a lifter signs in with data already on
 * the device.
 */
export function backupToBatch(backup: AppBackup): Batch {
  const row = (data: RowData, id: string): BatchRow => ({
    id,
    updated_at: backup.exportedAt,
    deleted: false,
    data,
  });
  const batch: Batch = {
    exercises: backup.exercises.map((exercise) => row(exerciseData(exercise), exercise.id)),
    gyms: backup.gyms.map((gym, index) =>
      row(
        {
          name: gym.name,
          equipment: gym.equipment,
          position: index,
          note: gym.note ?? null,
          weights: gym.weights ?? null,
        },
        gym.id,
      ),
    ),
    settings: Object.entries(backup.settings).map(([key, value]) => row({ value }, key)),
    exercise_notes: backup.notes.map((note) =>
      row(
        {
          exercise_id: note.exercise,
          body: note.text,
          created_at: note.createdAt,
          edited_at: note.editedAt ?? null,
          ...position(note.position),
          sort_order: note.order ?? null,
        },
        childId.note(note.exercise, note.createdAt),
      ),
    ),
    progress_resets: Object.entries(backup.progressResets).map(([exerciseId, resetAt]) =>
      row({ reset_at: resetAt }, exerciseId),
    ),
  };
  append(batch, routineRows(backup, row));
  append(batch, weekRows(backup, row));
  append(batch, wellnessRowsOf(backup, row));
  for (const program of backup.programs) append(batch, programRows(program, row));
  for (const workout of backup.workouts) append(batch, workoutRows(workout, row));
  return batch;
}
