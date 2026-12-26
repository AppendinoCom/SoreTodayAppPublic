/**
 * The backup file of the app (`app/lib/domain/export/backup_codec.dart`, format
 * `soretoday.backup`, version 3), as its JSON is written. Optional fields are left out of the file
 * when they are empty, null or false, exactly as the app's `toJson` methods do.
 */
export const BACKUP_FORMAT = 'soretoday.backup';
/** 2 added `wellnessDays`, 3 `wellnessCheckIns`; an older app reads no further than its own. */
export const BACKUP_VERSION = 3;

export type Json = null | boolean | number | string | Json[] | { [key: string]: Json };
export type JsonObject = { [key: string]: Json };

export interface BackupExercise {
  id: string;
  name: string;
  muscles?: string[];
  secondaryMuscles?: string[];
  equipment?: string[];
  video?: string;
  note?: string;
  subs?: string[];
  input?: string;
  custom?: true;
  source?: 'library';
  libraryId?: string;
  steps?: string[];
  archived?: true;
}

export interface BackupRun {
  cycle: number;
  active: boolean;
  startedAt: string;
  pausedAt?: string;
  next?: { week: number; day: string; setAt: string };
  /** Days skipped, of every cycle (ADR 0007); left out when none. */
  skipped?: { cycle: number; week: number; day: string; at: string }[];
}

export interface BackupSlotChange {
  slot: string;
  cycle: number;
  week: number;
  day: string;
  patch?: JsonObject;
  changedAt?: string;
}

export interface BackupProgram {
  /** The program document without its exercises (those are in `exercises`). */
  program: JsonObject & { id: string; name: string };
  /**
   * The program as it was brought in. Left out when it is `program` itself (and in backups from
   * before it existed); `null` for a program the lifter made.
   */
  original?: JsonObject | null;
  run?: BackupRun;
  changes?: BackupSlotChange[];
}

export interface BackupRoutine {
  routine: JsonObject & { id: string; name: string };
  createdAt: string;
  updatedAt: string;
  /** The folder of {@link AppBackup.routineFolders} it is filed in; left out for none. */
  folderId?: string;
}

/** A folder of routines; the folders stand in the lifter's order. */
export interface BackupRoutineFolder {
  id: string;
  name: string;
}

export interface BackupPosition {
  program: string;
  cycle: number;
  week: number;
  day: string;
}

export interface BackupSet {
  type?: string;
  index: number;
  weight?: number;
  weightText?: string;
  reps?: number;
  seconds?: number;
  rir?: number;
  rest?: number;
  /** Distance in meters (cardio). */
  meters?: number;
  /**
   * Cardio details (the app's `CardioMetrics`): incline, level, cadence, hr, kcal, and elev,
   * pool, laps, effort; all numbers but `stroke`, a swimming stroke's name.
   */
  cardio?: Record<string, number | string | number[]>;
  at: string;
  modifiedAt?: string;
}

export interface BackupWorkoutExercise {
  exercise: string;
  slot?: string;
  sets: BackupSet[];
  skipped?: true;
  extraSets?: Record<string, number>;
  /** Sets taken out of this workout: set type to indexes; left out when none. */
  removedSets?: Record<string, number[]>;
  /** When the exercise was completed with planned sets left undone; left out otherwise. */
  completedAt?: string;
}

export interface BackupWorkout {
  id: string;
  startedAt: string;
  completedAt?: string;
  position?: BackupPosition;
  plan?: JsonObject & { id: string; name: string };
  routine?: string;
  name?: string;
  /** The order the lifter put the exercises in for this workout; left out for the plan's order. */
  order?: string[];
  /** Changes to a program day's exercises for this workout only: a slot merge patch per slot id. */
  slotPatches?: Record<string, JsonObject>;
  /** The health store another app recorded it in, for an imported workout; left out for one logged in the app. */
  importedFrom?: 'apple_health' | 'health_connect';
  /** The workout's Readiness mark (level, band, score, what was changed); left out for an ordinary workout. */
  readiness?: JsonObject;
  /** The lifter's note on the whole workout; left out for none. */
  note?: string;
  /** Seconds in pauses already ended; left out for none. */
  pausedSeconds?: number;
  /** When the pause going on began; left out while the workout runs. */
  pausedAt?: string;
  exercises: BackupWorkoutExercise[];
}

export interface BackupNote {
  exercise: string;
  text: string;
  createdAt: string;
  editedAt?: string;
  position?: BackupPosition;
  /** The note's place among the exercise's notes, from 0; left out for a note never placed. */
  order?: number;
}

export interface BackupGym {
  id: string;
  name: string;
  /** Ids of the equipment catalogue; older apps wrote coarse ids such as `machine`. */
  equipment: string[];
  note?: string;
  /** The weights the gym has (`api/src/model/gym-weights.ts`); left out when not said. */
  weights?: JsonObject;
}

export interface BackupDayMove {
  /** `2026-12-05`. */
  from: string;
  to: string;
  movedAt: string;
}

export interface BackupWeighIn {
  id: string;
  /** `2026-12-05`. */
  day: string;
  kg: number;
}

export interface BackupBodyMeasurement {
  id: string;
  /** `2026-12-05`. */
  day: string;
  /** `waist`, `body_fat`, ... */
  kind: string;
  /** Centimetres; percent for `body_fat`. */
  value: number;
}

/** An item of the weekly plan: a strength or cardio session, or a rest day, on a calendar day. */
export interface BackupPlannedSession {
  id: string;
  /** `2026-12-09`. */
  day: string;
  /** `strength`, `cardio` or `rest`. */
  kind: string;
  /** Place within the day, from 0. */
  order: number;
  /** Title, minutes, reason code, strength and cardio details, the workout started from it. */
  document: JsonObject;
  createdAt: string;
  updatedAt: string;
}

export interface AppBackup {
  format: typeof BACKUP_FORMAT;
  version: number;
  exportedAt: string;
  settings: JsonObject;
  exercises: BackupExercise[];
  programs: BackupProgram[];
  routines: BackupRoutine[];
  /** The folders of the routines, in order. Backups before folders existed lack it. */
  routineFolders?: BackupRoutineFolder[];
  workouts: BackupWorkout[];
  notes: BackupNote[];
  progressResets: Record<string, string>;
  gyms: BackupGym[];
  /** Weekday (`1` Monday to `7` Sunday) to a routine id. Backups before it existed lack it. */
  weekPlan?: Record<string, string>;
  /** Moves of the week the backup was made in. */
  dayMoves?: BackupDayMove[];
  /** Every weigh-in, oldest first. */
  weighIns?: BackupWeighIn[];
  /** Every body measurement, oldest day first. Backups before it existed lack it. */
  bodyMeasurements?: BackupBodyMeasurement[];
  /** The items of the weekly plan, by day. Backups before the weekly plan existed lack it. */
  plannedSessions?: BackupPlannedSession[];
  /** Every wellness day, oldest first, without the score snapshot. Older backups lack it. */
  wellnessDays?: BackupWellnessEntry[];
  /** Every morning check-in, oldest first. Older backups lack it. */
  wellnessCheckIns?: BackupWellnessEntry[];
}

/** A wellness day or a check-in: the app's JSON of it with its date. Health data. */
export type BackupWellnessEntry = JsonObject & { day: string };
