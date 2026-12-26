import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/features/cardio/cardio_labels.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  // Warm-up, 30 min steady, 7 × 30/30, cool-down: the live panel read
  // "Segment 4 of 16" where the rest of the app reads blocks and rounds.
  final segments = segmentsOfBlocks([
    newStepBlock(SegmentKind.warmup),
    newStepBlock(SegmentKind.steady),
    newIntervalBlock().copyWith(rounds: 7),
    newStepBlock(SegmentKind.cooldown),
  ]);

  test('a running session says its block, or its round in intervals', () {
    String at(int index) => cardioPlaceText(l10n, segments, index);
    expect(at(0), 'Block 1 of 4');
    expect(at(1), 'Block 2 of 4');
    expect(at(2), 'Round 1 of 7');
    expect(at(3), 'Round 1 of 7');
    expect(at(4), 'Round 2 of 7');
    expect(at(segments.length - 1), 'Block 4 of 4');
  });

  test('blockOf counts an interval set as one block', () {
    expect(blockOf(segments, 5), (block: 3, blocks: 4));
    expect(blockOf(segments, segments.length), isNull);
  });
}
