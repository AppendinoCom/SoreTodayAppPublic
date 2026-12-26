import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_clock_sync.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/segment_clock.dart';
import 'package:soretoday/domain/cardio/session_goal.dart';
import 'package:soretoday/domain/model/planned_set.dart';

CardioSegment _timed(int seconds) => CardioSegment(
  seconds: seconds,
  target: const CardioTarget(kind: SegmentKind.work, effort: 6),
);

final _t0 = DateTime.utc(2026, 12, 9, 18);
DateTime _at(int seconds) => _t0.add(Duration(seconds: seconds));

void main() {
  final segments = [_timed(300), _timed(600), _timed(300)];

  group('one clock for phone and watch', () {
    test('a start on the watch starts the phone clock at the watch time', () {
      // The bug: Start on one device left the other one waiting.
      final clock = applyCardioAction(
        SegmentClock(segments),
        CardioAction.start,
        _at(0),
      );
      expect(clock.startedAt, _at(0));
      expect(clock.elapsed(_at(95)), 95);
    });

    test('pause and resume on the watch keep both elapsed times equal', () {
      var clock = SegmentClock(segments).start(_at(0));
      clock = applyCardioAction(clock, CardioAction.pause, _at(100));
      expect(clock.isPaused, isTrue);
      expect(clock.elapsed(_at(160)), 100);
      clock = applyCardioAction(clock, CardioAction.resume, _at(160));
      expect(clock.elapsed(_at(200)), 140);
      expect(clock.changedAt, _at(160));
    });

    test('a change older than the last one is dropped', () {
      final clock = SegmentClock(segments).start(_at(0)).pause(_at(100));
      final late = applyCardioAction(clock, CardioAction.resume, _at(50));
      expect(late.isPaused, isTrue);
    });

    test('a pause on a paused clock changes nothing', () {
      final clock = SegmentClock(segments).start(_at(0)).pause(_at(100));
      final again = applyCardioAction(clock, CardioAction.pause, _at(120));
      expect(again.pausedAt, _at(100));
    });

    test('next settles timed segments first, then ends the current', () {
      var clock = SegmentClock(segments).start(_at(0));
      clock = applyCardioAction(clock, CardioAction.next, _at(400));
      // 300 s warm segment over by time, the second skipped at 100 s in.
      expect(clock.index, 2);
      expect(clock.done, [300, 100]);
    });

    test('end on the watch finishes the phone clock', () {
      // The bug: Finish on one device did not reach the other.
      var clock = SegmentClock(segments).start(_at(0));
      clock = applyCardioAction(clock, CardioAction.end, _at(420));
      expect(clock.isFinished, isTrue);
      expect(clock.done, [300, 120]);
      expect(clock.isRunning, isFalse);
    });

    test('end while paused ends where it was paused', () {
      final clock = SegmentClock(segments)
          .start(_at(0))
          .pause(_at(100))
          .end(_at(500));
      expect(clock.done, [100]);
      expect(clock.isFinished, isTrue);
    });

    test('a resume after the end changes nothing', () {
      final clock = SegmentClock(segments).start(_at(0)).end(_at(50));
      expect(clock.resume(_at(60)).isRunning, isFalse);
    });
  });

  group('json', () {
    test('survives an app restart', () {
      final clock = SegmentClock(segments)
          .start(_at(0))
          .pause(_at(100))
          .resume(_at(130))
          .skip(_at(200));
      final back = SegmentClock.fromJson(clock.toJson(), segments)!;
      expect(back.startedAt, clock.startedAt);
      expect(back.pausedSeconds, 30);
      expect(back.index, 1);
      expect(back.done, [170]);
      expect(back.changedAt, _at(200));
      expect(back.elapsed(_at(300)), clock.elapsed(_at(300)));
    });

    test('tells the watch the segment count and start', () {
      final json = SegmentClock(segments).start(_at(0)).toJson();
      expect(json['segments'], 3);
      expect(json['startedAt'], '2026-12-09T18:00:00.000Z');
      expect(json.containsKey('pausedAt'), isFalse);
    });

    test('unreadable gives null', () {
      expect(SegmentClock.fromJson('x', segments), isNull);
    });
  });

  group('timedSegmentsOf', () {
    test('a free session is one open segment', () {
      const goal = SessionGoal.time(1800);
      final sets = [
        const PlannedSet(
          seconds: 1800,
          cardio: CardioTarget(kind: SegmentKind.steady, effort: 4, goal: goal),
        ),
      ];
      final open = timedSegmentsOf(sets)!;
      expect(open.single.seconds, isNull);
    });

    test('a plain cardio exercise has no timer', () {
      expect(timedSegmentsOf([const PlannedSet(seconds: 600)]), isNull);
      expect(timedSegmentsOf([null]), isNull);
    });
  });

  test('CardioAction.ofName reads the wire names', () {
    expect(CardioAction.ofName('end'), CardioAction.end);
    expect(CardioAction.ofName('stop'), isNull);
  });
}
