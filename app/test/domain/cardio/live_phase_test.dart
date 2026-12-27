import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/live_phase.dart';
import 'package:soretoday/domain/cardio/phase_cues.dart';
import 'package:soretoday/domain/cardio/segment_clock.dart';

CardioSegment _seg(SegmentKind kind, int seconds) => CardioSegment(
  seconds: seconds,
  target: CardioTarget(kind: kind, effort: 5),
);

void main() {
  final start = DateTime(2026, 12, 12, 18);
  DateTime at(int s) => start.add(Duration(seconds: s));
  final segments = [
    _seg(SegmentKind.warmup, 300),
    _seg(SegmentKind.work, 600),
    _seg(SegmentKind.cooldown, 300),
  ];
  final clock = SegmentClock(segments).start(start);

  group('livePhaseOf', () {
    test('the phase on, its time left, the next and the position', () {
      final phase = livePhaseOf(clock, at(120))!;
      expect(phase.index, 0);
      expect(phase.current.kind, SegmentKind.warmup);
      expect(phase.left, 180);
      expect(phase.progress, closeTo(0.4, 1e-9));
      expect(phase.next!.kind, SegmentKind.work);
      expect(phase.position, closeTo(120 / 1200, 1e-9));
      expect(
        [for (final p in phase.timeline) p.state],
        [PhaseState.current, PhaseState.upcoming, PhaseState.upcoming],
      );
      expect(phase.timeline[1].share, closeTo(0.5, 1e-9));
      expect(phase.toGo, 180 + 600 + 300);
    });

    test('in an interval set it says the round, a rest with its work', () {
      final intervals = SegmentClock([
        _seg(SegmentKind.warmup, 60),
        for (var i = 0; i < 3; i++) ...[
          _seg(SegmentKind.work, 30),
          if (i < 2) _seg(SegmentKind.recovery, 30),
        ],
      ]).start(start);
      expect(livePhaseOf(intervals, at(30))!.round, isNull);
      expect(livePhaseOf(intervals, at(70))!.round, (round: 1, rounds: 3));
      expect(livePhaseOf(intervals, at(100))!.round, (round: 1, rounds: 3));
      expect(livePhaseOf(intervals, at(190))!.round, (round: 3, rounds: 3));
    });

    test('a clock looked at late lands on the right phase', () {
      final phase = livePhaseOf(clock, at(400))!;
      expect(phase.current.kind, SegmentKind.work);
      expect(phase.left, 500);
      expect(phase.timeline.first.state, PhaseState.done);
    });

    test('counts down the last 3 seconds, not on the last phase', () {
      expect(livePhaseOf(clock, at(297))!.countdown, 3);
      expect(livePhaseOf(clock, at(299))!.countdown, 1);
      expect(livePhaseOf(clock, at(296))!.countdown, isNull);
      expect(livePhaseOf(clock, at(1198))!.countdown, isNull);
    });

    test('before the start the first phase shows whole', () {
      final phase = livePhaseOf(SegmentClock(segments), at(50))!;
      expect(phase.left, 300);
      expect(phase.position, 0);
    });

    test('nothing for one phase or once over', () {
      expect(
        livePhaseOf(SegmentClock([segments.first]).start(start), at(1)),
        isNull,
      );
      expect(livePhaseOf(clock, at(1300)), isNull);
      expect(livePhaseOf(null, at(1)), isNull);
    });
  });

  group('PhaseCueWatch', () {
    test('a phase started over in its countdown counts down again', () {
      var watch = const PhaseCueWatch();
      List<PhaseCue> look(SegmentClock clock, int s) {
        final step = watch.step(clock, at(s));
        watch = step.watch;
        return step.cues;
      }

      look(clock, 290);
      expect(look(clock, 297), [const PhaseCountdown(3)]);
      final over = clock.restart(at(297));
      expect(look(over, 298), isEmpty);
      expect(look(over, 594), [const PhaseCountdown(3)]);
    });

    List<PhaseCue> run(List<int> seconds, {SegmentClock? from}) {
      var watch = const PhaseCueWatch();
      final cues = <PhaseCue>[];
      for (final s in seconds) {
        final step = watch.step(from ?? clock, at(s));
        watch = step.watch;
        cues.addAll(step.cues);
      }
      return cues;
    }

    test('3, 2, 1 then the change, each once', () {
      expect(run([295, 296, 297, 297, 298, 299, 300, 301]), [
        const PhaseCountdown(3),
        const PhaseCountdown(2),
        const PhaseCountdown(1),
        const PhaseChanged(1, SegmentKind.work),
      ]);
    });

    test('the first look cues nothing, even mid-countdown', () {
      expect(run([298]), isEmpty);
    });

    test('a change made by hand is cued too', () {
      var watch = const PhaseCueWatch();
      watch = watch.step(clock, at(10)).watch;
      final skipped = clock.skip(at(11));
      expect(watch.step(skipped, at(11)).cues, [
        const PhaseChanged(1, SegmentKind.work),
      ]);
    });

    test('the end of the session is no phase change', () {
      expect(run([1190, 1201]), isEmpty);
    });

    test('a paused clock does not count down', () {
      final paused = clock.pause(at(296));
      expect(run([296, 297, 298], from: paused), isEmpty);
    });
  });
}
