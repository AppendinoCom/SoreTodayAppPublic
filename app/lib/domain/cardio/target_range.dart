import 'heart_zones.dart';

/// The zones a segment asks the lifter to stay in, 1 to 5, rising.
typedef ZoneSpan = ({int from, int to});

/// How hard a range feels when no heart rate tells it (the talk test):
/// what the app says instead of beats per minute.
enum TalkLevel {
  /// Zones 1–2: full sentences come easily.
  fullSentences,

  /// Zone 3: short sentences, a breath between.
  shortSentences,

  /// Zone 4: a few words at a time.
  fewWords,

  /// Zone 5: hardly a word.
  noWords,
}

/// The range a segment asks for, as the lifter is told it.
sealed class TargetRange {
  const TargetRange(this.span);

  final ZoneSpan span;
}

/// In beats per minute from the lifter's zones: [low] up to [high], both
/// counting as in. Zone 1 has no [low] and zone 5 no [high].
class BpmRange extends TargetRange {
  const BpmRange(super.span, {this.low, this.high});

  final int? low;
  final int? high;

  /// Where [bpm] is against the range.
  RangePosition positionOf(int bpm) {
    if (low case final low? when bpm < low) return RangePosition.below;
    if (high case final high? when bpm > high) return RangePosition.above;
    return RangePosition.inside;
  }

  @override
  bool operator ==(Object other) =>
      other is BpmRange &&
      other.span == span &&
      other.low == low &&
      other.high == high;

  @override
  int get hashCode => Object.hash(span, low, high);

  @override
  String toString() => 'BpmRange($low–$high)';
}

/// In words, without zones or a heart-rate source.
class WordedRange extends TargetRange {
  const WordedRange(super.span, this.talk);

  final TalkLevel talk;

  @override
  bool operator ==(Object other) =>
      other is WordedRange && other.span == span && other.talk == talk;

  @override
  int get hashCode => Object.hash(span, talk);
}

enum RangePosition { below, inside, above }

/// How [span] is told to the lifter: in beats per minute from [zones]
/// when there are zones and [hasHeartSource]; otherwise in words, by the
/// top zone of the span. A zone's upper bound is the next one's lower
/// bound less one, so two neighbouring ranges never share a beat.
TargetRange targetRangeOf(
  ZoneSpan span, {
  required HeartZones? zones,
  required bool hasHeartSource,
}) {
  if (zones == null || !hasHeartSource) {
    return WordedRange(span, talkLevelOf(span.to));
  }
  final low = zones.rangeOf(span.from).$1;
  final next = zones.rangeOf(span.to).$2;
  return BpmRange(span, low: low, high: next == null ? null : next - 1);
}

/// What the talk test says for [zone].
TalkLevel talkLevelOf(int zone) => switch (zone) {
  <= 2 => TalkLevel.fullSentences,
  3 => TalkLevel.shortSentences,
  4 => TalkLevel.fewWords,
  _ => TalkLevel.noWords,
};

/// Seconds of [zoneSeconds] (zones 1 to 5) spent within [span].
int secondsInSpan(List<int> zoneSeconds, ZoneSpan span) {
  var sum = 0;
  for (var zone = span.from; zone <= span.to; zone++) {
    if (zone - 1 < zoneSeconds.length) sum += zoneSeconds[zone - 1];
  }
  return sum;
}

/// Time a guided session spent in range: [inRange] of [measured] seconds
/// with a heart rate, over its main parts.
typedef TimeInRange = ({int inRange, int measured});

/// [TimeInRange] over [parts]: each a segment's zone span and the
/// seconds it spent in each zone (`null` when nothing measured it).
/// `null` when no part has a measured heart rate.
TimeInRange? timeInRange(
  Iterable<({ZoneSpan span, List<int>? zoneSeconds})> parts,
) {
  var inRange = 0;
  var measured = 0;
  for (final part in parts) {
    final seconds = part.zoneSeconds;
    if (seconds == null) continue;
    inRange += secondsInSpan(seconds, part.span);
    measured += seconds.fold<int>(0, (a, b) => a + b);
  }
  return measured == 0 ? null : (inRange: inRange, measured: measured);
}

/// When to tell the lifter they left the range: out of it for
/// [outFor] without a break, never in a segment's first [settle], at
/// most once per [gap]. Immutable: each reading gives a new watch. The
/// watch app keeps the same rule (W12·a).
class RangeWatch {
  const RangeWatch({this.outsideSince, this.lastCue});

  static const outFor = Duration(seconds: 20);
  static const settle = Duration(seconds: 60);
  static const gap = Duration(seconds: 60);

  final DateTime? outsideSince;
  final DateTime? lastCue;

  /// The watch after [position] at [now], [inSegment] into the segment
  /// (`null` position: no reading), and whether to cue now.
  ({RangeWatch watch, RangePosition? cue}) step(
    RangePosition? position,
    DateTime now, {
    required Duration inSegment,
  }) {
    if (position == null ||
        position == RangePosition.inside ||
        inSegment < settle) {
      return (watch: RangeWatch(lastCue: lastCue), cue: null);
    }
    final since = outsideSince ?? now;
    final last = lastCue;
    final due =
        now.difference(since) >= outFor &&
        (last == null || now.difference(last) >= gap);
    return (
      watch: RangeWatch(outsideSince: since, lastCue: due ? now : last),
      cue: due ? position : null,
    );
  }
}
