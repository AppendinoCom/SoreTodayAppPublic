import 'cardio_modality.dart';
import 'cardio_paces.dart';
import 'cardio_segment.dart';
import 'cardio_session.dart';
import 'run_walk.dart';

/// What a running week is aimed at.
enum RunFocus {
  /// Fitness without a race in mind.
  keepFit,

  /// From walking to running 30 minutes, with walking breaks at first.
  beginner,
  fiveK,
  tenK;

  static RunFocus ofName(String? name) =>
      values.firstWhere((f) => f.name == name, orElse: () => keepFit);
}

typedef _Range = ({double from, double to});

/// A [type] session on [modality] of about [minutes]: warm-up, the main
/// part and a cool-down. Paces are set where [paces] is given and the
/// modality has a pace; otherwise effort alone. [focus] shapes running
/// intervals; [runWalkStage] picks the step of a beginner's run/walk.
CardioSession buildSession(
  CardioSessionType type,
  CardioModality modality, {
  required int minutes,
  CardioPaces? paces,
  RunFocus focus = RunFocus.keepFit,
  int runWalkStage = 0,
}) {
  final p = modality.paceStyle == PaceStyle.none ? null : paces;
  final total = minutes.clamp(5, 240) * 60;
  final segments = switch (type) {
    CardioSessionType.easy => _steady(total, 4, p?.easy, warmUp: 300),
    CardioSessionType.long => _steady(total, 4, p?.long, warmUp: 300),
    CardioSessionType.recoveryWalk => [_part(SegmentKind.steady, 2, total)],
    CardioSessionType.tempo when modality == CardioModality.swim && p != null =>
      _swimRepeats(total, p, meters: 400, rest: 30, effort: 7, pace: p.tempo),
    CardioSessionType.intervals
        when modality == CardioModality.swim && p != null =>
      _swimRepeats(
        total,
        p,
        meters: 100,
        rest: 20,
        effort: 8,
        pace: p.interval,
      ),
    CardioSessionType.tempo => _tempo(total, p),
    CardioSessionType.intervals => _intervals(total, modality, p, focus),
    CardioSessionType.hills => _hills(total, modality, p),
    CardioSessionType.hiit => _hiit(total),
    CardioSessionType.runWalk => runWalkSegments(runWalkStage),
  };
  return CardioSession(type: type, modality: modality, segments: segments);
}

CardioSegment _part(
  SegmentKind kind,
  int effort,
  int? seconds, {
  num? meters,
  _Range? pace,
  double? incline,
}) => CardioSegment(
  seconds: seconds,
  meters: meters,
  target: CardioTarget(
    kind: kind,
    effort: effort,
    paceFrom: pace?.from,
    paceTo: pace?.to,
    incline: incline,
  ),
);

/// The warm-up and cool-down around a hard main part, in seconds: shorter
/// when there is little time.
({int warmUp, int coolDown}) _ends(int total) =>
    total >= 1800 ? (warmUp: 600, coolDown: 300) : (warmUp: 300, coolDown: 180);

List<CardioSegment> _steady(
  int total,
  int effort,
  _Range? pace, {
  required int warmUp,
}) {
  if (total <= warmUp * 2) return [_part(SegmentKind.steady, effort, total)];
  return [
    _part(SegmentKind.warmup, 3, warmUp),
    _part(SegmentKind.steady, effort, total - warmUp, pace: pace),
  ];
}

List<CardioSegment> _wrapped(int total, List<CardioSegment> main) {
  final ends = _ends(total);
  return [
    _part(SegmentKind.warmup, 3, ends.warmUp),
    ...main,
    _part(SegmentKind.cooldown, 2, ends.coolDown),
  ];
}

int _mainOf(int total) {
  final ends = _ends(total);
  return total - ends.warmUp - ends.coolDown;
}

List<CardioSegment> _tempo(int total, CardioPaces? paces) {
  final main = _mainOf(total);
  if (main <= 1500) {
    return _wrapped(total, [
      _part(SegmentKind.work, 7, main, pace: paces?.tempo),
    ]);
  }
  // Two blocks with an easy break are easier to hold than one long one.
  final block = (main - 120) ~/ 2;
  return _wrapped(total, [
    _part(SegmentKind.work, 7, block, pace: paces?.tempo),
    _part(SegmentKind.recovery, 3, 120),
    _part(SegmentKind.work, 7, block, pace: paces?.tempo),
  ]);
}

/// [count] repeats of [work], each but the last followed by [rest].
List<CardioSegment> _repeats(
  int count,
  CardioSegment work,
  CardioSegment rest,
) => [
  for (var i = 0; i < count; i++) ...[work, if (i < count - 1) rest],
];

List<CardioSegment> _intervals(
  int total,
  CardioModality modality,
  CardioPaces? paces,
  RunFocus focus,
) {
  final main = _mainOf(total);
  if (modality.isRunning && paces != null && focus != RunFocus.beginner) {
    final long = focus == RunFocus.tenK;
    final meters = long ? 1000 : 400;
    final rest = long ? 120 : 90;
    final repSeconds = paces.interval.to * meters / 1000;
    final count = (main / (repSeconds + rest)).floor().clamp(3, long ? 6 : 10);
    return _wrapped(
      total,
      _repeats(
        count,
        _part(SegmentKind.work, 8, null, meters: meters, pace: paces.interval),
        _part(SegmentKind.recovery, 2, rest),
      ),
    );
  }
  final count = (main / 120).floor().clamp(4, 10);
  return _wrapped(
    total,
    _repeats(
      count,
      _part(SegmentKind.work, 8, 60),
      _part(SegmentKind.recovery, 3, 60),
    ),
  );
}

/// A swim of repeats by distance: an easy warm-up and cool-down by time,
/// and between them as many [meters] repeats at [pace] with [rest]
/// seconds at the wall as fit, 3 to 16 of them.
List<CardioSegment> _swimRepeats(
  int total,
  CardioPaces paces, {
  required int meters,
  required int rest,
  required int effort,
  required _Range pace,
}) {
  final repSeconds = pace.to * meters / 1000;
  final count = (_mainOf(total) / (repSeconds + rest)).floor().clamp(3, 16);
  return _wrapped(
    total,
    _repeats(
      count,
      _part(SegmentKind.work, effort, null, meters: meters, pace: pace),
      _part(SegmentKind.recovery, 1, rest),
    ),
  );
}

List<CardioSegment> _hills(
  int total,
  CardioModality modality,
  CardioPaces? paces,
) {
  final onTreadmill =
      modality == CardioModality.treadmill || modality == CardioModality.walk;
  final rest = onTreadmill ? 120 : 90;
  final count = (_mainOf(total) / (60 + rest)).floor().clamp(4, 8);
  return _wrapped(
    total,
    _repeats(
      count,
      _part(SegmentKind.work, 8, 60, incline: onTreadmill ? 6 : null),
      _part(SegmentKind.recovery, 3, rest, incline: onTreadmill ? 1 : null),
    ),
  );
}

List<CardioSegment> _hiit(int total) {
  final count = (_mainOf(total) / 60).floor().clamp(6, 12);
  return _wrapped(
    total,
    _repeats(
      count,
      _part(SegmentKind.work, 9, 20),
      _part(SegmentKind.recovery, 2, 40),
    ),
  );
}
