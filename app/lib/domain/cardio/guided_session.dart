import 'cardio_modality.dart';
import 'cardio_segment.dart';
import 'cardio_session.dart';
import 'guided_intent.dart';

export 'guided_intent.dart';

/// The shortest and longest guided session, in minutes.
const guidedMinMinutes = 5;
const guidedMaxMinutes = 120;

/// The quick durations offered, in minutes.
const guidedQuickMinutes = [10, 15, 20, 30, 45, 60];

/// Intervals need room for repeats: offered only above this many minutes.
const intervalsAboveMinutes = 10;

/// The kind of session [intent] is counted as in the plan and the stats.
CardioSessionType sessionTypeOf(GuidedIntent intent) => switch (intent) {
  GuidedIntent.fatBurn || GuidedIntent.endurance => CardioSessionType.easy,
  GuidedIntent.tempo => CardioSessionType.tempo,
  GuidedIntent.intervals => CardioSessionType.intervals,
};

/// The intents a session of [minutes] can have: intervals only above
/// [intervalsAboveMinutes].
List<GuidedIntent> guidedIntentsFor(int minutes) => [
  for (final intent in GuidedIntent.values)
    if (intent != GuidedIntent.intervals || minutes > intervalsAboveMinutes)
      intent,
];

/// Warm-up and cool-down of a guided session of [minutes], in minutes:
/// 2 + 1 up to 10, 3 + 2 up to 20, 5 + 3 up to 40, 8 + 4 up to 60, and
/// 10 + 5 above.
({int warmUp, int coolDown}) guidedEnds(int minutes) => switch (minutes) {
  <= 10 => (warmUp: 2, coolDown: 1),
  <= 20 => (warmUp: 3, coolDown: 2),
  <= 40 => (warmUp: 5, coolDown: 3),
  <= 60 => (warmUp: 8, coolDown: 4),
  _ => (warmUp: 10, coolDown: 5),
};

/// Time left over below this many minutes goes to the warm-up; from it
/// on, it becomes an easy zone 2 part before the hard work.
const _leadMinutes = 3;

/// A guided session of [intent] on [modality] lasting exactly [minutes]
/// (clamped to [guidedMinMinutes]–[guidedMaxMinutes]): a warm-up, the
/// main part and a cool-down, every segment timed in whole minutes and
/// carrying its zone range and [intent]. Throws an [ArgumentError] for
/// intervals at [intervalsAboveMinutes] or less, where they are not
/// offered.
///
/// [afterLifting]: a block after lifting has no warm-up (the lifting was
/// one), so a short block spends its time in the target range; time
/// left over is easy zone 2 before the main part.
CardioSession buildGuidedSession(
  GuidedIntent intent,
  CardioModality modality, {
  required int minutes,
  bool afterLifting = false,
}) {
  final total = minutes.clamp(guidedMinMinutes, guidedMaxMinutes);
  if (!guidedIntentsFor(total).contains(intent)) {
    throw ArgumentError.value(intent, 'intent', 'not offered at $total min');
  }
  final ends = guidedEnds(total);
  final warmUp = afterLifting ? 0 : ends.warmUp;
  final main = total - warmUp - ends.coolDown;
  final core = _core(intent, main);
  final used = core.fold<int>(0, (sum, part) => sum + part.minutes);
  final left = main - used;
  final lead = left >= _leadMinutes || afterLifting ? left : 0;
  final parts = [
    if (warmUp + left - lead > 0)
      _Part(SegmentKind.warmup, warmUp + left - lead, 1, 2),
    if (lead > 0) _Part(SegmentKind.steady, lead, 2, 2),
    ...core,
    _Part(SegmentKind.cooldown, ends.coolDown, 1, 2),
  ];
  return CardioSession(
    type: sessionTypeOf(intent),
    modality: modality,
    segments: [for (final part in parts) part.segment(intent)],
  );
}

/// One planned part, in minutes and zones, before it becomes a segment.
class _Part {
  const _Part(this.kind, this.minutes, this.zoneFrom, this.zoneTo);

  final SegmentKind kind;
  final int minutes;
  final int zoneFrom;
  final int zoneTo;

  CardioSegment segment(GuidedIntent intent) => CardioSegment(
    seconds: minutes * 60,
    target: CardioTarget(
      kind: kind,
      effort: effortOfZone(zoneFrom),
      zoneTo: zoneTo,
      guide: intent,
    ),
  );
}

/// The main part of [intent] in [main] minutes; it may leave some
/// minutes over, which [buildGuidedSession] places.
List<_Part> _core(GuidedIntent intent, int main) => switch (intent) {
  GuidedIntent.fatBurn || GuidedIntent.endurance => [
    _Part(SegmentKind.steady, main, intent.zoneFrom, intent.zoneTo),
  ],
  GuidedIntent.tempo => _tempo(main),
  GuidedIntent.intervals => _intervals(main),
};

/// Up to 20 minutes one block; above, blocks of 10 minutes with 2 easy
/// minutes between, at most 4 of them.
List<_Part> _tempo(int main) {
  const block = _Part(SegmentKind.work, 10, 3, 4);
  if (main <= 20) return [_Part(SegmentKind.work, main, 3, 4)];
  final count = ((main + 2) ~/ 12).clamp(1, 4);
  return _repeats(count, block, const _Part(SegmentKind.recovery, 2, 1, 2));
}

/// Repeats sized to the time: 1 minute hard and 1 easy for a main part
/// up to 15 minutes, 2 and 2 up to 30, else 4 and 3 (at most 6 of them).
List<_Part> _intervals(int main) {
  final (work, rest, most) = switch (main) {
    <= 15 => (1, 1, 8),
    <= 30 => (2, 2, 8),
    _ => (4, 3, 6),
  };
  final count = ((main + rest) ~/ (work + rest)).clamp(1, most);
  return _repeats(
    count,
    _Part(SegmentKind.work, work, 4, 5),
    _Part(SegmentKind.recovery, rest, 1, 2),
  );
}

List<_Part> _repeats(int count, _Part work, _Part rest) => [
  for (var i = 0; i < count; i++) ...[work, if (i < count - 1) rest],
];

/// The effort that stands for [zone]: the inverse of [zoneOfEffort].
int effortOfZone(int zone) => switch (zone) {
  <= 1 => 2,
  2 => 4,
  3 => 6,
  4 => 7,
  _ => 9,
};
