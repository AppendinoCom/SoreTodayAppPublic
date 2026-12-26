import '../../../domain/cardio/cardio_block.dart';
import '../../../domain/cardio/cardio_plan.dart';
import '../../../domain/cardio/cardio_progress.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/cardio/target_range.dart';
import '../../../domain/model/planned_set.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/builder/builder_text.dart';
import '../../cardio/cardio_labels.dart';
import '../../common/cardio_text.dart';

/// A structured cardio session in one line, by its blocks and planned
/// total: `Warm-up · 30:00 zone 2 · 7 × 0:30 / 0:30 · Cool-down · 44:30`.
/// `null` when [sets] are not one (`segmentsOf`).
String? cardioPlanLine(
  AppLocalizations l10n,
  List<PlannedSet> sets,
  DistanceUnit unit,
) {
  final segments = segmentsOf(sets);
  if (segments == null) return null;
  final blocks = blocksOfSegments(segments);
  return [
    for (final block in blocks) _blockText(l10n, block, unit),
    formatStopwatch(blocksSeconds(blocks)),
  ].join(' · ');
}

String _blockText(AppLocalizations l10n, CardioBlock block, DistanceUnit unit) {
  final locale = l10n.localeName;
  return switch (block) {
    StepBlock(:final kind)
        when kind == SegmentKind.warmup || kind == SegmentKind.cooldown =>
      segmentLabel(l10n, kind),
    StepBlock(:final segment) => _zoned(
      l10n,
      partAmount(segment, unit, locale),
      segment.target.zoneSpan,
    ),
    IntervalBlock(:final work, :final rest, :final rounds) =>
      l10n.builderIntervalTitle(
        rounds,
        partAmount(work, unit, locale),
        partAmount(rest, unit, locale),
      ),
  };
}

String _zoned(AppLocalizations l10n, String amount, ZoneSpan span) =>
    span.from == span.to
    ? l10n.cardioPlanZone(amount, span.from)
    : l10n.cardioPlanZones(amount, span.from, span.to);

/// How far a structured session got, in a line: `1 of 4 blocks`.
String cardioDoneText(AppLocalizations l10n, CardioDone done) =>
    l10n.cardioBlocksDone(done.blocksDone, done.blocks);

/// What a phase is called, with its round in an interval set: `Work 3/7`.
String phaseName(AppLocalizations l10n, CardioPhase phase) {
  final name = segmentLabel(l10n, phase.planned.kind);
  final round = phase.round;
  return round == null ? name : '$name ${round.round}/${round.rounds}';
}
