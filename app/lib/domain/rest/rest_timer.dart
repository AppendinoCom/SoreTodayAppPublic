import '../model/planned_set.dart';
import '../settings/app_prefs.dart';
import 'rest_rules.dart';

/// The set a rest follows, so the rest actually taken can be written down
/// with it.
class RestOrigin {
  const RestOrigin({
    required this.workoutId,
    required this.exerciseId,
    required this.type,
    required this.index,
    this.slotId,
  });

  final String workoutId;
  final String exerciseId;
  final String? slotId;
  final SetType type;
  final int index;
}

/// A running rest. It knows the moment it ends, not a count: whoever looks
/// at it asks with the current time, so it stays right through a locked
/// phone or a screen left and come back to.
class RestTimer {
  const RestTimer({
    required this.startedAt,
    required this.endsAt,
    required this.kind,
    this.exerciseName,
    this.workoutId,
    this.origin,
  });

  factory RestTimer.start(
    RestPlan plan, {
    required DateTime now,
    String? exerciseName,
    String? workoutId,
    RestOrigin? origin,
  }) => RestTimer(
    startedAt: now,
    endsAt: now.add(Duration(seconds: plan.seconds)),
    kind: plan.kind,
    exerciseName: exerciseName,
    workoutId: workoutId,
    origin: origin,
  );

  final DateTime startedAt;
  final DateTime endsAt;
  final RestKind kind;

  /// The exercise the rest belongs to, for the card and the notification.
  final String? exerciseName;

  /// The workout it was started in.
  final String? workoutId;

  /// The set it follows; `null` for a timer started by hand.
  final RestOrigin? origin;

  Duration get total => endsAt.difference(startedAt);

  Duration remaining(DateTime now) {
    final left = endsAt.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  /// Whole seconds left, a started second counting in full: 0 only once
  /// the rest is over.
  int secondsLeft(DateTime now) =>
      (remaining(now).inMilliseconds / 1000).ceil();

  bool isOver(DateTime now) => !now.isBefore(endsAt);

  /// How much of the rest is behind, from 0 to 1.
  double progress(DateTime now) {
    final all = total.inMilliseconds;
    if (all <= 0) return 1;
    return (now.difference(startedAt).inMilliseconds / all).clamp(0, 1);
  }

  /// Seconds rested so far.
  int elapsedSeconds(DateTime now) {
    final elapsed = now.difference(startedAt).inSeconds;
    return elapsed < 0 ? 0 : elapsed;
  }

  /// The same rest started and ending [by] later: what was left of it is
  /// left still, as after a pause of its workout.
  RestTimer movedBy(Duration by) => RestTimer(
    startedAt: startedAt.add(by),
    endsAt: endsAt.add(by),
    kind: kind,
    exerciseName: exerciseName,
    workoutId: workoutId,
    origin: origin,
  );

  /// The same rest ending [seconds] later (earlier when negative), but not
  /// before [now].
  RestTimer shifted(int seconds, {required DateTime now}) {
    final shifted = endsAt.add(Duration(seconds: seconds));
    return RestTimer(
      startedAt: startedAt,
      endsAt: shifted.isBefore(now) ? now : shifted,
      kind: kind,
      exerciseName: exerciseName,
      workoutId: workoutId,
      origin: origin,
    );
  }
}

/// The sounds of a rest running out.
enum RestBeep { tick, lastTick, end }

/// The sound due when [secondsLeft] whole seconds remain: ticks through
/// the last five or ten seconds (higher for the last three) and a final
/// beep at zero, as [setting] allows.
RestBeep? beepFor(TimerBeep setting, int secondsLeft) {
  if (setting == TimerBeep.off || secondsLeft < 0) return null;
  if (secondsLeft == 0) return RestBeep.end;
  final countdown = switch (setting) {
    TimerBeep.last5 => 5,
    TimerBeep.last10 => 10,
    TimerBeep.off || TimerBeep.end => 0,
  };
  if (secondsLeft > countdown) return null;
  return secondsLeft <= 3 ? RestBeep.lastTick : RestBeep.tick;
}

/// How a running rest shows.
enum RestDisplay { card, mini }

/// How long an automatic timer stays a card before it shrinks.
const automaticCardTime = Duration(seconds: 15);

/// The form the timer takes. The lifter's own [choice] (a tap to shrink or
/// expand) wins; otherwise the style decides: `normal` is a card, `mini` a
/// circle, `automatic` a card that shrinks after 15 s and while something
/// covers the screen ([isCovered]: a sheet or the keyboard).
RestDisplay restDisplay(
  TimerStyle style, {
  required Duration shownFor,
  required bool isCovered,
  RestDisplay? choice,
}) {
  if (choice != null) return choice;
  return switch (style) {
    TimerStyle.normal => RestDisplay.card,
    TimerStyle.mini => RestDisplay.mini,
    TimerStyle.automatic =>
      isCovered || shownFor >= automaticCardTime
          ? RestDisplay.mini
          : RestDisplay.card,
  };
}

/// The rest actually taken after a set: from the start of its timer to
/// [until], the next set or the end of the timer. `null` when that is too
/// long to have been a rest (the lifter walked away).
int? restTaken(RestTimer timer, DateTime until) {
  final seconds = until.difference(timer.startedAt).inSeconds;
  return seconds < 0 || seconds > maxRestTakenSeconds ? null : seconds;
}

const maxRestTakenSeconds = 30 * 60;
