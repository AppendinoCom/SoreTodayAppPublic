import 'package:collection/collection.dart';

import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/workout.dart';
import 'cardio.dart';
import 'cardio_catalogue.dart';
import 'cardio_load.dart';
import 'cardio_modality.dart';
import 'cardio_paces.dart';
import 'cardio_segment.dart';

/// One cardio exercise as it was done in a workout: on what, for how long,
/// how far and whether it was a hard session.
class CardioActivity {
  const CardioActivity({
    required this.workoutId,
    required this.exerciseId,
    required this.at,
    required this.modality,
    required this.seconds,
    required this.meters,
    this.isHard = false,
    this.efforts = const [],
    this.heartRate,
    this.zoneSeconds,
    this.targetZone,
    this.dose,
  });

  final String workoutId;
  final String exerciseId;
  final DateTime at;
  final CardioModality modality;
  final int seconds;
  final num meters;

  /// Its plan had hard repeats or a tempo block, or the lifter said it
  /// felt hard (an effort of 7 or more).
  final bool isHard;

  /// The whole of it and each set long enough to say something: what
  /// paces and best efforts are worked out from.
  final List<CardioEffort> efforts;

  /// Average heart rate over its sets that have one, time-weighted.
  final int? heartRate;

  /// Seconds in each heart-rate zone 1–5, from the sets the watch recorded.
  final List<int>? zoneSeconds;

  /// The zone its plan aimed at most of the time, when it had one.
  final int? targetZone;

  /// What the load model reads of it (`loggedCardioDose`); `null` for an
  /// activity made without one, which is then judged by its time, its
  /// distance, its zones and [isHard] alone.
  final CardioDose? dose;

  /// What it took out of the body: the shared load model
  /// (`cardioLoadOf`).
  CardioLoad get load => cardioLoadOf(
    dose ??
        CardioDose(
          modality: modality,
          seconds: seconds,
          km: meters > 0 ? meters / 1000 : null,
          intensity: CardioIntensity.resolve(
            zoneSeconds: zoneSeconds,
            plannedZone: isHard ? hardZone : 2,
          ),
        ),
  );

  /// Seconds per kilometre over the whole of it; `null` without distance.
  double? get pace =>
      meters > 0 && seconds > 0 ? seconds / (meters / 1000) : null;
}

/// Efforts are counted from this distance on.
const _effortMeters = 400;

/// The cardio done in [workouts], oldest first: every exercise whose
/// modality is known (`modalityOfExercise`) and that has a logged time or
/// distance.
List<CardioActivity> cardioActivities(
  Iterable<Workout> workouts,
  Map<String, Exercise> exercises,
) {
  final distanceIds = distanceExerciseIds(exercises.values);
  final activities = <CardioActivity>[];
  for (final workout in workouts) {
    for (final done in workout.exercises) {
      final exercise = exercises[done.exerciseId];
      if (exercise == null || done.sets.isEmpty) continue;
      if (!isCardioExercise(done, distanceIds)) continue;
      final modality = modalityOfExercise(exercise);
      if (modality == null) continue;
      final activity = _activityOf(workout, done, modality);
      if (activity != null) activities.add(activity);
    }
  }
  return activities.sortedBy((activity) => activity.at);
}

CardioActivity? _activityOf(
  Workout workout,
  WorkoutExercise done,
  CardioModality modality,
) {
  final dose = loggedCardioDose(workout, done, modality);
  if (dose == null) return null;
  final totals = CardioTotals.of(done.sets);
  final at = workout.startedAt;
  CardioEffort effort(num meters, int seconds) => CardioEffort(
    modality: modality,
    meters: meters,
    seconds: seconds,
    at: at,
  );
  return CardioActivity(
    workoutId: workout.id,
    exerciseId: done.exerciseId,
    at: at,
    modality: modality,
    seconds: totals.seconds,
    meters: totals.meters,
    isHard: dose.intensity.isHard,
    efforts: [
      if (totals.meters >= _effortMeters && totals.seconds > 0)
        effort(totals.meters, totals.seconds),
      if (done.sets.length > 1)
        for (final set in done.sets)
          if ((set.meters ?? 0) >= _effortMeters && (set.seconds ?? 0) > 0)
            effort(set.meters!, set.seconds!),
    ],
    heartRate: _heartRate(done.sets),
    zoneSeconds: _zoneSeconds(done.sets),
    targetZone: _targetZone(_plannedTargets(workout, done)),
    dose: dose,
  );
}

/// What the load model reads of [done], a cardio exercise of [workout] on
/// [modality]: its logged time and distance, its climb, and how hard it
/// went: the time in each zone a watch or the health store recorded,
/// else the hardest effort the lifter logged, else its plan's targets
/// by their time. `null` when it has neither a time nor a distance.
CardioDose? loggedCardioDose(
  Workout workout,
  WorkoutExercise done,
  CardioModality modality,
) {
  final totals = CardioTotals.of(done.sets);
  if (totals.isEmpty) return null;
  return CardioDose(
    modality: modality,
    seconds: totals.seconds > 0 ? totals.seconds : null,
    km: totals.meters > 0 ? totals.meters / 1000 : null,
    climbMeters: done.sets.fold<int>(
      0,
      (sum, set) => sum + (set.cardio?.elevation ?? 0),
    ),
    intensity: CardioIntensity.resolve(
      zoneSeconds: _zoneSeconds(done.sets),
      effort: done.sets.map((set) => set.cardio?.effort).nonNulls.maxOrNull,
      parts: [
        for (final planned in _plannedSets(workout, done))
          if (planned.cardio case final target?)
            (zone: zoneOfEffort(target.effort), seconds: planned.seconds ?? 0),
      ],
    ),
  );
}

List<int>? _zoneSeconds(List<LoggedSet> sets) {
  List<int>? total;
  for (final set in sets) {
    final zones = set.cardio?.zoneSeconds;
    if (zones == null) continue;
    total = [for (var i = 0; i < 5; i++) (total?[i] ?? 0) + zones[i]];
  }
  return total;
}

/// The zone most of its targets aim at; `null` without targets.
int? _targetZone(Iterable<CardioTarget> targets) {
  final count = <int, int>{};
  for (final target in targets) {
    count[target.zone] = (count[target.zone] ?? 0) + 1;
  }
  return count.entries.sortedBy<num>((e) => e.value).lastOrNull?.key;
}

/// The cardio targets of the plan [done] was trained from, when the
/// workout carries its own plan.
Iterable<CardioTarget> _plannedTargets(Workout workout, WorkoutExercise done) =>
    [for (final set in _plannedSets(workout, done)) ?set.cardio];

/// The planned sets of the slot [done] was trained from.
List<PlannedSet> _plannedSets(Workout workout, WorkoutExercise done) =>
    workout.plan?.slots
        .firstWhereOrNull((slot) => slot.id == done.slotId)
        ?.sets ??
    const [];

int? _heartRate(List<LoggedSet> sets) {
  var weighted = 0;
  var time = 0;
  for (final set in sets) {
    final rate = set.cardio?.heartRate;
    if (rate == null) continue;
    final seconds = set.seconds ?? 60;
    weighted += rate * seconds;
    time += seconds;
  }
  return time == 0 ? null : (weighted / time).round();
}
