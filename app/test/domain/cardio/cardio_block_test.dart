import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';
import 'package:soretoday/domain/model/planned_set.dart';

/// A lifter's session: 30 min zone 2, then 7 × 0:30 / 0:30.
List<CardioBlock> acceptance() => [
  StepBlock(
    CardioSegment(seconds: 1800, target: zoneTarget(SegmentKind.steady, 2, 2)),
  ),
  newIntervalBlock().copyWith(rounds: 7),
];

void main() {
  group('segmentsOfBlocks', () {
    test('an interval set runs as work and rest, no rest after the last', () {
      final segments = segmentsOfBlocks(acceptance());
      expect(segments.map((s) => s.kind), [
        SegmentKind.steady,
        for (var i = 0; i < 7; i++) ...[
          SegmentKind.work,
          if (i < 6) SegmentKind.recovery,
        ],
      ]);
      expect(segments.first.target.block, isNull);
      expect(segments.skip(1).every((s) => s.target.block == 1), isTrue);
      expect(blocksSeconds(acceptance()), 1800 + 7 * 30 + 6 * 30);
    });

    test('rest after the last round adds one rest', () {
      final block = newIntervalBlock().copyWith(rounds: 3, restAfterLast: true);
      final segments = segmentsOfBlocks([block]);
      expect(segments.length, 6);
      expect(segments.last.kind, SegmentKind.recovery);
      expect(block.estimatedSeconds(), 180);
    });

    test('each interval set has its own number', () {
      final segments = segmentsOfBlocks([
        newIntervalBlock(),
        newStepBlock(SegmentKind.steady),
        newIntervalBlock(),
      ]);
      expect(segments.map((s) => s.target.block).toSet(), {1, null, 2});
    });
  });

  group('blocksOfSegments', () {
    test('reads its own segments back as the same blocks', () {
      final blocks = [
        newStepBlock(SegmentKind.warmup),
        ...acceptance(),
        newIntervalBlock().copyWith(rounds: 4, restAfterLast: true),
        newStepBlock(SegmentKind.cooldown),
      ];
      expect(blocksOfSegments(segmentsOfBlocks(blocks)), blocks);
    });

    test('two equal interval sets one after the other stay two', () {
      final blocks = [newIntervalBlock(), newIntervalBlock()];
      expect(blocksOfSegments(segmentsOfBlocks(blocks)), blocks);
    });

    test('a session stored before blocks reads its repeats as a set', () {
      final old = buildGuidedSession(
        GuidedIntent.intervals,
        CardioModality.rowing,
        minutes: 20,
      ).segments;
      final blocks = blocksOfSegments(old);
      expect(blocks.map((b) => b.runtimeType), [
        StepBlock,
        IntervalBlock,
        StepBlock,
      ]);
      final set = blocks[1] as IntervalBlock;
      expect(set.rounds, 8);
      expect(set.work.seconds, 60);
      expect(set.rest.seconds, 60);
      expect(set.restAfterLast, isFalse);
      // Run again, it is the same session.
      expect(
        segmentsOfBlocks(blocks).map((s) => (s.kind, s.seconds)),
        old.map((s) => (s.kind, s.seconds)),
      );
    });

    test('an old repeat that ends on its recovery keeps it', () {
      final work = CardioSegment(
        seconds: 60,
        target: zoneTarget(SegmentKind.work, 4, 5),
      );
      final rest = CardioSegment(
        seconds: 60,
        target: zoneTarget(SegmentKind.recovery, 1, 2),
      );
      final blocks = blocksOfSegments([work, rest, work, rest, work, rest]);
      expect(blocks.single, isA<IntervalBlock>());
      expect((blocks.single as IntervalBlock).restAfterLast, isTrue);
      expect((blocks.single as IntervalBlock).rounds, 3);
    });
  });

  group('stored on a slot', () {
    test('the planned sets keep the set, and read back as blocks', () {
      final session = builtSession(
        CardioTemplate.custom,
        CardioModality.outdoorRun,
        acceptance(),
      );
      expect(session.type, CardioSessionType.intervals);
      final slot = cardioSlot(session, id: 's', exerciseId: 'e');
      final sets = [
        for (final set in slot.sets) PlannedSet.fromJson(set.toJson()),
      ];
      expect(blocksOfSegments(segmentsOf(sets)!), acceptance());
    });
  });

  group('templates', () {
    test('every template makes a session that can run', () {
      for (final template in CardioTemplate.values) {
        final blocks = templateBlocks(template, CardioModality.treadmill);
        expect(canRunBlocks(blocks), isTrue, reason: template.name);
      }
    });

    test('intervals and HIIT fill in an interval set', () {
      for (final template in [CardioTemplate.intervals, CardioTemplate.hiit]) {
        final blocks = templateBlocks(template, CardioModality.bike);
        expect(blocks.whereType<IntervalBlock>(), isNotEmpty);
      }
    });

    test('fat burn keeps the guided zone 2 and intent', () {
      final blocks = templateBlocks(
        CardioTemplate.fatBurn,
        CardioModality.bike,
      );
      final main = blocks.whereType<StepBlock>().firstWhere(
        (b) => b.kind == SegmentKind.steady,
      );
      expect(main.segment.target.zoneSpan, (from: 2, to: 2));
      expect(main.segment.target.guide, GuidedIntent.fatBurn);
      expect(blocksSeconds(blocks), templateMinutes * 60);
    });

    test('an empty session cannot run', () {
      expect(canRunBlocks(const []), isFalse);
    });
  });

  group('order', () {
    final warmup = newStepBlock(SegmentKind.warmup);
    final cooldown = newStepBlock(SegmentKind.cooldown);
    final steady = newStepBlock(SegmentKind.steady);
    final set = newIntervalBlock();

    test('a new block goes before the cool-down, a warm-up first', () {
      var blocks = <CardioBlock>[steady, cooldown];
      blocks = withBlockAdded(blocks, set);
      expect(blocks, [steady, set, cooldown]);
      expect(withBlockAdded(blocks, warmup).first, warmup);
    });

    test('a move never puts a block before the warm-up or after the '
        'cool-down', () {
      final blocks = <CardioBlock>[warmup, steady, set, cooldown];
      expect(withBlockMoved(blocks, 2, 0), [warmup, set, steady, cooldown]);
      expect(withBlockMoved(blocks, 0, 3), blocks);
    });
  });

  group('rounds', () {
    test('a work part and the rest after it share a round', () {
      final segments = segmentsOfBlocks([
        newStepBlock(SegmentKind.warmup),
        newIntervalBlock().copyWith(rounds: 3),
        newStepBlock(SegmentKind.cooldown),
      ]);
      // warm-up, w r w r w, cool-down
      expect(roundOf(segments, 0), isNull);
      expect(roundOf(segments, 1), (round: 1, rounds: 3));
      expect(roundOf(segments, 2), (round: 1, rounds: 3));
      expect(roundOf(segments, 5), (round: 3, rounds: 3));
      expect(roundOf(segments, 6), isNull);
      expect(roundOf(segments, 7), isNull);
    });
  });
}
