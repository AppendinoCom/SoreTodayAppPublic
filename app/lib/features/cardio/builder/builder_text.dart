import '../../../domain/cardio/cardio_block.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/cardio/cardio_template.dart';
import '../../../domain/cardio/target_range.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import '../cardio_labels.dart';

String templateLabel(AppLocalizations l10n, CardioTemplate template) =>
    switch (template) {
      CardioTemplate.easy => l10n.cardioTypeEasy,
      CardioTemplate.fatBurn => l10n.cardioIntentFatBurn,
      CardioTemplate.tempo => l10n.cardioIntentTempo,
      CardioTemplate.intervals => l10n.cardioIntentIntervals,
      CardioTemplate.hiit => l10n.cardioTypeHiit,
      CardioTemplate.runWalk => l10n.cardioTypeRunWalk,
      CardioTemplate.custom => l10n.builderTemplateCustom,
    };

/// `Zone 2`, `Zones 4–5`.
String zoneSpanText(AppLocalizations l10n, ZoneSpan span) =>
    span.from == span.to
    ? l10n.builderZone(span.from)
    : l10n.builderZones(span.from, span.to);

/// `Z2`, `Z4–5`: a zone span on a chip.
String zoneChipText(AppLocalizations l10n, ZoneSpan span) =>
    span.from == span.to
    ? l10n.builderZoneChip(span.from)
    : l10n.builderZonesChip(span.from, span.to);

/// How long a part is: `0:30`, `30:00`, or its distance, `5 km`.
String partAmount(CardioSegment segment, DistanceUnit unit, String locale) =>
    switch ((segment.seconds, segment.meters)) {
      (final seconds?, _) => formatStopwatch(seconds),
      (_, final meters?) => formatDistance(meters, unit, locale),
      _ => '–',
    };

/// What a block is called: its part's name, or *Interval set*.
String blockName(AppLocalizations l10n, CardioBlock block) => switch (block) {
  StepBlock(:final kind) => segmentLabel(l10n, kind),
  IntervalBlock() => l10n.builderIntervalSet,
};

/// The block's shape in one line: `30:00 · Zone 2`, or for an interval
/// set `7 × 0:30 / 0:30 · Zones 4–5`.
String blockLine(
  AppLocalizations l10n,
  CardioBlock block,
  DistanceUnit unit,
  String locale,
) => switch (block) {
  StepBlock(:final segment) =>
    '${partAmount(segment, unit, locale)} · '
        '${zoneSpanText(l10n, segment.target.zoneSpan)}',
  IntervalBlock(:final work, :final rest, :final rounds) =>
    '${l10n.builderIntervalTitle(rounds, partAmount(work, unit, locale), partAmount(rest, unit, locale))}'
        ' · ${zoneSpanText(l10n, work.target.zoneSpan)}',
};
