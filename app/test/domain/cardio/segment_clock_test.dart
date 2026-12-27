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

  test('restart gives the segment its whole length again', () {
    var clock = SegmentClock(segments).start(_t0).settle(_at(80));
    expect(clock.left(_at(80)), 10);
    clock = clock.restart(_at(80));
    expect(clock.index, 1);
    expect(clock.left(_at(80)), 30);
    expect(clock.elapsed(_at(80)), 80, reason: 'the session runs on');
    expect(clock.done, [60]);
    expect(clock.changedAt, _at(80));
    // It ends a whole length later, and only that is its time.
    expect(clock.settle(_at(109)).index, 1);
    expect(clock.settle(_at(110)).done, [60, 30]);
  });

  test('restart works on a paused clock, which stays paused', () {
    final paused = SegmentClock(segments).start(_t0).pause(_at(20));
    final clock = paused.restart(_at(500));
    expect(clock.isPaused, isTrue);
    expect(clock.left(_at(500)), 60);
    expect(clock.resume(_at(600)).left(_at(610)), 50);
  });

  test('a restart is taken back while its segment is still on', () {
    final before = SegmentClock(segments).start(_t0).settle(_at(80));
    final over = before.restart(_at(80));
    final back = over.undoRestart(before.index, before.segmentStart, _at(83));
    expect(back.left(_at(83)), 7);
    expect(back.changedAt, _at(83));
    final moved = over.skip(_at(82));
    expect(moved.undoRestart(1, 60, _at(83)), same(moved));
  });

  test('nothing to restart before the start and after the end', () {
    final waiting = SegmentClock(segments);
    expect(waiting.restart(_t0), same(waiting));
    final ended = waiting.start(_t0).end(_at(5));
    expect(ended.restart(_at(6)), same(ended));
  });

  test('start and resume are idempotent', () {
    final clock = SegmentClock(segments).start(_t0);
    expect(clock.start(_at(30)).startedAt, _t0);
    expect(clock.resume(_at(30)), same(clock));
    expect(SegmentClock(segments).skip(_t0).index, 0);
  });
}
