import 'cardio_block.dart';
import 'cardio_modality.dart';
import 'cardio_segment.dart';
import 'cardio_session.dart';
import 'guided_session.dart';

/// What a built session starts from. A template only fills in blocks;
/// every block stays editable, and a session is never bound to it.
enum CardioTemplate {
  easy,
  fatBurn,
  tempo,
  intervals,
  hiit,
  runWalk,
  custom;

  static CardioTemplate? ofName(String? name) {
    for (final template in values) {
      if (template.name == name) return template;
    }
    return null;
  }

  /// The guided intent its blocks carry (what the session is for);
  /// `null` for a template that is no guided intent.
  GuidedIntent? get intent => switch (this) {
    easy => GuidedIntent.endurance,
    fatBurn => GuidedIntent.fatBurn,
    tempo => GuidedIntent.tempo,
    intervals => GuidedIntent.intervals,
    hiit || runWalk || custom => null,
  };

  /// Whether it is hard work, named as such on a day Readiness is low.
  bool get isHard => this == tempo || this == intervals || this == hiit;

  /// The template of a stored guided [intent].
  static CardioTemplate ofIntent(GuidedIntent intent) => switch (intent) {
    GuidedIntent.fatBurn => fatBurn,
    GuidedIntent.endurance => easy,
    GuidedIntent.tempo => tempo,
    GuidedIntent.intervals => intervals,
  };
}

/// The minutes a template is laid out over when nothing else says.
const templateMinutes = 30;

/// A target of zones [from] to [to], of [kind]: the effort of [from]
/// and the span up to [to].
CardioTarget zoneTarget(
  SegmentKind kind,
  int from,
  int to, {
  GuidedIntent? guide,
}) => CardioTarget(
  kind: kind,
  effort: effortOfZone(from),
  zoneTo: to,
  guide: guide,
);

CardioSegment _timed(SegmentKind kind, int seconds, int from, int to) =>
    CardioSegment(seconds: seconds, target: zoneTarget(kind, from, to));

/// A new warm-up, steady part or cool-down as *Add block* gives it.
StepBlock newStepBlock(SegmentKind kind) => StepBlock(switch (kind) {
  SegmentKind.warmup => _timed(kind, 300, 1, 2),
  SegmentKind.cooldown => _timed(kind, 300, 1, 2),
  _ => _timed(SegmentKind.steady, 600, 2, 2),
});

/// A new interval set: 0:30 hard (zones 4–5) and 0:30 easy (zones 1–2),
/// 8 rounds, no rest after the last.
IntervalBlock newIntervalBlock() => IntervalBlock(
  work: _timed(SegmentKind.work, 30, 4, 5),
  rest: _timed(SegmentKind.recovery, 30, 1, 2),
  rounds: 8,
);

/// The blocks [template] fills in for about [minutes] on [modality]. The
/// guided intents lay out as the guided sessions did (warm-up, main
/// part, cool-down sized to the time); HIIT, run/walk and custom have a
/// fixed shape the lifter sizes.
List<CardioBlock> templateBlocks(
  CardioTemplate template,
  CardioModality modality, {
  int minutes = templateMinutes,
}) {
  final intent = template.intent;
  if (intent != null) {
    final total = intent == GuidedIntent.intervals
        ? minutes.clamp(intervalsAboveMinutes + 1, guidedMaxMinutes)
        : minutes;
    return blocksOfSegments(
      buildGuidedSession(intent, modality, minutes: total).segments,
    );
  }
  return switch (template) {
    CardioTemplate.hiit => [
      newStepBlock(SegmentKind.warmup),
      IntervalBlock(
        work: _timed(SegmentKind.work, 20, 5, 5),
        rest: _timed(SegmentKind.recovery, 40, 1, 2),
        rounds: 10,
      ),
      StepBlock(_timed(SegmentKind.cooldown, 180, 1, 2)),
    ],
    CardioTemplate.runWalk => [
      StepBlock(_timed(SegmentKind.warmup, 300, 1, 1)),
      IntervalBlock(
        work: _timed(SegmentKind.work, 60, 2, 3),
        rest: _timed(SegmentKind.recovery, 90, 1, 1),
        rounds: 8,
      ),
      StepBlock(_timed(SegmentKind.cooldown, 300, 1, 1)),
    ],
    _ => [
      newStepBlock(SegmentKind.warmup),
      StepBlock(_timed(SegmentKind.steady, 1200, 2, 2)),
      newStepBlock(SegmentKind.cooldown),
    ],
  };
}

/// The kind of session [blocks] built from [template] count as in the
/// plan and the stats: the template's, and for a custom one what its
/// hardest block is (interval sets: intervals, a hard steady part: tempo,
/// otherwise easy).
CardioSessionType builtSessionType(
  CardioTemplate template,
  List<CardioBlock> blocks,
) => switch (template) {
  CardioTemplate.easy || CardioTemplate.fatBurn => CardioSessionType.easy,
  CardioTemplate.tempo => CardioSessionType.tempo,
  CardioTemplate.intervals => CardioSessionType.intervals,
  CardioTemplate.hiit => CardioSessionType.hiit,
  CardioTemplate.runWalk => CardioSessionType.runWalk,
  CardioTemplate.custom =>
    blocks.any((b) => b is IntervalBlock)
        ? CardioSessionType.intervals
        : blocks.any((b) => b is StepBlock && b.segment.target.zone >= 3)
        ? CardioSessionType.tempo
        : CardioSessionType.easy,
};

/// The session [blocks] make on [modality].
CardioSession builtSession(
  CardioTemplate template,
  CardioModality modality,
  List<CardioBlock> blocks,
) => CardioSession(
  type: builtSessionType(template, blocks),
  modality: modality,
  segments: segmentsOfBlocks(blocks),
);

/// Whether [blocks] can be started: at least one block, every part with a
/// time or a distance.
bool canRunBlocks(List<CardioBlock> blocks) =>
    blocks.isNotEmpty &&
    segmentsOfBlocks(blocks)
        .every((s) => (s.seconds ?? 0) > 0 || (s.meters ?? 0) > 0);
