import '../model/planned_set.dart';
import '../workout_sheet/set_entry.dart';
import 'cardio_clock_sync.dart';
import 'cardio_metrics.dart';
import 'cardio_segment.dart';
import 'free_session.dart';
import 'zone_live.dart';

/// The one segment the full-screen view runs for a plain cardio exercise
/// (sets of time and distance, no planned session): open, steady, ended
/// by Finish.
const openLiveSegment = CardioSegment(
  target: CardioTarget(kind: SegmentKind.steady, effort: freeSessionEffort),
);

/// The segments the full-screen view runs for a cardio exercise planned
/// as [planned] (extras left out): its session's segments when it has a
/// timer ([timedSegmentsOf]), else one open segment, so any cardio
/// exercise can go full screen.
List<CardioSegment> liveSegmentsOf(List<PlannedSet?> planned) =>
    timedSegmentsOf(planned) ?? const [openLiveSegment];

/// Whether a cardio exercise planned as [planned] runs full screen as an
/// open session: it has no timer of its own on the workout card, so what
/// the session comes to is logged on its next open set.
bool runsOpenLive(List<PlannedSet?> planned) =>
    timedSegmentsOf(planned) == null;

/// The set an open session is logged on: the first not logged yet;
/// `null` when every set is.
int? openSessionLine(List<bool> logged) {
  final index = logged.indexOf(false);
  return index < 0 ? null : index;
}

/// What an open session of [seconds] comes to as a set: its time, the
/// distance a device measured ([meters], whole metres), and the heart
/// rate over it from the phone's count ([tracker]) or else from a strap's
/// tally ([strap]).
SetEntry openSessionEntry({
  required int seconds,
  num? meters,
  ZoneTracker? tracker,
  CardioMetrics? strap,
}) {
  final counted = tracker?.average == null
      ? null
      : CardioMetrics(
          heartRate: tracker!.average,
          zoneSeconds: [for (final s in tracker.zoneSeconds) s.round()],
        );
  final heart = counted ?? strap;
  return SetEntry(
    seconds: seconds < 1 ? 1 : seconds,
    meters: meters == null || meters < 1 ? null : meters.round(),
    cardio: heart,
  );
}
