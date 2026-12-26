import 'guided_intent.dart';
import 'session_goal.dart';

/// The part a segment plays in a session.
enum SegmentKind {
  warmup,

  /// Even, sustained work: an easy run, a long ride, a tempo block.
  steady,

  /// A hard repeat of an interval session.
  work,

  /// The easy part between two repeats.
  recovery,
  cooldown;

  static SegmentKind ofName(String? name) =>
      values.firstWhere((kind) => kind.name == name, orElse: () => steady);

  bool get isHard => this == work;
}

/// The heart-rate zone (1 to 5) that goes with an effort of 1 to 10.
int zoneOfEffort(int effort) => switch (effort) {
  <= 3 => 1,
  <= 5 => 2,
  6 => 3,
  <= 8 => 4,
  _ => 5,
};

/// How hard a segment is meant to be: always an effort of 1 to 10 (and
/// the heart-rate zone it stands for), a pace range when the lifter's own
/// results give one, and an incline on a treadmill.
class CardioTarget {
  const CardioTarget({
    required this.kind,
    required this.effort,
    this.paceFrom,
    this.paceTo,
    this.incline,
    this.goal,
    this.zoneTo,
    this.guide,
    this.block,
  });

  factory CardioTarget.fromJson(Map<String, Object?> json) {
    final pace = (json['pace'] as List<Object?>?)?.cast<num>();
    return CardioTarget(
      kind: SegmentKind.ofName(json['kind'] as String?),
      effort: (json['effort'] as num?)?.round() ?? 5,
      paceFrom: pace?.first.toDouble(),
      paceTo: pace?.last.toDouble(),
      incline: (json['incline'] as num?)?.toDouble(),
      goal: SessionGoal.fromJson(json['goal']),
      zoneTo: (json['zoneTo'] as num?)?.round(),
      guide: GuidedIntent.ofName(json['guide'] as String?),
      block: (json['block'] as num?)?.round(),
    );
  }

  final SegmentKind kind;

  /// 1 (very easy) to 10 (all out).
  final int effort;

  /// Seconds per kilometre, the faster end first; `null` without a pace.
  final double? paceFrom;
  final double? paceTo;

  /// Treadmill grade in percent.
  final double? incline;

  /// Set on the one segment of a session the lifter started freely: what
  /// it runs towards. Such a segment never ends by itself, not even when
  /// the goal is reached; its time or distance is the goal's.
  final SessionGoal? goal;

  /// The top zone of a target that spans zones ([zone] to it); `null`
  /// for the one zone of [effort].
  final int? zoneTo;

  /// Set on every segment of a guided session: what it is for.
  final GuidedIntent? guide;

  /// Set on every part of an interval set (`cardio_block.dart`): the same
  /// number on its work and rest parts, a different one per set, so the
  /// set reads back as work, rest and rounds. `null` outside one.
  final int? block;

  int get zone => zoneOfEffort(effort);

  /// Whether the segment asks to stay in a range the live view follows: a
  /// guided segment, or one with a zone span of its own.
  bool get followsRange => guide != null || zoneTo != null;

  CardioTarget copyWith({
    SegmentKind? kind,
    int? effort,
    int? zoneTo,
    GuidedIntent? guide,
    int? block,
    bool clearBlock = false,
    bool clearGuide = false,
  }) => CardioTarget(
    kind: kind ?? this.kind,
    effort: effort ?? this.effort,
    paceFrom: paceFrom,
    paceTo: paceTo,
    incline: incline,
    goal: goal,
    zoneTo: zoneTo ?? this.zoneTo,
    guide: clearGuide ? null : guide ?? this.guide,
    block: clearBlock ? null : block ?? this.block,
  );

  /// The zones to stay in: [zone] up to [zoneTo], never below [zone].
  ({int from, int to}) get zoneSpan {
    final top = zoneTo;
    return (from: zone, to: top == null || top < zone ? zone : top.clamp(1, 5));
  }

  bool get hasPace => paceFrom != null && paceTo != null;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'effort': effort,
    if (hasPace) 'pace': [_round(paceFrom!), _round(paceTo!)],
    'incline': ?incline,
    'goal': ?goal?.toJson(),
    'zoneTo': ?zoneTo,
    'guide': ?guide?.name,
    'block': ?block,
  };

  @override
  bool operator ==(Object other) =>
      other is CardioTarget &&
      other.kind == kind &&
      other.effort == effort &&
      other.paceFrom == paceFrom &&
      other.paceTo == paceTo &&
      other.incline == incline &&
      other.goal == goal &&
      other.zoneTo == zoneTo &&
      other.guide == guide &&
      other.block == block;

  @override
  int get hashCode => Object.hash(
    kind,
    effort,
    paceFrom,
    paceTo,
    incline,
    goal,
    zoneTo,
    guide,
    block,
  );
}

double _round(double seconds) => seconds.roundToDouble();

/// One part of a structured session: how long (by time or by distance)
/// and how hard.
class CardioSegment {
  const CardioSegment({required this.target, this.seconds, this.meters});

  final CardioTarget target;

  /// Target time; a segment has a time, a distance or both.
  final int? seconds;
  final num? meters;

  factory CardioSegment.fromJson(Map<String, Object?> json) => CardioSegment(
    seconds: (json['seconds'] as num?)?.round(),
    meters: json['meters'] as num?,
    target: CardioTarget.fromJson(
      (json['cardio'] as Map?)?.cast<String, Object?>() ?? const {},
    ),
  );

  SegmentKind get kind => target.kind;

  /// As a planned set writes it: time, distance and the target as `cardio`.
  Map<String, Object?> toJson() => {
    'seconds': ?seconds,
    'meters': ?meters,
    'cardio': target.toJson(),
  };

  CardioSegment copyWith({
    int? seconds,
    num? meters,
    CardioTarget? target,
    bool byTime = false,
    bool byDistance = false,
  }) => CardioSegment(
    seconds: byDistance ? null : seconds ?? this.seconds,
    meters: byTime ? null : meters ?? this.meters,
    target: target ?? this.target,
  );

  @override
  bool operator ==(Object other) =>
      other is CardioSegment &&
      other.seconds == seconds &&
      other.meters == meters &&
      other.target == target;

  @override
  int get hashCode => Object.hash(seconds, meters, target);

  /// How long it will take: its time, or its distance at the middle of
  /// its pace range, or at [fallbackPace] (seconds per km).
  int estimatedSeconds({double fallbackPace = 360}) {
    final time = seconds;
    if (time != null) return time;
    final distance = meters ?? 0;
    final pace = target.hasPace
        ? (target.paceFrom! + target.paceTo!) / 2
        : fallbackPace;
    return (distance / 1000 * pace).round();
  }
}
