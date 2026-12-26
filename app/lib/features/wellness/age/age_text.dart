import 'package:intl/intl.dart';

import '../../../domain/wellness/biological_age.dart';
import '../../../l10n/generated/app_localizations.dart';

/// A number of years to one decimal: `34.3`, `3.7`.
String yearsText(AppLocalizations l10n, double years) =>
    NumberFormat('0.0', l10n.localeName).format(years);

/// A factor's years with its sign: `−1.5`, `+0.2`.
String signedYears(AppLocalizations l10n, double years) =>
    '${years < 0 ? '−' : '+'}${yearsText(l10n, years.abs())}';

/// The gap to calendar age in words: `3.7 years under your age of 38`.
String gapText(AppLocalizations l10n, BiologicalAge age) {
  final years = age.estimate! - age.age!;
  final gap = yearsText(l10n, years.abs());
  if (gap == yearsText(l10n, 0)) return l10n.baSameAsAge(age.age!);
  return years < 0
      ? l10n.baUnderAge(gap, age.age!)
      : l10n.baOverAge(gap, age.age!);
}

String factorName(AppLocalizations l10n, AgeFactorKind kind) => switch (kind) {
  AgeFactorKind.sleep => l10n.wlSleep,
  AgeFactorKind.nightHr => l10n.wlNightHr,
  AgeFactorKind.hrv => l10n.wlHrv,
  AgeFactorKind.activity => l10n.baActivity,
  AgeFactorKind.strength => l10n.baStrength,
  AgeFactorKind.stress => l10n.baStress,
};

/// What went into a factor: `260 min of training a week`.
String factorInput(AppLocalizations l10n, AgeFactor factor, int? age) {
  final one = NumberFormat('0.0', l10n.localeName);
  final whole = NumberFormat('0', l10n.localeName);
  final input = factor.input;
  return switch (factor.kind) {
    AgeFactorKind.sleep =>
      input >= 7 && input <= 9
          ? l10n.baSleepInRange(one.format(input))
          : l10n.baSleepInput(one.format(input)),
    AgeFactorKind.nightHr => l10n.baHeartInput(whole.format(input)),
    AgeFactorKind.hrv => l10n.baHrvInput(
      whole.format(input),
      whole.format(factor.expected ?? 0),
      age ?? 0,
    ),
    AgeFactorKind.activity => l10n.baActivityInput(whole.format(input)),
    AgeFactorKind.strength =>
      input == 0
          ? l10n.baStrengthNone
          : input == 1
          ? l10n.baStrengthOne
          : l10n.baStrengthInput(
              NumberFormat('0.#', l10n.localeName).format(input),
            ),
    AgeFactorKind.stress => l10n.baStressInput(one.format(input)),
  };
}

/// What a factor left out needs. HRV with values but no birth year needs
/// the age its curve is drawn for.
String factorNeeds(
  AppLocalizations l10n,
  BiologicalAge age,
  AgeFactorKind kind,
) => switch (kind) {
  AgeFactorKind.hrv when age.age == null && age.habits.hrv != null =>
    l10n.baNeedsBirthYearShort,
  AgeFactorKind.sleep => l10n.baNeedsSleep,
  AgeFactorKind.nightHr => l10n.baNeedsHeart,
  AgeFactorKind.hrv => l10n.baNeedsHrv,
  AgeFactorKind.stress => l10n.baNeedsStress,
  AgeFactorKind.activity || AgeFactorKind.strength => '',
};

/// The sum written out: `38 − 1.5 − 1.0 + 0.2`, or with the sum held at
/// 12 years, `45 + 12.0`.
String sumText(AppLocalizations l10n, BiologicalAge age) {
  final years = age.years!;
  final sum = age.factors.fold(0.0, (s, f) => s + f.years);
  if ((sum - years).abs() > 1e-9) {
    return '${age.age} ${signedYears(l10n, years).replaceFirst(RegExp('^.'), years < 0 ? '− ' : '+ ')}';
  }
  final parts = [
    for (final f in age.factors)
      '${f.years < 0 ? '−' : '+'} ${yearsText(l10n, f.years.abs())}',
  ];
  return '${age.age} ${parts.join(' ')}';
}
