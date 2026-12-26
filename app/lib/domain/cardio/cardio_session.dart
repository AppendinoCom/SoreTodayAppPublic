import 'cardio_modality.dart';
import 'cardio_segment.dart';

/// The kinds of cardio session the app plans.
enum CardioSessionType {
  /// Conversational, zone 2.
  easy,

  /// The week's longest easy session.
  long,

  /// Comfortably hard and sustained.
  tempo,

  /// Hard repeats with easy recoveries.
  intervals,

  /// Repeats uphill or on a steep treadmill.
  hills,

  /// Short all-out bursts on a machine.
  hiit,

  /// An easy walk for the day after hard training.
  recoveryWalk,

  /// A beginner's run with walking breaks.
  runWalk;

  static CardioSessionType? ofName(String? name) {
    for (final type in values) {
      if (type.name == name) return type;
    }
    return null;
  }

  /// Takes real effort and a day of rest after it.
  bool get isHard =>
      this == tempo || this == intervals || this == hills || this == hiit;
}

/// A planned cardio session: what to do it on and its segments in order.
class CardioSession {
  const CardioSession({
    required this.type,
    required this.modality,
    required this.segments,
  });

  final CardioSessionType type;
  final CardioModality modality;
  final List<CardioSegment> segments;

  /// How long it will take, in seconds.
  int estimatedSeconds({double fallbackPace = 360}) => segments.fold(
    0,
    (sum, segment) =>
        sum + segment.estimatedSeconds(fallbackPace: fallbackPace),
  );

  int get minutes => (estimatedSeconds() / 60).round();

  /// Its planned distance in metres, where every segment has one.
  num? get meters => segments.every((segment) => segment.meters != null)
      ? segments.fold<num>(0, (sum, segment) => sum + segment.meters!)
      : null;

  /// How many hard repeats it has.
  int get workCount =>
      segments.where((segment) => segment.kind == SegmentKind.work).length;
}
