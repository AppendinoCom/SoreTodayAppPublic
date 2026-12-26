import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prefs_provider.dart';
import '../../domain/settings/effort_scale.dart';
import '../../l10n/generated/app_localizations.dart';
import 'formatting.dart';

export '../../domain/settings/effort_scale.dart';

/// The effort scale the lifter reads and types effort on.
final effortScaleProvider = Provider<EffortScale>(
  (ref) => ref.watch(
    prefsProvider.select(
      (prefs) => prefs.value?.effortScale ?? EffortScale.rir,
    ),
  ),
);

/// `RIR` or `RPE`.
String effortName(AppLocalizations l10n, EffortScale scale) => switch (scale) {
  EffortScale.rir => l10n.effortRir,
  EffortScale.rpe => l10n.effortRpe,
};

/// A stored RIR on [scale] as a number: `2`, or `8` on RPE.
String effortNumber(AppLocalizations l10n, EffortScale scale, num rir) =>
    formatNumber(scale.show(rir), l10n.localeName);

/// A target or a logged effort in words: `RIR 2`, `RPE 8`.
String effortLabel(AppLocalizations l10n, EffortScale scale, num rir) =>
    effortText(l10n, scale, effortNumber(l10n, scale, rir));

/// A range of RIR in words, low end first on either scale: `RIR 1-2`,
/// `RPE 8-9`; one number when both ends are the same.
String effortRangeLabel(
  AppLocalizations l10n,
  EffortScale scale,
  num rirMin,
  num rirMax,
) {
  final (low, high) = scale.range(rirMin, rirMax);
  final locale = l10n.localeName;
  return effortText(
    l10n,
    scale,
    low == high
        ? formatNumber(low, locale)
        : '${formatNumber(low, locale)}-${formatNumber(high, locale)}',
  );
}

/// [value] already on [scale], with the scale's name: `RPE 8-9`.
String effortText(AppLocalizations l10n, EffortScale scale, String value) =>
    switch (scale) {
      EffortScale.rir => l10n.rirTarget(value),
      EffortScale.rpe => l10n.rpeTarget(value),
    };

/// A target effort as a limit not to pass, for an intro or a deload week:
/// at least that many reps in reserve (`RIR 3+`), or at most that RPE
/// (`RPE ≤7`).
String effortLimitLabel(AppLocalizations l10n, EffortScale scale, num rir) {
  final value = effortNumber(l10n, scale, rir);
  return switch (scale) {
    EffortScale.rir => l10n.rirAtLeast(value),
    EffortScale.rpe => l10n.rpeAtMost(value),
  };
}
