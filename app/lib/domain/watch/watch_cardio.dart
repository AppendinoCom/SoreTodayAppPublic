import '../cardio/cardio_modality.dart';
import '../cardio/cardio_segment.dart';
import '../cardio/heart_zones.dart';
import '../cardio/segment_clock.dart';
import '../model/planned_set.dart';

/// How the watch runs a cardio exercise (W12): the Health workout type and
/// location it starts (docs/WATCH_APP.md §4), and what it shows.
class WatchCardio {
  const WatchCardio({
    required this.modality,
    required this.activity,
    required this.location,
    this.poolLength,
    this.asksEffort = true,
    this.clock,
  });

  /// `CardioModality.id`: `run`, `treadmill`, `swim`…
  final String modality;

  /// The Health activity: `running`, `walking`, `cycling`, `hiit`,
  /// `rowing`, `elliptical`, `stairs`, `mixedCardio`, `swimming`,
  /// `hiking` or `other`.
  final String activity;

  /// `indoor`, `outdoor` (GPS route), or `ask` (walks: outdoor or indoor;
  /// swims: pool or open water), the last choice pre-selected on the watch.
  final String location;

  /// Pool length in metres for a pool swim, when known.
  final int? poolLength;

  /// Whether the end asks "how did it feel" 1–10: not for runs with a pace.
  final bool asksEffort;

  /// The session's clock, one for the phone and the watch, once started
  /// on either (`SegmentClock.toJson`); `null` before.
  final Map<String, Object?>? clock;

  Map<String, Object?> toJson() => {
    'modality': modality,
    'activity': activity,
    'location': location,
    'poolLength': ?poolLength,
    if (!asksEffort) 'asksEffort': false,
    'clock': ?clock,
  };
}

/// The cardio target of one set (segment): its kind, zone and pace, and
/// on a free session's one segment its goal (`none`, `time`, `distance`):
/// the set's time or distance is then a goal to reach, not an end.
class WatchSegment {
  const WatchSegment({
    required this.kind,
    this.zone,
    this.paceFrom,
    this.paceTo,
    this.goal,
    this.zoneTo,
    this.guide,
    this.round,
    this.rounds,
  });

  /// A free session's segment has no target zone: nothing to alert on.
  /// [round] is where it stands in an interval set (`roundOf`).
  factory WatchSegment.of(
    CardioTarget target, {
    ({int round, int rounds})? round,
  }) {
    final span = target.zoneSpan;
    return WatchSegment(
      kind: target.kind.name,
      zone: target.goal == null ? target.zone : null,
      paceFrom: target.paceFrom,
      paceTo: target.paceTo,
      goal: target.goal?.kind.name,
      zoneTo: target.goal == null && span.to != span.from ? span.to : null,
      guide: target.guide?.name,
      round: round?.round,
      rounds: round?.rounds,
    );
  }

  final String kind;
  final int? zone;

  /// Seconds per km, faster end first.
  final double? paceFrom;
  final double? paceTo;

  /// `SessionGoalKind.name` of a free session.
  final String? goal;

  /// The top zone of a target that spans zones (`zone` to it). A watch
  /// build that does not know it keeps to `zone`, the range's low end.
  final int? zoneTo;

  /// `GuidedIntent.name` on every segment of a guided session.
  final String? guide;

  /// The round of an interval set the segment is in, of [rounds]: the
  /// watch's card says `Round 4 of 7`. A rest shares its work's round.
  final int? round;
  final int? rounds;

  Map<String, Object?> toJson() => {
    'kind': kind,
    'zone': ?zone,
    if (paceFrom != null && paceTo != null) 'pace': [paceFrom, paceTo],
    'goal': ?goal,
    'zoneTo': ?zoneTo,
    'guide': ?guide,
    'round': ?round,
    'rounds': ?rounds,
  };
}

/// The Health activity and location of [modality] (§4, the table).
WatchCardio watchCardioOf(
  CardioModality modality, {
  required List<PlannedSet> planned,
  int? poolLength,
  SegmentClock? clock,
}) {
  final (activity, location) = switch (modality) {
    CardioModality.outdoorRun => ('running', 'outdoor'),
    CardioModality.treadmill => ('running', 'indoor'),
    CardioModality.walk => ('walking', 'ask'),
    CardioModality.outdoorCycle => ('cycling', 'outdoor'),
    CardioModality.bike => ('cycling', 'indoor'),
    CardioModality.airBike => ('hiit', 'indoor'),
    CardioModality.rowing => ('rowing', 'indoor'),
    CardioModality.elliptical => ('elliptical', 'indoor'),
    CardioModality.stairClimber => ('stairs', 'indoor'),
    CardioModality.skiErg ||
    CardioModality.jumpRope => ('mixedCardio', 'indoor'),
    CardioModality.swim => ('swimming', 'ask'),
    CardioModality.hike => ('hiking', 'outdoor'),
    CardioModality.other => ('other', 'indoor'),
  };
  final hasPace = planned.any((set) => set.cardio?.hasPace ?? false);
  return WatchCardio(
    modality: modality.id,
    activity: activity,
    location: location,
    poolLength: modality == CardioModality.swim ? poolLength : null,
    asksEffort: !(modality.isRunning && hasPace),
    clock: clock != null && clock.isStarted ? clock.toJson() : null,
  );
}

/// The zones for the watch: the four boundaries.
List<int>? watchZones(HeartZones? zones) => zones?.lowers;
