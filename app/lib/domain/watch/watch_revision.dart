/// Numbers the states the phone sends the watch: each one is higher than
/// the one before, also after the app restarts, because it starts from
/// the clock (milliseconds since 1970). Two states in the same
/// millisecond still get different numbers.
class WatchRevisions {
  int _last = 0;

  /// The revision of a state sent at [now].
  int next(DateTime now) {
    final fromClock = now.millisecondsSinceEpoch;
    _last = fromClock > _last ? fromClock : _last + 1;
    return _last;
  }
}
