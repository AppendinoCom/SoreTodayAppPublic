import '../../domain/cardio/cardio.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/share/share_card.dart';
import '../../domain/stats/records.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/stats/stats_format.dart';

/// The units a shared card reads in.
class ShareUnits {
  const ShareUnits({
    this.weight = WeightUnit.kg,
    this.distance = DistanceUnit.km,
  });

  final WeightUnit weight;
  final DistanceUnit distance;
}

/// The best set as words: `90 kg × 10`, `12 reps`, `1:00`, `Blue × 15`,
/// `5 km · 25:30 · 5:06 /km`.
String bestSetText(AppLocalizations l10n, BestSet best, ShareUnits units) {
  final locale = l10n.localeName;
  return switch (best) {
    WeightedBest(:final weightKg, :final reps) =>
      '${formatWeight(weightKg, units.weight, locale)} × $reps',
    RepsBest(:final reps) => l10n.statReps(reps),
    TimedBest(:final seconds) => formatStopwatch(seconds),
    LabelBest(:final label, :final reps) =>
      reps == null ? label : '$label × $reps',
    CardioBest(:final seconds, :final meters) => _cardio(
      l10n,
      seconds,
      meters,
      units.distance,
    ),
  };
}

String _cardio(
  AppLocalizations l10n,
  int seconds,
  num meters,
  DistanceUnit unit,
) {
  final pace = paceOf(seconds, meters, unit);
  return [
    if (meters > 0) formatDistance(meters, unit, l10n.localeName),
    if (seconds > 0) formatStopwatch(seconds),
    if (pace != null) formatPace(l10n, pace, unit),
  ].join(' · ');
}

/// The name of a kind of record, as the exercise screen calls it.
String recordKindName(AppLocalizations l10n, RecordKind kind) => switch (kind) {
  RecordKind.weight => l10n.exRecordWeight,
  RecordKind.oneRepMax => l10n.exRecordOneRm,
  RecordKind.reps => l10n.exRecordReps,
  RecordKind.volume => l10n.exRecordVolume,
  RecordKind.distance => l10n.exRecordDistance,
  RecordKind.duration => l10n.exRecordDuration,
  RecordKind.pace => l10n.exRecordPace,
};

/// The records of a row in a fixed order: `Heaviest, Est. 1RM`.
String recordKindsText(AppLocalizations l10n, Set<RecordKind> kinds) => [
  for (final kind in RecordKind.values)
    if (kinds.contains(kind)) recordKindName(l10n, kind),
].join(', ');
