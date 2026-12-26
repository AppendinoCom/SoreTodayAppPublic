import 'package:drift/drift.dart';

import '../../domain/model/exercise.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/slot.dart';
import 'converters.dart';

@DataClassName('ExerciseRow')
class Exercises extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get primaryMuscles => text().map(const StringListConverter())();
  TextColumn get secondaryMuscles => text().map(const StringListConverter())();
  TextColumn get equipment => text().map(const StringListConverter())();
  TextColumn get videoUrl => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get substitutionIds => text().map(const StringListConverter())();

  /// How its sets are recorded by default; `null` is weight and reps.
  TextColumn get inputMode => textEnum<SetInputMode>().nullable()();

  /// Made by the lifter, who may edit and delete it.
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  /// Deleted by the lifter, kept for the workouts that refer to it.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  /// Where it comes from. One of the lifter's own also has [isCustom].
  TextColumn get source =>
      textEnum<ExerciseSource>().withDefault(const Constant('program'))();

  /// The library exercise it is or was matched to: the id the bundled
  /// library gives it.
  TextColumn get libraryId => text().nullable()();

  /// How to do it, step by step.
  TextColumn get instructions => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A program as its file document, without the exercise catalogue: the
/// exercises live in [Exercises].
@DataClassName('ProgramRow')
class Programs extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get document => text()();

  /// The document as it was brought in, kept so the lifter's edits can be
  /// taken back; `null` for a program the lifter made.
  TextColumn get original => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The lifter's run through a program; at most one is active.
@DataClassName('ProgramRunRow')
class ProgramRuns extends Table {
  TextColumn get programId => text().references(Programs, #id)();
  IntColumn get cycle => integer()();
  BoolColumn get isActive => boolean()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get pausedAt => dateTime().nullable()();

  /// The day the lifter moved "up next" to and when they did; all three
  /// are `null` while the run follows what was trained last.
  IntColumn get nextWeekNumber => integer().nullable()();
  TextColumn get nextDayId => text().nullable()();
  DateTimeColumn get nextSetAt => dateTime().nullable()();

  /// Days the lifter skipped, of every cycle, as the JSON list
  /// `skipped_days` syncs (schema 35, ADR 0007).
  TextColumn get skippedDays => text().withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {programId};
}

/// A routine of the lifter's own, outside any program: the whole
/// `Routine` document, and where it stands in the list.
@DataClassName('RoutineRow')
class Routines extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get document => text()();

  /// Place in the lifter's list, from 0. Routines of one folder keep the
  /// order these numbers give them.
  IntColumn get sortOrder => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// The folder the routine is filed in (schema 19); `null` for none. No
  /// foreign key: a folder deleted on another device leaves the routine
  /// unfiled until the deletion arrives.
  TextColumn get folderId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A named folder of the lifter's routines (schema 19).
@DataClassName('RoutineFolderRow')
class RoutineFolders extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// Place among the folders, from 0.
  IntColumn get sortOrder => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SlotChangeRow')
class SlotChanges extends Table {
  TextColumn get id => text()();
  TextColumn get programId => text().references(Programs, #id)();
  TextColumn get slotId => text()();
  IntColumn get cycle => integer()();
  IntColumn get weekNumber => integer()();
  TextColumn get dayId => text()();

  /// JSON merge patch; `null` goes back to the program's own plan.
  TextColumn get patch => text().nullable()();
  DateTimeColumn get changedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('WorkoutRow')
@TableIndex(name: 'workouts_by_run', columns: {#programId, #cycle})
@TableIndex(name: 'workouts_by_start', columns: {#startedAt})
class Workouts extends Table {
  TextColumn get id => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Position in a program run; all four are `null` for a free workout.
  TextColumn get programId => text().nullable()();
  IntColumn get cycle => integer().nullable()();
  IntColumn get weekNumber => integer().nullable()();
  TextColumn get dayId => text().nullable()();

  /// The plan a free workout carries with it: the `Routine` document it
  /// started from, changed as the lifter adds and removes exercises and
  /// sets. `null` for a day of a program run and for a workout that never
  /// had a plan.
  TextColumn get plan => text().nullable()();

  /// The stored routine a free workout was started from, if any. The
  /// routine may be gone by now; the workout keeps its own [plan].
  TextColumn get routineId => text().nullable()();

  /// What a free workout is called, mostly the name of its routine.
  TextColumn get name => text().nullable()();

  /// The lifter's own order of a program day's exercises in this workout,
  /// as a JSON list of places; `null` keeps the plan's order.
  TextColumn get exerciseOrder => text().nullable()();

  /// Changes the lifter made to a program day's exercises for this
  /// workout only, as a JSON object of slot id to slot merge patch;
  /// `null` for none.
  TextColumn get slotPatches => text().nullable()();

  /// The health store another app recorded this workout in
  /// (`apple_health`, `health_connect`); `null` for one logged here.
  TextColumn get importedFrom => text().nullable()();

  /// The workout's Readiness mark (READINESS_PLAN.md §11.8) as a JSON
  /// object: level, band, score and what the applier changed; `null` for
  /// an ordinary workout.
  TextColumn get readiness => text().nullable()();

  /// The lifter's note on the whole workout; `null` for none.
  TextColumn get note => text().nullable()();

  /// Seconds the workout stood paused in pauses already ended; the
  /// workout's time leaves them out.
  IntColumn get pausedSeconds => integer().withDefault(const Constant(0))();

  /// When the pause going on now began; `null` while the workout runs.
  DateTimeColumn get pausedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('WorkoutExerciseRow')
@TableIndex(name: 'workout_exercises_by_workout', columns: {#workoutId})
@TableIndex(name: 'workout_exercises_by_exercise', columns: {#exerciseId})
class WorkoutExercises extends Table {
  TextColumn get id => text()();
  TextColumn get workoutId =>
      text().references(Workouts, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get exerciseId => text()();
  TextColumn get slotId => text().nullable()();

  /// The lifter passed on the exercise in this workout.
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();

  /// Sets added on top of the plan: a JSON object of set type to count.
  TextColumn get extraSets => text().nullable()();

  /// Sets taken out of this workout (schema 22): a JSON object of set
  /// type to the indexes taken out; none is `null`.
  TextColumn get removedSets => text().nullable()();

  /// When the lifter completed the exercise with planned sets still open
  /// (schema 21); `null` otherwise.
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LoggedSetRow')
class LoggedSets extends Table {
  TextColumn get id => text()();
  TextColumn get workoutExerciseId =>
      text().references(WorkoutExercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<SetType>()();

  /// Position among the sets of the same [type] of its exercise, from 0.
  IntColumn get setIndex => integer()();
  RealColumn get weight => real().nullable()();
  TextColumn get weightText => text().nullable()();
  IntColumn get reps => integer().nullable()();

  /// How long a static hold was kept; for an exercise logged by distance,
  /// how long the set took.
  IntColumn get seconds => integer().nullable()();
  RealColumn get rir => real().nullable()();
  IntColumn get restSecondsActual => integer().nullable()();
  DateTimeColumn get loggedAt => dateTime()();
  DateTimeColumn get modifiedAt => dateTime().nullable()();

  /// The distance covered in metres, for an exercise logged by distance.
  /// Added in schema 12, so it sits after the others.
  RealColumn get meters => real().nullable()();

  /// Incline, level, heart rate and the like of a cardio set, as a JSON
  /// object (`CardioMetrics`). Added in schema 16.
  TextColumn get cardio => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {workoutExerciseId, type, setIndex},
  ];
}

@DataClassName('ExerciseNoteRow')
@TableIndex(name: 'exercise_notes_by_exercise', columns: {#exerciseId})
class ExerciseNotes extends Table {
  TextColumn get id => text()();
  TextColumn get exerciseId => text()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get editedAt => dateTime().nullable()();
  TextColumn get programId => text().nullable()();
  IntColumn get cycle => integer().nullable()();
  IntColumn get weekNumber => integer().nullable()();
  TextColumn get dayId => text().nullable()();

  /// The note's place among the exercise's notes, `0` first; null for one
  /// never placed (`ExerciseNote.sortOrder`).
  IntColumn get sortOrder => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The moment a lifter restarted the progress baseline of an exercise.
@DataClassName('ProgressResetRow')
class ProgressResets extends Table {
  TextColumn get exerciseId => text()();
  DateTimeColumn get resetAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {exerciseId};
}

/// A place the lifter trains at and what it has.
@DataClassName('GymRow')
class Gyms extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// Ids of the equipment catalogue, as a JSON list.
  TextColumn get equipment => text().map(const StringListConverter())();

  /// Where the gym stands in the lifter's list, from 0.
  IntColumn get position => integer()();
  TextColumn get note => text().nullable()();

  /// The weights the gym has (`GymWeights` as JSON); `null` when it said
  /// nothing.
  TextColumn get weights => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The lifter's settings on this device, one row per setting; the value is
/// JSON, so a setting can be a number, a text, a flag or a small object.
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
