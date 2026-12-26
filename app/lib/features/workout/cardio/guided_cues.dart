import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/cardio/heart_zones.dart';
import '../../../domain/cardio/phase_cues.dart';
import '../../../domain/cardio/segment_clock.dart';
import '../../../domain/cardio/target_range.dart';
import '../../../domain/rest/beep_audio.dart';
import '../../../domain/rest/rest_timer.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../cardio/cardio.dart';
import '../rest/rest_signals.dart';
import '../watch/watch_live_view.dart';
import 'phase_signals.dart';
import 'live_heart.dart';

/// Where a guided session stands now: its segment, the time left in it,
/// its range and where the heart rate is against it. `null` when the
/// session is not guided or not on a segment.
typedef GuidedNow = ({
  CardioSegment segment,
  int? left,
  TargetRange range,
  RangePosition? position,
});

/// [GuidedNow] of [clock] at [now] with the heart rate [bpm], the
/// range told from [zones] (`guideZonesProvider`).
GuidedNow? guidedNowOf(
  SegmentClock? clock,
  DateTime now, {
  required int? bpm,
  required HeartZones? zones,
}) {
  // Looked at late, a timed segment whose time is up is over already.
  final settled = clock?.settle(now);
  final segment = settled?.current;
  if (settled == null || segment == null || segment.target.guide == null) {
    return null;
  }
  final range = rangeOfTarget(segment.target, zones);
  return (
    segment: segment,
    left: settled.isStarted ? settled.left(now) : segment.seconds,
    range: range,
    position: switch (range) {
      BpmRange() when bpm != null => range.positionOf(bpm),
      _ => null,
    },
  );
}

/// Tells the lifter when a session of several phases counts down to and
/// moves on to its next phase ([PhaseCueWatch], [signalPhaseCue]), and,
/// in a guided session, when the heart rate has been out of the range a
/// while ([RangeWatch]), the way the rest timer tells its end. The change
/// of phase is told on the phone even while a watch runs the session
/// (the watch cues on the wrist too); the range is left to the watch
/// then. Shows nothing itself.
class GuidedCues extends ConsumerStatefulWidget {
  const GuidedCues({
    required this.workoutId,
    required this.clockKey,
    required this.segments,
    super.key,
  });

  final String workoutId;
  final String clockKey;
  final List<CardioSegment> segments;

  @override
  ConsumerState<GuidedCues> createState() => _GuidedCuesState();
}

class _GuidedCuesState extends ConsumerState<GuidedCues> {
  Timer? _ticker;
  RangeWatch _watch = const RangeWatch();
  PhaseCueWatch _phases = const PhaseCueWatch();
  int? _index;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final clock = ref
        .read(segmentClocksProvider.notifier)
        .of(widget.clockKey, widget.segments);
    final now = ref.read(clockProvider)();
    final phases = _phases.step(clock, now);
    _phases = phases.watch;
    for (final cue in phases.cues) {
      signalPhaseCue(ref, cue);
    }
    if (!clock.isRunning) return;
    final moved = _index != null && clock.index != _index;
    if (moved) _watch = const RangeWatch();
    _index = clock.index;
    final guided = guidedNowOf(
      clock,
      now,
      bpm: liveHeartReading(ref)?.bpm,
      zones: ref.read(guideZonesProvider),
    );
    final step = _watch.step(
      guided?.position,
      now,
      inSegment: Duration(seconds: clock.inSegment(now)),
    );
    _watch = step.watch;
    if (_watchRuns(now)) return;
    if (!moved && step.cue != null) _signal(RestBeep.lastTick);
  }

  bool _watchRuns(DateTime now) {
    final live = ref.read(watchLiveProvider).value;
    return live != null &&
        live.workoutId == widget.workoutId &&
        live.isFreshAt(now);
  }

  void _signal(RestBeep beep) {
    final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
    final signals = ref.read(restSignalsProvider);
    if (prefs.timerBeep != TimerBeep.off) {
      final audio = beepAudioFor(lowerOthers: prefs.timerLowersAudio);
      unawaited(signals.beep(beep, audio));
    }
    if (prefs.timerVibration) unawaited(signals.vibrate());
  }

  @override
  Widget build(BuildContext context) {
    // Listened to so the clocks and the watch's readings stay loaded.
    ref.watch(segmentClocksProvider);
    ref.watch(watchLiveProvider);
    return const SizedBox.shrink();
  }
}
