import 'cardio_segment.dart';

/// Segments as they are read out: a repeat of a hard part and its easy
/// recovery is one group with a count ("6 × 400 m / 1:30").
class SegmentGroup {
  const SegmentGroup(this.parts, {this.count = 1});

  /// One segment, or a hard part and its recovery.
  final List<CardioSegment> parts;
  final int count;

  bool get isRepeat => count > 1;
}

bool _same(CardioSegment a, CardioSegment b) =>
    a.seconds == b.seconds && a.meters == b.meters && a.target == b.target;

/// [segments] grouped into repeats where a hard part and its recovery
/// come back unchanged; the last repeat may end without its recovery.
List<SegmentGroup> groupSegments(List<CardioSegment> segments) {
  final groups = <SegmentGroup>[];
  var i = 0;
  while (i < segments.length) {
    final work = segments[i];
    final rest = i + 1 < segments.length ? segments[i + 1] : null;
    if (work.kind != SegmentKind.work ||
        rest == null ||
        rest.kind != SegmentKind.recovery) {
      groups.add(SegmentGroup([work]));
      i++;
      continue;
    }
    var count = 1;
    var j = i + 2;
    while (j < segments.length && _same(segments[j], work)) {
      count++;
      final next = j + 1 < segments.length ? segments[j + 1] : null;
      if (next == null || !_same(next, rest)) {
        j++;
        break;
      }
      j += 2;
    }
    groups.add(SegmentGroup([work, rest], count: count));
    i = j;
  }
  return groups;
}
