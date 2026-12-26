import '../model/workout.dart';
import 'cardio_metrics.dart';

/// [set] with [metrics] laid over its own (`mergeMetrics`).
LoggedSet withCardioMetrics(
  LoggedSet set,
  CardioMetrics metrics,
  DateTime now,
) => LoggedSet(
  type: set.type,
  index: set.index,
  loggedAt: set.loggedAt,
  modifiedAt: now,
  weight: set.weight,
  weightText: set.weightText,
  reps: set.reps,
  seconds: set.seconds,
  meters: set.meters,
  rir: set.rir,
  restSecondsActual: set.restSecondsActual,
  cardio: mergeMetrics(set.cardio, metrics),
);
