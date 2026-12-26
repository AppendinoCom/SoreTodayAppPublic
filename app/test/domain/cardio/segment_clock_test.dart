import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/segment_clock.dart';

CardioSegment _timed(int seconds, [SegmentKind kind = SegmentKind.work]) =>
    CardioSegment(
      seconds: seconds,
      target: CardioTarget(kind: kind, effort: 8),
    );

final _t0 = DateTime(2026, 12, 7, 18);
DateTime _at(int seconds) => _t0.add(Duration(seconds: seconds));

void main() {
  final segments = [
    _timed(60, SegmentKind.warmup),
    _timed(30),
    const CardioSegment(
      meters: 400,
      target: CardioTarget(kind: SegmentKind.work, effort: 8),
    ),
    _timed(90, SegmentKind.cooldown),
  ];

  test('not started, nothing runs', () {
    final clock = SegmentClock(segments);
    expect(clock.isRunning, isFalse);
    expect(clock.elapsed(_at(100)), 0);
    expect(clock.current, segments.first);
    expect(clock.next, segments[1]);
  });

  test('timed segments end by themselves, each at its own length', () {
    final clock = SegmentClock(segments).start(_t0).settle(_at(95));
    expect(clock.index, 2);
    expect(clock.done, [60, 30]);
    expect(clock.inSegment(_at(95)), 5);
    // A distance segment waits for the lifter.
    expect(clock.left(_at(95)), isNull);
    expect(clock.settle(_at(500)).index, 2);
  });

  test('skip ends a segment at the moment it is pressed', () {
    var clock = SegmentClock(segments).start(_t0).settle(_at(95));
    clock = clock.skip(_at(190));
    expect(clock.done, [60, 30, 100]);
    expect(clock.index, 3);
    expect(clock.left(_at(200)), 80);
    clock = clock.settle(_at(280));
    expect(clock.isFinished, isTrue);
    expect(clock.current, isNull);
  });

  test('pauses are left out of the time', () {
    var clock = SegmentClock(segments).start(_t0).pause(_at(20));
    expect(clock.isPaused, isTrue);
    expect(clock.settle(_at(500)).index, 0);
    clock = clock.resume(_at(80));
    expect(clock.elapsed(_at(100)), 40);
    expect(clock.settle(_at(100)).index, 0);
    expect(clock.settle(_at(121)).index, 1);
  });

  test('start and resume are idempotent', () {
    final clock = SegmentClock(segments).start(_t0);
    expect(clock.start(_at(30)).startedAt, _t0);
    expect(clock.resume(_at(30)), same(clock));
    expect(SegmentClock(segments).skip(_t0).index, 0);
  });
}
