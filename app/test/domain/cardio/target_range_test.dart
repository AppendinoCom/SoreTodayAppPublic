import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/cardio/target_range.dart';

final _zones = HeartZones([118, 136, 154, 172]);

void main() {
  group('targetRangeOf', () {
    test('zone 2 is its own bpm, the top one below zone 3', () {
      final range = targetRangeOf(
        (from: 2, to: 2),
        zones: _zones,
        hasHeartSource: true,
      );
      expect(range, const BpmRange((from: 2, to: 2), low: 118, high: 135));
    });

    test('a span of zones runs from the lower to the upper zone', () {
      final range = targetRangeOf(
        (from: 2, to: 3),
        zones: _zones,
        hasHeartSource: true,
      );
      expect(range, const BpmRange((from: 2, to: 3), low: 118, high: 153));
    });

    test('zone 1 has no low end and zone 5 no high end', () {
      final easy = targetRangeOf(
        (from: 1, to: 2),
        zones: _zones,
        hasHeartSource: true,
      ) as BpmRange;
      expect(easy.low, isNull);
      expect(easy.high, 135);
      final hard = targetRangeOf(
        (from: 4, to: 5),
        zones: _zones,
        hasHeartSource: true,
      ) as BpmRange;
      expect(hard.low, 154);
      expect(hard.high, isNull);
    });

    test('without zones or a heart-rate source it is said in words', () {
      expect(
        targetRangeOf((from: 2, to: 2), zones: null, hasHeartSource: true),
        const WordedRange((from: 2, to: 2), TalkLevel.fullSentences),
      );
      expect(
        targetRangeOf((from: 3, to: 4), zones: _zones, hasHeartSource: false),
        const WordedRange((from: 3, to: 4), TalkLevel.fewWords),
      );
      expect(talkLevelOf(3), TalkLevel.shortSentences);
      expect(talkLevelOf(5), TalkLevel.noWords);
    });
  });

  test('a bpm is below, inside or above its range, the ends inside', () {
    const range = BpmRange((from: 2, to: 2), low: 118, high: 135);
    expect(range.positionOf(117), RangePosition.below);
    expect(range.positionOf(118), RangePosition.inside);
    expect(range.positionOf(135), RangePosition.inside);
    expect(range.positionOf(136), RangePosition.above);
  });

  test('the range agrees with the zones', () {
    final range = targetRangeOf(
      (from: 2, to: 3),
      zones: _zones,
      hasHeartSource: true,
    ) as BpmRange;
    for (var bpm = 90; bpm < 200; bpm++) {
      final zone = _zones.zoneOf(bpm);
      final inside = zone >= 2 && zone <= 3;
      expect(
        range.positionOf(bpm) == RangePosition.inside,
        inside,
        reason: '$bpm',
      );
    }
  });

  test('time in range counts the zones within each span', () {
    final result = timeInRange([
      (span: (from: 2, to: 2), zoneSeconds: [30, 500, 70, 0, 0]),
      (span: (from: 4, to: 5), zoneSeconds: [0, 0, 20, 100, 0]),
      (span: (from: 1, to: 2), zoneSeconds: null),
    ]);
    expect(result, (inRange: 600, measured: 720));
    expect(timeInRange([(span: (from: 2, to: 2), zoneSeconds: null)]), isNull);
  });

  group('RangeWatch', () {
    final t0 = DateTime.utc(2026, 12, 10, 8);
    const minute = Duration(minutes: 2);

    test('cues after 20 seconds out of range, once a minute', () {
      var watch = const RangeWatch();
      RangePosition? cue;
      for (var s = 0; s <= 19; s++) {
        final r = watch.step(
          RangePosition.above,
          t0.add(Duration(seconds: s)),
          inSegment: minute,
        );
        watch = r.watch;
        cue ??= r.cue;
      }
      expect(cue, isNull);
      final at20 = watch.step(
        RangePosition.above,
        t0.add(const Duration(seconds: 20)),
        inSegment: minute,
      );
      expect(at20.cue, RangePosition.above);
      final at50 = at20.watch.step(
        RangePosition.above,
        t0.add(const Duration(seconds: 50)),
        inSegment: minute,
      );
      expect(at50.cue, isNull);
      final at80 = at50.watch.step(
        RangePosition.above,
        t0.add(const Duration(seconds: 80)),
        inSegment: minute,
      );
      expect(at80.cue, RangePosition.above);
    });

    test('back in range starts the count again', () {
      var r = const RangeWatch().step(
        RangePosition.below,
        t0,
        inSegment: minute,
      );
      r = r.watch.step(
        RangePosition.inside,
        t0.add(const Duration(seconds: 15)),
        inSegment: minute,
      );
      r = r.watch.step(
        RangePosition.below,
        t0.add(const Duration(seconds: 16)),
        inSegment: minute,
      );
      r = r.watch.step(
        RangePosition.below,
        t0.add(const Duration(seconds: 30)),
        inSegment: minute,
      );
      expect(r.cue, isNull);
    });

    test('is quiet in the first minute of a segment', () {
      final r = const RangeWatch(
        outsideSince: null,
      ).step(RangePosition.above, t0, inSegment: const Duration(seconds: 59));
      expect(r.cue, isNull);
      expect(r.watch.outsideSince, isNull);
    });
  });
}
