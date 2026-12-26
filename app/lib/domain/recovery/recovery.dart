import 'dart:math' as math;

import '../cardio/cardio_catalogue.dart';
import '../cardio/cardio_load.dart';
import '../cardio/cardio_log.dart';
import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/workout.dart';
import '../stats/training_sets.dart';
import 'muscle_load.dart';

/// Hard sets in one go that leave a muscle with nothing: its freshness
/// drops to zero.
const setsToExhaust = 8.0;

/// How far back the log matters: after this long even a muscle trained
/// day after day has nothing left of what was done before.
const lookBack = Duration(days: 14);

/// A set left this far or further from failure is easy work and tires
/// half as much.
const easySetRir = 4;

/// How one muscle stands right now.
class MuscleRecovery {
  const MuscleRecovery({
    required this.muscle,
    required this.freshness,
    this.lastTrainedAt,
    this.readyAt,
  });

  /// A name of the muscle vocabulary; never one of a whole region.
  final String muscle;

  /// From 0 (just trained to exhaustion) to 1 (fully recovered).
  final double freshness;

  /// When the muscle last did work that counts, within the time the
  /// model looks back; `null` when it did none.
  final DateTime? lastTrainedAt;

  /// When the muscle is fully recovered; `null` when it already is.
  final DateTime? readyAt;

  int get percent => (freshness * 100).round();
}

/// The freshness of every muscle at one moment.
class RecoveryState {
  const RecoveryState(this.at, this._byMuscle);

  /// Everything fresh: what a lifter without a training log has.
  factory RecoveryState.fresh(DateTime at) => RecoveryState(at, {
    for (final muscle in recoveryMuscles)
      muscle: MuscleRecovery(muscle: muscle, freshness: 1),
  });

  final DateTime at;
  final Map<String, MuscleRecovery> _byMuscle;

  /// Every muscle the model follows, head to toe.
  List<MuscleRecovery> get muscles => [
    for (final muscle in recoveryMuscles) _byMuscle[muscle]!,
  ];

  /// Whether anything in the log still weighs on a muscle.
  bool get isAllFresh => _byMuscle.values.every((m) => m.freshness >= 1);

  /// The freshness of [muscle], from 0 to 1. A name of a whole region
  /// (`Back`) gives the mean of its muscles by how much an exercise for
  /// the region works each; a name the model does not follow is fresh.
  double freshnessOf(String muscle) {
    final shares = muscleShares(muscle);
    if (shares.isEmpty) return 1;
    var sum = 0.0, weight = 0.0;
    for (final MapEntry(key: name, value: share) in shares.entries) {
      sum += _byMuscle[name]!.freshness * share;
      weight += share;
    }
    return sum / weight;
  }

  MuscleRecovery? of(String muscle) => _byMuscle[canonicalMuscle(muscle)];

  /// The mean freshness of the muscles of [region].
  double freshnessOfRegion(MuscleRegion region) {
    final members = [
      for (final muscle in muscles)
        if (muscleRegionOf(muscle.muscle) == region) muscle.freshness,
    ];
    if (members.isEmpty) return 1;
    return members.reduce((a, b) => a + b) / members.length;
  }
}

/// Hard sets per muscle that land at one moment: what a planned session
/// will take out of the muscles (`load_forecast.dart`).
class TimedLoad {
  const TimedLoad({required this.at, required this.muscles});

  final DateTime at;
  final Map<String, double> muscles;
}

/// How fresh every muscle is at [now], from the training log.
///
/// Each workout tires the muscles of its exercises: a hard set counts
/// fully for a primary muscle and [secondaryShare] for a secondary one,
/// cardio by its duration and intensity (`cardioLoadOf`), and
/// [setsToExhaust] of them use a muscle up. From then on the muscle
/// recovers at a steady pace and is whole again after
/// [recoveryHoursOf] it, sooner when it was only partly used.
/// [exercises] says what each logged exercise trains; one it does not
/// know tires nothing. [planned] adds load still to come (a forecast,
/// `forecastOn`); anything after [now] counts for nothing, so without it
/// this is the state of the log alone.
RecoveryState recoveryOf(
  Iterable<Workout> workouts, {
  required Map<String, Exercise> exercises,
  required DateTime now,
  Iterable<TimedLoad> planned = const [],
}) {
  final fatigue = {for (final muscle in recoveryMuscles) muscle: 0.0};
  final seenAt = <String, DateTime>{};
  final horizon = now.subtract(lookBack);
  bool counts(DateTime at) => !at.isAfter(now) && at.isAfter(horizon);
  final loads = [
    for (final workout in workouts)
      if (counts(workout.startedAt))
        TimedLoad(at: workout.startedAt, muscles: _loadOf(workout, exercises)),
    for (final load in planned)
      if (counts(load.at)) load,
  ]..sort((a, b) => a.at.compareTo(b.at));
  for (final load in loads) {
    for (final MapEntry(key: muscle, value: sets) in load.muscles.entries) {
      if (!fatigue.containsKey(muscle)) continue;
      final since = seenAt[muscle];
      final rested = since == null
          ? 0.0
          : _recovered(muscle, load.at.difference(since));
      fatigue[muscle] = math.min(
        1,
        math.max(0, fatigue[muscle]! - rested) + sets / setsToExhaust,
      );
      seenAt[muscle] = load.at;
    }
  }
  return RecoveryState(now, {
    for (final muscle in recoveryMuscles)
      muscle: _recovery(muscle, fatigue[muscle]!, seenAt[muscle], now),
  });
}

MuscleRecovery _recovery(
  String muscle,
  double fatigueThen,
  DateTime? then,
  DateTime now,
) {
  if (then == null) return MuscleRecovery(muscle: muscle, freshness: 1);
  final left = math.max(
    0.0,
    fatigueThen - _recovered(muscle, now.difference(then)),
  );
  return MuscleRecovery(
    muscle: muscle,
    freshness: 1 - left,
    lastTrainedAt: then,
    readyAt: left <= 0
        ? null
        : now.add(
            Duration(minutes: (left * recoveryHoursOf(muscle) * 60).ceil()),
          ),
  );
}

/// The share of a full recovery a muscle makes in [time].
double _recovered(String muscle, Duration time) =>
    time.inMinutes / 60 / recoveryHoursOf(muscle);

/// Hard sets per muscle of one workout, a secondary muscle's sets
/// already scaled down. Cardio (an exercise of a known modality with a
/// time or a distance) counts by its duration and intensity instead of
/// its sets, on the muscles of its modality (`cardioLoadOf`): a 15 km run
/// is not a 5-minute jog, a block after lifting not a set of it.
Map<String, double> _loadOf(Workout workout, Map<String, Exercise> exercises) {
  final load = <String, double>{};
  void add(Map<String, double> sets) {
    for (final MapEntry(key: muscle, value: count) in sets.entries) {
      load[muscle] = (load[muscle] ?? 0) + count;
    }
  }

  for (final done in workout.exercises) {
    final exercise = exercises[done.exerciseId];
    if (exercise == null) continue;
    final modality = modalityOfExercise(exercise);
    final dose = modality == null
        ? null
        : loggedCardioDose(workout, done, modality);
    if (dose != null) {
      add(cardioLoadOf(dose).muscles);
      continue;
    }
    final sets = done.sets
        .where(isWorkSet)
        .fold(0.0, (sum, set) => sum + _effortOf(set));
    if (sets == 0) continue;
    add({
      for (final MapEntry(key: muscle, value: share) in exerciseShares(
        exercise,
      ).entries)
        muscle: sets * share,
    });
  }
  return load;
}

double _effortOf(LoggedSet set) {
  final rir = set.rir;
  return rir != null && rir >= easySetRir ? 0.5 : 1;
}
