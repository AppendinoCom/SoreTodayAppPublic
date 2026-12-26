import '../live_activity/lock_screen_rest.dart';
import '../rest/rest_timer.dart';

/// The rest the watch shows with workout [workoutId] at [now]: when the
/// phone's running [timer] ends, however it was started (a set logged, the
/// Rest button) and moved since; `null` when none runs for that workout.
/// The same rule as the lock screen's (`lockScreenRestOf`). Milliseconds
/// only: the watch reads the time with at most three decimals.
DateTime? watchRestEndOf(
  RestTimer? timer, {
  required String workoutId,
  required DateTime now,
}) {
  final rest = lockScreenRestOf(timer, now: now);
  if (rest == null || rest.workoutId != workoutId) return null;
  return DateTime.fromMillisecondsSinceEpoch(
    rest.endsAt.millisecondsSinceEpoch,
    isUtc: true,
  );
}

/// What the phone's rest timer does with a rest the lifter changed on the
/// watch (Skip, or the Crown).
sealed class WatchRestChange {
  const WatchRestChange();
}

/// End the rest now, as Skip on the phone.
final class SkipRest extends WatchRestChange {
  const SkipRest();
}

/// Make the rest [seconds] longer, or shorter when negative.
final class ShiftRest extends WatchRestChange {
  const ShiftRest(this.seconds);

  final int seconds;

  @override
  bool operator ==(Object other) =>
      other is ShiftRest && other.seconds == seconds;

  @override
  int get hashCode => seconds.hashCode;

  @override
  String toString() => 'ShiftRest($seconds)';
}

/// How far the two clocks may disagree: a rest the phone started up to
/// this long after the watch's change still counts as the one changed.
const watchClockSlack = Duration(seconds: 5);

/// A change that reaches the phone later than this is history.
const lateRestChange = Duration(minutes: 2);

/// What a rest changed on the watch at [at] (ending at [endsAt], `null`
/// for Skip) does to the phone's [running] rest of [workoutId] at [now].
///
/// Nothing when no rest of that workout runs, when the rest running began
/// after the change (a newer rest: the next set was logged meanwhile), when
/// the change is old news, or when the ends already agree.
WatchRestChange? watchRestChangeOf({
  required RestTimer? running,
  required String workoutId,
  required DateTime at,
  required DateTime? endsAt,
  required DateTime now,
}) {
  if (running == null || running.workoutId != workoutId) return null;
  if (running.isOver(now) || now.difference(at) > lateRestChange) return null;
  if (running.startedAt.isAfter(at.add(watchClockSlack))) return null;
  if (endsAt == null || !endsAt.isAfter(now)) return const SkipRest();
  final seconds = (endsAt.difference(running.endsAt).inMilliseconds / 1000)
      .round();
  return seconds == 0 ? null : ShiftRest(seconds);
}
