import '../../domain/model/percent_target.dart';
import '../../domain/progression/percent_load.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import 'formatting.dart';
import 'unit_text.dart';

/// Says a planned percentage in words, with what it comes to.
typedef PercentText = String Function(PercentTarget percent);

/// A planned percentage of a one-rep max: `75% · 90 kg`,
/// `75–80% · 90–95 kg`; `75% 1RM` while the maximum is not known.
/// [maxName] is the exercise the maximum is of where that is another one:
/// `75% of Back Squat · 90 kg`.
String percentText(
  AppLocalizations l10n,
  PercentTarget percent, {
  PercentLoad? load,
  WeightUnit unit = WeightUnit.kg,
  String? maxName,
}) {
  final share = percentShare(l10n, percent);
  if (load == null) {
    return maxName == null
        ? l10n.percentOfMax(share)
        : l10n.percentOfExercise(share, maxName);
  }
  return [
    maxName == null
        ? l10n.percentShare(share)
        : l10n.percentOfExercise(share, maxName),
    percentWeight(l10n, percent, load, unit),
  ].join(' · ');
}

/// What [percent] comes to alone: `90 kg`, `90–95 kg`.
String percentWeight(
  AppLocalizations l10n,
  PercentTarget percent,
  PercentLoad load,
  WeightUnit unit,
) {
  final (:from, :to) = load.of(percent);
  final range = _range(l10n, unit.fromKg(from), unit.fromKg(to));
  return '$range ${unit.shownIn(l10n.localeName)}';
}

/// The number itself, without its sign: `75`, `72.5–75`.
String percentShare(AppLocalizations l10n, PercentTarget percent) =>
    _range(l10n, percent.min, percent.max);

String _range(AppLocalizations l10n, num from, num to) {
  final low = formatNumber(from, l10n.localeName);
  final high = formatNumber(to, l10n.localeName);
  return low == high ? low : '$low–$high';
}
