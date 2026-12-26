import 'watch_view.dart';

/// When the phone opens the watch app for its open workout
/// (`HKHealthStore.startWatchApp`, W16): once per workout, as soon as it
/// is first seen while fresh ([fresh] after its `startedAt`), so Start on
/// the iPhone puts the watch on the first set with no tap there. The Live
/// Activity keeps its own rule (`WatchWorkout.hasWork`).
///
/// A workout first seen when it is no longer fresh (the phone app started
/// again mid-workout) must not hijack the watch: untouched, it waits and
/// opens the watch with its first set, logged, skipped or completed
/// (`WatchWorkout.opensByItself`); with work already done it is busy on
/// the watch already, or not at all, and the watch is left alone.
class WatchAppOpener {
  WatchAppOpener({this.fresh = WatchWorkout.freshStart});

  final Duration fresh;
  final _waiting = <String>{};
  final _settled = <String>{};

  /// Whether to open the watch app now for [workout], sent at [now].
  /// [startedOnWatch]: the watch asked for it, so it is open there.
  bool opensFor(
    WatchWorkout? workout, {
    required DateTime now,
    bool startedOnWatch = false,
  }) {
    if (workout == null || workout.isFinished) return false;
    final id = workout.id;
    if (_settled.contains(id)) return false;
    if (startedOnWatch) {
      _settled.add(id);
      return false;
    }
    final firstSeen = !_waiting.contains(id);
    if (firstSeen && now.difference(workout.startedAt) < fresh) {
      _settled.add(id);
      return true;
    }
    if (!workout.opensByItself) {
      _waiting.add(id);
      return false;
    }
    _settled.add(id);
    return _waiting.remove(id);
  }
}
