import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:uuid/uuid.dart';

import '../domain/cardio/cardio_metrics.dart';
import '../domain/model/planned_set.dart';
import '../domain/model/routine.dart';
import '../domain/model/workout.dart';
import '../domain/wellness/workout_readiness.dart';
import 'db/app_database.dart';

/// Mapping between workouts and their database rows. Moments are written in
/// UTC, so text order is time order.

WorkoutsCompanion workoutRow(Workout workout) => WorkoutsCompanion.insert(
  id: workout.id,
  startedAt: workout.startedAt.toUtc(),
  completedAt: Value(workout.completedAt?.toUtc()),
  programId: Value(workout.position?.programId),
  cycle: Value(workout.position?.cycle),
  weekNumber: Value(workout.position?.weekNumber),
  dayId: Value(workout.position?.dayId),
  plan: Value(encodePlan(workout.plan)),
  routineId: Value(workout.routineId),
  name: Value(workout.name),
  exerciseOrder: Value(encodeExerciseOrder(workout.exerciseOrder)),
  slotPatches: Value(encodeSlotPatches(workout.slotPatches)),
  importedFrom: Value(workout.importedFrom),
  readiness: Value(encodeReadiness(workout.readiness)),
  note: Value(workout.note),
  pausedSeconds: Value(workout.pausedSeconds),
  pausedAt: Value(workout.pausedAt?.toUtc()),
);

/// A workout's own order of exercises as it is stored.
String? encodeExerciseOrder(List<String>? order) =>
    order == null ? null : jsonEncode(order);

/// A workout's own slot patches as they are stored; `null` for none.
String? encodeSlotPatches(Map<String, Map<String, Object?>> patches) =>
    patches.isEmpty ? null : jsonEncode(patches);

/// The slot patches stored as [text].
Map<String, Map<String, Object?>> decodeSlotPatches(String? text) {
  if (text == null) return const {};
  return {
    for (final MapEntry(:key, :value)
        in (jsonDecode(text) as Map<String, Object?>).entries)
      key: (value! as Map<String, Object?>),
  };
}

/// A workout's Readiness mark as it is stored; `null` for none.
String? encodeReadiness(WorkoutReadiness? mark) =>
    mark == null ? null : jsonEncode(mark.toJson());

/// The Readiness mark stored as [text]; `null` for none or one this app
/// cannot read.
WorkoutReadiness? decodeReadiness(String? text) =>
    text == null ? null : WorkoutReadiness.fromJson(jsonDecode(text));

/// A free workout's plan as it is stored: the `Routine` document.
String? encodePlan(Routine? plan) =>
    plan == null ? null : jsonEncode(plan.toJson());

LoggedSetsCompanion loggedSetRow(
  LoggedSet set, {
  required String id,
  required String workoutExerciseId,
}) => LoggedSetsCompanion.insert(
  id: id,
  workoutExerciseId: workoutExerciseId,
  type: set.type,
  setIndex: set.index,
  weight: Value(set.weight?.toDouble()),
  weightText: Value(set.weightText),
  reps: Value(set.reps),
  seconds: Value(set.seconds),
  meters: Value(set.meters?.toDouble()),
  rir: Value(set.rir?.toDouble()),
  restSecondsActual: Value(set.restSecondsActual),
  loggedAt: set.loggedAt.toUtc(),
  modifiedAt: Value(set.modifiedAt?.toUtc()),
  cardio: Value(encodeCardio(set.cardio)),
);

/// A set's cardio metrics as stored; `null` for none.
String? encodeCardio(CardioMetrics? metrics) =>
    metrics == null || metrics.isEmpty ? null : jsonEncode(metrics.toJson());

CardioMetrics? decodeCardio(String? stored) =>
    stored == null ? null : CardioMetrics.fromJson(jsonDecode(stored));

Workout workoutOf(
  WorkoutRow row, [
  List<WorkoutExercise> exercises = const [],
]) => Workout(
  id: row.id,
  startedAt: row.startedAt,
  completedAt: row.completedAt,
  position: positionOf(row),
  plan: row.plan == null
      ? null
      : Routine.fromJson(jsonDecode(row.plan!) as Map<String, Object?>),
  routineId: row.routineId,
  name: row.name,
  exerciseOrder: row.exerciseOrder == null
      ? null
      : (jsonDecode(row.exerciseOrder!) as List<Object?>).cast<String>(),
  slotPatches: decodeSlotPatches(row.slotPatches),
  importedFrom: row.importedFrom,
  readiness: decodeReadiness(row.readiness),
  note: row.note,
  pausedSeconds: row.pausedSeconds,
  pausedAt: row.pausedAt,
  exercises: exercises,
);

ProgramPosition? positionOf(WorkoutRow row) => row.programId == null
    ? null
    : ProgramPosition(
        programId: row.programId!,
        cycle: row.cycle!,
        weekNumber: row.weekNumber!,
        dayId: row.dayId!,
      );

WorkoutExercise workoutExerciseOf(
  WorkoutExerciseRow row,
  List<LoggedSet> sets,
) => WorkoutExercise(
  exerciseId: row.exerciseId,
  slotId: row.slotId,
  sets: sets,
  isSkipped: row.skipped,
  extraSets: decodeExtraSets(row.extraSets),
  removedSets: decodeRemovedSets(row.removedSets),
  completedAt: row.completedAt,
);

/// Added sets are stored as a JSON object of set type to count; no added
/// sets is `null`.
String? encodeExtraSets(Map<SetType, int> extraSets) {
  final counts = {
    for (final MapEntry(:key, :value) in extraSets.entries)
      if (value > 0) key.name: value,
  };
  return counts.isEmpty ? null : jsonEncode(counts);
}

/// Sets taken out of a workout are stored as a JSON object of set type to
/// their indexes; none is `null`.
String? encodeRemovedSets(Map<SetType, List<int>> removedSets) {
  final json = removedSetsToJson(removedSets);
  return json.isEmpty ? null : jsonEncode(json);
}

Map<SetType, List<int>> decodeRemovedSets(String? stored) =>
    stored == null ? const {} : removedSetsFromJson(jsonDecode(stored));

Map<SetType, int> decodeExtraSets(String? stored) => stored == null
    ? const {}
    : {
        for (final MapEntry(:key, :value)
            in (jsonDecode(stored) as Map<String, Object?>).entries)
          SetType.values.byName(key): value! as int,
      };

LoggedSet loggedSetOf(LoggedSetRow row) => LoggedSet(
  type: row.type,
  index: row.setIndex,
  loggedAt: row.loggedAt,
  weight: _whole(row.weight),
  weightText: row.weightText,
  reps: row.reps,
  seconds: row.seconds,
  meters: _whole(row.meters),
  rir: _whole(row.rir),
  restSecondsActual: row.restSecondsActual,
  modifiedAt: row.modifiedAt,
  cardio: decodeCardio(row.cardio),
);

/// `80.0` comes back as `80`, the way it was entered.
num? _whole(double? value) =>
    value != null && value == value.roundToDouble() ? value.toInt() : value;

/// The row of an exercise of a workout: the one done for [slotId], or the
/// freely added one when [slotId] is `null`.
Future<WorkoutExerciseRow?> findExerciseRow(
  AppDatabase db,
  String workoutId,
  String exerciseId,
  String? slotId,
) {
  final query = db.select(db.workoutExercises)
    ..where(
      (e) =>
          e.workoutId.equals(workoutId) &
          e.exerciseId.equals(exerciseId) &
          (slotId == null ? e.slotId.isNull() : e.slotId.equals(slotId)),
    )
    ..limit(1);
  return query.getSingleOrNull();
}

/// The id of that row, added after the workout's other exercises when it
/// is not there yet.
Future<String> ensureExerciseRow(
  AppDatabase db,
  String workoutId,
  String exerciseId,
  String? slotId, {
  String Function() newId = _uuid,
}) async {
  final existing = await findExerciseRow(db, workoutId, exerciseId, slotId);
  if (existing != null) return existing.id;
  final rowId = newId();
  await db
      .into(db.workoutExercises)
      .insert(
        WorkoutExercisesCompanion.insert(
          id: rowId,
          workoutId: workoutId,
          position: await nextExercisePosition(db, workoutId),
          exerciseId: exerciseId,
          slotId: Value(slotId),
        ),
      );
  return rowId;
}

/// One past the last position among the workout's exercises.
Future<int> nextExercisePosition(AppDatabase db, String workoutId) async {
  final last = db.workoutExercises.position.max();
  final query = db.selectOnly(db.workoutExercises)
    ..addColumns([last])
    ..where(db.workoutExercises.workoutId.equals(workoutId));
  return ((await query.map((row) => row.read(last)).getSingle()) ?? -1) + 1;
}

String _uuid() => const Uuid().v7();
