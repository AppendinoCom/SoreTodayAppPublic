import '../../domain/body/measurement.dart';
import '../../domain/body_weight/body_weight.dart';
import '../../domain/cardio/cardio.dart';
import '../../domain/cardio/cardio_catalogue.dart';
import '../../domain/cardio/gps/gps_route.dart';
import '../../domain/health/health_store.dart';
import '../../domain/health/health_sync_rules.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/workout.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../body_measurement_repository.dart';
import '../body_weight_repository.dart';
import '../exercise_repository.dart';
import '../history_repository.dart';
import 'health_body_importer.dart';
import 'health_log.dart';
import 'health_workout_importer.dart';

/// How far back readiness is read.
const readinessDays = 14;

/// Keeps the phone's health store and this app in step while the lifter
/// has the integration on: finished workouts, weigh-ins and body fat go
/// out. The body (weight, body fat, lean mass) is read by
/// [HealthBodyImporter], which runs from here whenever the lifter chose to
/// read it, with or without the integration. Nothing logged before the
/// switch was turned on goes out; workouts of other apps come in as
/// cardio ([HealthWorkoutImporter]).
class HealthSync {
  HealthSync({
    required this.store,
    required this.log,
    required this.history,
    required this.exercises,
    required this.bodyWeights,
    required this.measurements,
    required this.clock,
    this.routes,
    this.workoutImporter,
    this.bodyImporter,
  });

  final HealthStore store;
  final HealthLog log;
  final HistoryRepository history;
  final ExerciseRepository exercises;
  final BodyWeightRepository bodyWeights;
  final BodyMeasurementRepository measurements;
  final DateTime Function() clock;

  /// The GPS routes of a workout, written with it; none without.
  final Future<List<GpsRoute>> Function(String workoutId)? routes;

  /// Brings in workouts other apps recorded; none without.
  final HealthWorkoutImporter? workoutImporter;

  /// Reads the body from the store; nothing without.
  final HealthBodyImporter? bodyImporter;

  Future<void>? _running;

  /// One pass; a call while one runs waits for it and does not start
  /// another.
  Future<void> run() => _running ??= _run().whenComplete(() => _running = null);

  Future<void> _run() async {
    await bodyImporter?.run();
    final since = await log.enabledSince();
    if (since == null) return;
    if (await store.availability() != HealthAvailability.available) return;
    await workoutImporter?.run();
    final workouts = await _waitingWorkouts(since);
    final weighIns = await _waitingWeighIns(since);
    final bodyFat = await _waitingBodyFat(since);
    final anything =
        workouts.isNotEmpty || weighIns.isNotEmpty || bodyFat.isNotEmpty;
    if (!await _mayWrite(anything: anything)) return;
    await _writeWorkouts(workouts);
    await _writeWeighIns(weighIns);
    await _writeBodyFat(bodyFat);
  }

  /// Whether writes may go out. Connected in Wellness focus, only reads
  /// were asked for (docs/APP_FOCUS.md decision 7): the writes are asked
  /// for once, the first time there is [anything] to write, whatever the
  /// answer, since Apple Health never says.
  Future<bool> _mayWrite({required bool anything}) async {
    if (await log.since(HealthRecordKind.readOnly) == null) return true;
    if (!anything) return false;
    await store.requestWriteAccess();
    await log.forget(HealthRecordKind.readOnly);
    return true;
  }

  Future<List<Workout>> _waitingWorkouts(DateTime since) async {
    final written = await log.refs(HealthRecordKind.workoutWritten);
    return [
      for (final workout in await history.workouts())
        if (workout.completedAt case final end?
            when !end.isBefore(since) &&
                !written.contains(workout.id) &&
                // Another app's workout, imported on any device.
                !workout.isImported)
          workout,
    ];
  }

  Future<void> _writeWorkouts(List<Workout> waiting) async {
    if (waiting.isEmpty) return;
    final catalogue = await exercises.all();
    for (final workout in waiting) {
      final route = await _route(workout);
      if (await store.writeWorkout(_healthWorkout(workout, catalogue, route))) {
        await log.mark(HealthRecordKind.workoutWritten, workout.id, clock());
      }
    }
  }

  /// The points of [workout]'s routes inside its time, in order.
  Future<List<HealthRoutePoint>> _route(Workout workout) async {
    final read = routes;
    final end = workout.completedAt;
    if (read == null || end == null) return const [];
    return [
      for (final route in await read(workout.id))
        for (final point in route.points)
          if (!point.time.isBefore(workout.startedAt) &&
              !point.time.isAfter(end))
            HealthRoutePoint(
              latitude: point.latitude,
              longitude: point.longitude,
              time: point.time,
              altitude: point.altitude,
            ),
    ]..sort((a, b) => a.time.compareTo(b.time));
  }

  HealthWorkout _healthWorkout(
    Workout workout,
    Map<String, Exercise> catalogue,
    List<HealthRoutePoint> route,
  ) {
    final distanceIds = distanceExerciseIds(catalogue.values);
    final cardioIds = {
      for (final exercise in workout.exercises)
        if (isCardioExercise(exercise, distanceIds)) exercise.exerciseId,
    };
    final meters = CardioTotals.ofWorkout(
      workout,
      distanceIds: distanceIds,
    ).meters;
    return HealthWorkout(
      id: workout.id,
      type: healthTypeOf(
        workout,
        cardioIds: cardioIds,
        names: {for (final e in catalogue.values) e.id: e.name},
        modalities: {
          for (final e in catalogue.values) e.id: ?modalityOfExercise(e),
        },
      ),
      start: workout.startedAt,
      end: workout.completedAt!,
      title: workout.name,
      meters: meters > 0 ? meters.round() : null,
      route: route,
    );
  }

  Future<List<WeighIn>> _waitingWeighIns(DateTime since) async {
    final written = await log.refs(HealthRecordKind.weightWritten);
    final first = CalendarDay.of(since);
    return [
      for (final weighIn in await bodyWeights.all())
        if (!weighIn.day.isBefore(first) &&
            !written.contains(weighIn.id) &&
            // The store's own weight, copied here: never back.
            !weighIn.isFromHealth)
          weighIn,
    ];
  }

  Future<void> _writeWeighIns(List<WeighIn> waiting) async {
    for (final weighIn in waiting) {
      if (await store.writeBodyWeight(
        _momentOf(weighIn.day),
        weighIn.kilograms,
      )) {
        await log.mark(HealthRecordKind.weightWritten, weighIn.id, clock());
      }
    }
  }

  Future<List<Measurement>> _waitingBodyFat(DateTime since) async {
    final written = await log.refs(HealthRecordKind.bodyFatWritten);
    final first = CalendarDay.of(since);
    final all = await measurements.all();
    return [
      for (final measurement in historyOf(all, MeasurementKind.bodyFat))
        if (!measurement.day.isBefore(first) &&
            !written.contains(measurement.id))
          measurement,
    ];
  }

  Future<void> _writeBodyFat(List<Measurement> waiting) async {
    for (final measurement in waiting) {
      if (await store.writeBodyFat(
        _momentOf(measurement.day),
        measurement.value,
      )) {
        await log.mark(
          HealthRecordKind.bodyFatWritten,
          measurement.id,
          clock(),
        );
      }
    }
  }

  /// A day's entry goes in at the time it was made when that is today,
  /// else at noon.
  DateTime _momentOf(CalendarDay day) {
    final now = clock();
    return day == CalendarDay.of(now) ? now : day.at(12, 0);
  }

  /// Resting heart rate and sleep of the last [readinessDays] days.
  Future<ReadinessInputs> readiness() async {
    if (await log.enabledSince() == null) return const ReadinessInputs();
    final now = clock();
    final from = now.subtract(const Duration(days: readinessDays));
    return ReadinessInputs(
      restingHeartRate: restingHeartRateByDay(
        await store.restingHeartRates(from, now) ?? const [],
      ),
      sleep: sleepByNight(await store.sleep(from, now)),
    );
  }
}
