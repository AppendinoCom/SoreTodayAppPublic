import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/cardio/cardio_segment.dart';
import 'gps/gps_sessions.dart';
import 'segment_clocks.dart';

/// Pause, resume, restart of a segment and finish of a session's clock
/// (and its GPS route), the same from the workout card and the live view.
/// The clock goes to the watch with the next state, so the watch follows.
class SessionControls {
  const SessionControls(this._ref, this.key, this.segments);

  final WidgetRef _ref;

  /// `workoutId/exercise key`.
  final String key;
  final List<CardioSegment> segments;

  SegmentClocks get _clocks => _ref.read(segmentClocksProvider.notifier);

  void start() => _clocks.start(key, segments);

  void pause() {
    _clocks.pause(key, segments);
    _ref.read(gpsSessionsProvider.notifier).pause(key);
  }

  void resume() {
    _clocks.resume(key, segments);
    _ref.read(gpsSessionsProvider.notifier).resume(key);
  }

  void next() => _clocks.skip(key, segments);

  /// Starts the segment on over, its GPS distance too; gives back what
  /// takes that back. That works after the screen it came from closed.
  void Function() restart() {
    final undoClock = _clocks.restart(key, segments);
    final undoGps = _ref.read(gpsSessionsProvider.notifier).restartSegment(key);
    return () {
      undoClock();
      undoGps();
    };
  }

  /// Ends the whole session now; the workout card logs what it came to.
  void finish() => _clocks.end(key, segments);
}
