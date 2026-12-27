import 'cardio_segment.dart';
import 'live_phase.dart';
import 'segment_clock.dart';

/// What a session's phases tell the lifter at a tick.
sealed class PhaseCue {
  const PhaseCue();
}

/// A second of the countdown to the next phase: 3, 2, 1.
class PhaseCountdown extends PhaseCue {
  const PhaseCountdown(this.seconds);

  final int seconds;

  @override
  bool operator ==(Object other) =>
      other is PhaseCountdown && other.seconds == seconds;

  @override
  int get hashCode => seconds.hashCode;
}

/// The session moved on to the phase [index], of [kind].
class PhaseChanged extends PhaseCue {
  const PhaseChanged(this.index, this.kind);

  final int index;
  final SegmentKind kind;

  @override
  bool operator ==(Object other) =>
      other is PhaseChanged && other.index == index && other.kind == kind;

  @override
  int get hashCode => Object.hash(index, kind);
}

/// Follows a session of several phases tick by tick and says when to cue:
/// each second of the countdown once, and the change of phase once,
/// however the change came (time up, Next here or on the watch). The
/// first look only takes note: opening the view mid-phase cues nothing.
/// Immutable; time is passed in.
class PhaseCueWatch {
  const PhaseCueWatch({this.index, this.counted});

  /// The phase at the last look; `null` before one.
  final int? index;

  /// The countdown second cued last in that phase.
  final int? counted;

  ({PhaseCueWatch watch, List<PhaseCue> cues}) step(
    SegmentClock clock,
    DateTime now,
  ) {
    final settled = clock.settle(now);
    final seen = index;
    if (!settled.isStarted || settled.segments.length < 2) {
      return (watch: PhaseCueWatch(index: settled.index), cues: const []);
    }
    final moved = seen != null && settled.index > seen;
    final current = settled.current;
    final cues = <PhaseCue>[
      if (moved && current != null) PhaseChanged(settled.index, current.kind),
    ];
    var counted = moved ? null : this.counted;
    final countdown = settled.isRunning
        ? livePhaseOf(settled, now)?.countdown
        : null;
    if (seen != null && countdown != null && countdown != counted) {
      cues.add(PhaseCountdown(countdown));
      counted = countdown;
    } else if (countdown == null && settled.isRunning) {
      // Out of the countdown again: the phase was started over.
      counted = null;
    }
    return (
      watch: PhaseCueWatch(index: settled.index, counted: counted),
      cues: cues,
    );
  }
}
