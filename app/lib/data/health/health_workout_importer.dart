import '../../domain/cardio/cardio_catalogue.dart';
import '../../domain/cardio/cardio_entry.dart';
import '../../domain/cardio/heart_zones.dart';
import '../../domain/health/health_store.dart';
import '../../domain/heart_rate/workout_heart_rate.dart';
import '../../domain/model/workout.dart';
import '../../domain/health/health_workout_import.dart';
import '../exercise_repository.dart';
import '../history_repository.dart';
import '../workout_repository.dart';
import 'health_log.dart';

/// How far back workouts of other apps are imported.
const healthWorkoutImportDays = 30;

/// Brings workouts other apps and devices recorded in the health store
/// (a run of Apple's Workout app, a ride from a bike computer) into the
/// log as finished cardio, once each, with their heart rate when the store
/// has readings (average, maximum and the time in the lifter's zones).
/// Each is marked with the store it came from (`Workout.importedFrom`),
/// which syncs with it. They never go back out.
class HealthWorkoutImporter {
  HealthWorkoutImporter({
    required this.store,
    required this.log,
    required this.history,
    required this.workouts,
    required this.exercises,
    required this.ensureExercise,
    required this.clock,
    required this.newWorkoutId,
    required this.heartZones,
  });

  final HealthStore store;
  final HealthLog log;
  final HistoryRepository history;
  final WorkoutRepository workouts;
  final ExerciseRepository exercises;

  /// Brings a library exercise into the database by its id.
  final Future<void> Function(String exerciseId) ensureExercise;
  final DateTime Function() clock;
  final String Function() newWorkoutId;

  /// The lifter's zones, as a live session counts them.
  final Future<HeartZones?> Function() heartZones;

  /// One pass: the store's workouts of the last [healthWorkoutImportDays]
  /// days not handled before, then the heart rate of those imported
  /// before it was read.
  Future<void> run() async {
    await _markOrigin();
    final now = clock();
    final samples =
        await store.recordedWorkouts(
          now.subtract(const Duration(days: healthWorkoutImportDays)),
          now,
        ) ??
        const [];
    if (samples.isEmpty) return;
    final seen = await log.refs(HealthRecordKind.workoutSeen);
    final logged = await history.workouts();
    final zones = await heartZones();
    final imports = healthWorkoutsToImport(
      samples,
      existing: logged,
      seen: seen,
      now: now,
    );
    for (final (sampleId: _, :sample, entry: _) in imports) {
      final rate = await _heartRateOf(sample, zones);
      await _save(importedEntry(sample, heartRate: rate)!, now);
    }
    for (final sample in samples) {
      if (!sample.fromThisApp && !seen.contains(sample.sampleId)) {
        await log.mark(HealthRecordKind.workoutSeen, sample.sampleId, now);
      }
    }
    await _backfill(samples, logged, zones);
  }

  /// The heart rate of [sample] from the store's readings; `null` without
  /// any (no access, no watch).
  Future<WorkoutHeartRate?> _heartRateOf(
    HealthWorkoutSample sample,
    HeartZones? zones,
  ) async => workoutHeartRateOf(
    await store.heartRates(sample.start, sample.end) ?? const [],
    start: sample.start,
    end: sample.end,
    zones: zones,
  );

  /// Workouts imported without their zones get them now: before heart
  /// rate was read, or before access to it was granted.
  Future<void> _backfill(
    List<HealthWorkoutSample> samples,
    List<Workout> logged,
    HeartZones? zones,
  ) async {
    if (zones == null) return;
    final waiting = heartRateBackfill(
      samples,
      workouts: logged,
      imported: await log.refs(HealthRecordKind.workoutImported),
    );
    for (final (:sample, :workout) in waiting) {
      final rate = await _heartRateOf(sample, zones);
      if (rate == null) continue;
      await workouts.updateCardioMetrics(
        workout.id,
        (metrics) => withHeartRate(metrics, rate),
      );
    }
  }

  /// Workouts imported before the mark synced with them get it now, so
  /// other devices and the API see where they came from.
  Future<void> _markOrigin() async {
    final imported = await log.refs(HealthRecordKind.workoutImported);
    if (imported.isEmpty) return;
    for (final workout in await history.workouts()) {
      if (imported.contains(workout.id) && !workout.isImported) {
        await workouts.setImportedFrom(workout.id, store.origin);
      }
    }
  }

  Future<void> _save(CardioEntry entry, DateTime now) async {
    final exerciseId = cardioExerciseId(entry.modality);
    await ensureExercise(exerciseId);
    final name = (await exercises.all())[exerciseId]?.name ?? exerciseId;
    final id = newWorkoutId();
    // Logged first: an imported workout never goes back out.
    await log.mark(HealthRecordKind.workoutWritten, id, now);
    await log.mark(HealthRecordKind.workoutImported, id, now);
    await workouts.saveAll([
      cardioEntryWorkout(
        entry,
        id: id,
        name: name,
        exerciseId: exerciseId,
        importedFrom: store.origin,
      ),
    ]);
  }
}
