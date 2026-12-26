import 'workout.dart';

/// Time [workout] stood paused by [at]: the pauses already ended and, while
/// one goes on, its part before [at].
Duration pausedBy(Workout workout, DateTime at) {
  var paused = Duration(seconds: workout.pausedSeconds);
  final since = workout.pausedAt;
  if (since != null && at.isAfter(since)) paused += at.difference(since);
  return paused;
}

/// Time trained from the start of [workout] to [end], pauses left out;
/// never below zero.
Duration activeTime(Workout workout, DateTime end) {
  final span = end.difference(workout.startedAt) - pausedBy(workout, end);
  return span.isNegative ? Duration.zero : span;
}

/// Seconds of the pause going on at [at] added to [workout]'s ended ones,
/// as a pause that ends at [at] leaves them; at least the ones before.
int pausedSecondsAfter(Workout workout, DateTime at) =>
    pausedBy(workout, at).inSeconds;
