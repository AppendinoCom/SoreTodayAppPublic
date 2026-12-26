import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/segment_groups.dart';

CardioSegment _seg(
  SegmentKind kind, {
  int? seconds,
  int? meters,
  int effort = 5,
}) => CardioSegment(
  target: CardioTarget(kind: kind, effort: effort),
  seconds: seconds,
  meters: meters,
);

void main() {
  final warm = _seg(SegmentKind.warmup, seconds: 600, effort: 3);
  final rep = _seg(SegmentKind.work, meters: 400, effort: 8);
  final jog = _seg(SegmentKind.recovery, seconds: 90, effort: 3);
  final cool = _seg(SegmentKind.cooldown, seconds: 300, effort: 3);

  test('repeats of a hard part and its recovery read as one group', () {
    final groups = groupSegments([warm, rep, jog, rep, jog, rep, jog, cool]);
    expect(groups.map((g) => g.count), [1, 3, 1]);
    expect(groups[1].parts, [rep, jog]);
    expect(groups[1].isRepeat, isTrue);
    expect(groups.first.isRepeat, isFalse);
  });

  test('the last repeat may end without its recovery', () {
    final groups = groupSegments([warm, rep, jog, rep, jog, rep, cool]);
    expect(groups.map((g) => g.count), [1, 3, 1]);
    expect(groups.last.parts, [cool]);
  });

  test('a changed repeat starts a group of its own', () {
    final longer = _seg(SegmentKind.work, meters: 800, effort: 8);
    final groups = groupSegments([rep, jog, longer, jog]);
    expect(groups.map((g) => g.count), [1, 1]);
    expect(groups.map((g) => g.parts.first), [rep, longer]);
  });

  test('a steady session is one segment after another', () {
    final steady = _seg(SegmentKind.steady, seconds: 1800);
    expect(groupSegments([warm, steady, cool]).length, 3);
  });
}
