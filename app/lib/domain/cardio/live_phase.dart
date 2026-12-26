import 'cardio_block.dart';
import 'cardio_plan.dart';
import 'cardio_segment.dart';
import 'segment_clock.dart';

/// How many seconds before a timed phase ends the live view counts down.
const phaseCountdownSeconds = 3;

/// Where one phase of a session stands on the timeline.
enum PhaseState { done, current, upcoming }

/// One phase as the timeline draws it: its kind, its share of the planned
/// session and whether it is done, on or still to come.
typedef TimelinePhase = ({SegmentKind kind, double share, PhaseState state});

/// Where a session with phases (warm-up, work, recovery, cool-down) is
/// now, as the live view shows it at a glance: the phase on, the time
/// left in it, how far through it is, the phase after it and the whole
/// session as a timeline with the position marked.
class LivePhase {
  const LivePhase({
    required this.index,
    required this.count,
    required this.current,
    required this.left,
    required this.progress,
    required this.next,
    required this.timeline,
    required this.position,
    required this.toGo,
    this.isRunWalk = false,
    this.round,
  });

  /// The phase on (0-based) and how many there are.
  final int index;
  final int count;
  final CardioSegment current;

  /// Seconds left in the phase; `null` when it ends on distance or by hand.
  final int? left;

  /// How far through the phase, 0–1; `null` when it has no time.
  final double? progress;

  /// The phase after this one; `null` on the last.
  final CardioSegment? next;

  final List<TimelinePhase> timeline;

  /// Where the session is on [timeline], 0–1.
  final double position;

  /// Seconds of the session still to go: what is left of this phase and
  /// the planned length of the ones after it (a distance at its pace).
  final int toGo;

  /// Whether the session is a run/walk: its parts are called run and walk.
  final bool isRunWalk;

  /// The round of an interval set the phase is in (`roundOf`); `null`
  /// outside one.
  final ({int round, int rounds})? round;

  /// The seconds of the countdown to the next phase (3, 2, 1), `null`
  /// outside it. The last phase has none: it ends the session.
  int? get countdown {
    final left = this.left;
    if (next == null || left == null) return null;
    return left > 0 && left <= phaseCountdownSeconds ? left : null;
  }
}

/// The phase [clock] is on at [now]; `null` before a session of several
/// phases started, once it is over, and for a session of one phase (it
/// has nothing to tell apart).
LivePhase? livePhaseOf(SegmentClock? clock, DateTime now) {
  if (clock == null || clock.segments.length < 2) return null;
  final settled = clock.settle(now);
  final current = settled.current;
  if (current == null) return null;
  final seconds = current.seconds;
  final inPhase = settled.isStarted ? settled.inSegment(now) : 0;
  final left = seconds == null
      ? null
      : (seconds - inPhase).clamp(0, seconds).toInt();
  final segments = settled.segments;
  final lengths = [for (final s in segments) _length(s)];
  final total = lengths.fold<double>(0, (a, b) => a + b);
  final progress = seconds == null || seconds == 0
      ? null
      : (inPhase / seconds).clamp(0.0, 1.0);
  final before = lengths.take(settled.index).fold<double>(0, (a, b) => a + b);
  return LivePhase(
    index: settled.index,
    count: segments.length,
    current: current,
    left: left,
    progress: progress,
    next: settled.index + 1 < segments.length
        ? segments[settled.index + 1]
        : null,
    timeline: [
      for (final (i, segment) in segments.indexed)
        (
          kind: segment.kind,
          share: total == 0 ? 1 / segments.length : lengths[i] / total,
          state: i < settled.index
              ? PhaseState.done
              : i == settled.index
              ? PhaseState.current
              : PhaseState.upcoming,
        ),
    ],
    isRunWalk: isRunWalkPlan(segments),
    round: roundOf(segments, settled.index),
    toGo:
        (left ?? lengths[settled.index].round()) +
        lengths
            .skip(settled.index + 1)
            .fold<double>(0, (a, b) => a + b)
            .round(),
    position: total == 0
        ? settled.index / segments.length
        : ((before + lengths[settled.index] * (progress ?? 0)) / total).clamp(
            0.0,
            1.0,
          ),
  );
}

/// A phase's planned length for the timeline: its time, or its distance
/// at its pace, or a minute for one ended by hand.
double _length(CardioSegment segment) {
  final estimate = segment.estimatedSeconds();
  return (estimate > 0 ? estimate : 60).toDouble();
}
