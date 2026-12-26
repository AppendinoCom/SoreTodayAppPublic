import '../../../domain/plates/bar_kind.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../domain/tips/tip.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/effort_text.dart';
import '../../common/percent_text.dart';
import '../../common/unit_text.dart';
import '../workout_text.dart';
import 'rule_text.dart';

/// A stored weight with the lifter's unit: `82,5 kg`, `185 lb`.
String weightLabel(num kilograms, WeightUnit unit, String locale) =>
    '${formatWeight(kilograms, unit, locale)} ${unit.shownIn(locale)}';

/// What a tip suggests, as it is loaded and counted: `82,5 kg × 6-8`,
/// `60 kg` for a set without a rep target, `60 kg × 5+` for as many reps
/// as possible, `12 reps` without a weight, `35 s` for a time. With [rir],
/// the effort after it on [scale]: `60 kg · RIR 0`, `60 kg · RPE 10`.
String tipTarget(
  AppLocalizations l10n,
  SetTip tip,
  WeightUnit unit, {
  num? rir,
  EffortScale scale = EffortScale.rir,
  bool effortIsLimit = false,
}) {
  final locale = l10n.localeName;
  final seconds = tip.seconds;
  if (seconds != null) return l10n.secondsShort(seconds);
  final weight = tip.weight;
  final min = tip.repsMin;
  final max = tip.repsMax;
  if (weight == null && min != null && min == max) {
    return l10n.ruleRepsTarget(min);
  }
  final reps = min == null || max == null
      ? null
      : tip.orMore
      ? '$min+'
      : min == max
      ? '$max'
      : '$min-$max';
  return [
    [if (weight != null) weightLabel(weight, unit, locale), ?reps].join(' × '),
    if (rir != null)
      effortIsLimit
          ? effortLimitLabel(l10n, scale, rir)
          : effortLabel(l10n, scale, rir),
  ].join(' · ');
}

/// Why a tip says what it says, in a few words. A rule's step is counted
/// in the lifter's [unit].
String tipReason(
  AppLocalizations l10n,
  SetTip tip, {
  WeightUnit unit = WeightUnit.kg,
}) {
  final percent = ((tip.factor ?? 1) * 100).round();
  return switch (tip.reason) {
    TipReason.warmup => l10n.tipWarmup(percent),
    TipReason.warmupHistory =>
      tip.weight == tip.baseWeight
          ? l10n.tipWarmupHistory
          : l10n.tipWarmupHistoryScaled,
    TipReason.warmupAdjusted => l10n.tipWarmupAdjusted,
    TipReason.historyIncrease => l10n.tipHistoryIncrease,
    TipReason.historyDecrease => l10n.tipHistoryDecrease,
    TipReason.aimHigher => l10n.tipAimHigher(tip.baseReps ?? 0),
    TipReason.syncedToHeaviest => l10n.tipSynced,
    TipReason.sessionIncrease => l10n.tipSessionIncrease,
    TipReason.sessionTopHit => l10n.tipSessionTopHit,
    TipReason.sessionCarry => l10n.tipSessionCarry,
    TipReason.sessionDecrease => l10n.tipSessionDecrease,
    TipReason.warmupIncrease => l10n.tipWarmupIncrease,
    TipReason.warmupDecrease => l10n.tipWarmupDecrease,
    TipReason.warmupBased => l10n.tipWarmupBased,
    TipReason.deload => l10n.tipDeload(percent),
    TipReason.afterBreak => l10n.tipAfterBreak,
    TipReason.intro => l10n.tipIntro,
    TipReason.derived =>
      percent == 100 ? l10n.tipDerivedSame : l10n.tipDerived(percent),
    TipReason.rule => tip.rule == null ? '' : ruleReason(l10n, tip.rule!, unit),
    TipReason.readinessHold => l10n.tipReadinessHold,
    TipReason.readinessLighter => l10n.tipReadinessLighter,
    TipReason.percent => switch ((tip.percent, tip.oneRepMax)) {
      (final share?, final max?) => l10n.tipPercent(
        percentShare(l10n, share),
        weightLabel(max, unit, l10n.localeName),
      ),
      _ => '',
    },
  };
}

/// What the plates of an exercise go on, by name.
String barName(AppLocalizations l10n, BarKind bar) => switch (bar) {
  BarKind.barbell => l10n.settingsPlatesBarbell,
  BarKind.dumbbell => l10n.settingsPlatesDumbbell,
  BarKind.otherBar => l10n.settingsPlatesOtherBar,
  BarKind.ezBar => l10n.plateEzBar,
  BarKind.smithMachine => l10n.plateSmithBar,
  BarKind.trapBar => l10n.plateTrapBar,
  BarKind.none => l10n.plateNoBar,
};
