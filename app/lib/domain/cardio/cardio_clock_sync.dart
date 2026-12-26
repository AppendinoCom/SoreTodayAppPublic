import '../model/planned_set.dart';
import 'cardio_plan.dart';
import 'cardio_segment.dart';
import 'free_session.dart';
import 'segment_clock.dart';

/// The segments the session timer runs for a cardio exercise planned as
/// [planned] (its sets, extras left out): a structured session's segments,
/// or a free session's one open segment. `null` for a plain cardio
/// exercise without a timer.
List<CardioSegment>? timedSegmentsOf(List<PlannedSet?> planned) {
  final sets = [for (final set in planned) ?set];
  if (sets.length != planned.length) return null;
  if (freeGoalOf(sets) != null) {
    // Open: it never ends by itself, even at its goal.
    return [CardioSegment(target: sets.single.cardio!)];
  }
  return segmentsOf(sets);
}

/// What the lifter did to a session's clock on the other device
/// (docs/watch/protocol.md, `cardioControl`).
enum CardioAction {
  start,
  pause,
  resume,
  next,
  end;

  static CardioAction? ofName(String? name) =>
      values.where((action) => action.name == name).firstOrNull;
}

/// [clock] after [action] done at [at] on the watch. The clock is one
/// for both devices: the watch's start time becomes the session's start,
/// its pause and resume times the session's pauses. A change older than
/// the clock's last one is dropped (the later change wins), and so is
/// one that does not apply (a pause of a paused clock). A next made on
/// [segment] when the clock is on another one already is dropped too, so
/// Next pressed on both devices moves on once.
SegmentClock applyCardioAction(
  SegmentClock clock,
  CardioAction action,
  DateTime at, {
  int? segment,
}) {
  final changed = clock.changedAt;
  if (changed != null && at.isBefore(changed)) return clock;
  return switch (action) {
    CardioAction.start => clock.start(at),
    CardioAction.pause => clock.settle(at).pause(at),
    CardioAction.resume => clock.resume(at),
    CardioAction.next => _next(clock.settle(at), at, segment),
    CardioAction.end => clock.end(at),
  };
}

SegmentClock _next(SegmentClock clock, DateTime at, int? segment) =>
    segment != null && clock.index != segment ? clock : clock.skip(at);

/// The setting the session clocks are kept under on this phone, so a
/// session survives the app being ended: `{"<workout>/<exercise>": clock}`.
const cardioClocksKey = 'cardioClocks';

/// Clocks worth keeping: started within [window] of [now] (an open
/// workout is at most 12 hours old for the watch).
Map<String, Object?> keptClocks(
  Map<String, Object?> clocks,
  DateTime now, {
  Duration window = const Duration(hours: 24),
}) => {
  for (final MapEntry(:key, :value) in clocks.entries)
    if (value case {'startedAt': final String started}
        when DateTime.tryParse(started)?.isAfter(now.subtract(window)) ?? false)
      key: value,
};
