import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';
import 'package:soretoday/domain/wellness/eased_cardio.dart';

/// A lifter's first cardio (2026-12-21): "warm-up, then 7 min Intervals"
/// as one long block. A planned 15 min interval session on a day answered
/// *Go lighter* loses its repeats to one steady part; the bug was that
/// nothing said so and the session still read as intervals.
void main() {
  final planned = buildSession(
    CardioSessionType.intervals,
    CardioModality.outdoorRun,
    minutes: 15,
  ).segments;

  test('cause: 15 min of intervals eased is warm-up, 7 min steady and '
      'cool-down', () {
    expect(blocksOfSegments(planned)[1], isA<IntervalBlock>());
    final eased = easedCardio(planned)!;
    expect(eased.map((s) => (s.kind, s.seconds)), [
      (SegmentKind.warmup, 300),
      (SegmentKind.steady, 420),
      (SegmentKind.cooldown, 180),
    ]);
  });

  test('the change says the intervals became steady zone 2', () {
    final change = cardioEaseChange(planned, easedCardio(planned)!)!;
    expect(change.intervals!.rounds, 4);
    expect(change.intervals!.work.seconds, 60);
    expect(change.mainAfter, 420);
    expect(change.zone, 2);
  });

  test('an eased guided interval session is never labelled intervals', () {
    // Built without a warm-up, so it is eased like planned cardio.
    final built = segmentsOfBlocks([
      for (final block in templateBlocks(
        CardioTemplate.intervals,
        CardioModality.bike,
      ))
        if (block is! StepBlock || block.kind != SegmentKind.warmup) block,
    ]);
    expect(built.any((s) => s.target.guide == GuidedIntent.intervals), isTrue);
    final eased = easedCardio(built)!;
    expect(eased.any((s) => s.target.guide == GuidedIntent.intervals), isFalse);
    expect(eased.any((s) => s.target.block != null), isFalse);
    expect(
      eased.firstWhere((s) => s.kind == SegmentKind.steady).target.guide,
      GuidedIntent.fatBurn,
    );
  });

  test('a session only shortened says so, without intervals', () {
    final easy = buildSession(
      CardioSessionType.easy,
      CardioModality.outdoorRun,
      minutes: 40,
    ).segments;
    final change = cardioEaseChange(easy, easedCardio(easy)!)!;
    expect(change.intervals, isNull);
    expect(change.mainBefore, 35 * 60);
    expect(change.mainAfter, lessThan(35 * 60));
  });

  test('nothing to say when nothing changed', () {
    expect(cardioEaseChange(planned, planned), isNull);
  });
}
