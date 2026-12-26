import 'dart:math' as math;

import 'sleep_rules.dart';

/// The sleep bank of the last nights (docs/WELLNESS.md §2.3).
class SleepBank {
  const SleepBank({required this.balance, required this.nights});

  /// Weighted minutes against the goal: below 0 is a debt.
  final double balance;

  /// Each night's minutes against the goal, newest first; `null` for a
  /// night without data.
  final List<double?> nights;

  /// The debt, 0 when the balance is not below 0.
  double get debt => math.max(0, -balance);
}

/// The bank of [slept], the minutes asleep and napped of the last nights
/// newest first (`null` for a night without data, which counts as 0),
/// against [goal]. Only the first [SleepRules.bankWeights] nights count.
SleepBank sleepBankOf(List<int?> slept, int goal) {
  const weights = SleepRules.bankWeights;
  var balance = 0.0;
  final nights = <double?>[];
  for (var i = 0; i < weights.length; i++) {
    final minutes = i < slept.length ? slept[i] : null;
    final against = minutes == null ? null : (minutes - goal).toDouble();
    nights.add(against);
    if (against != null) balance += weights[i] * against;
  }
  return SleepBank(balance: balance, nights: nights);
}

/// Sleep needed for a night and its three parts (§2.2).
class SleepNeeded {
  const SleepNeeded({
    required this.goal,
    required this.loadPoints,
    required this.debt,
  });

  /// The lifter's sleep goal, minutes.
  final int goal;

  /// The day's load points (§4.1).
  final double loadPoints;

  /// The sleep debt going into the night, minutes.
  final double debt;

  double get strainExtra => math.min(
    SleepRules.strainMostMinutes,
    loadPoints * SleepRules.strainMinutesPerPoint,
  );

  double get debtExtra =>
      math.min(SleepRules.debtMostMinutes, debt * SleepRules.debtShare);

  /// The minutes needed, exact.
  double get exact => math.min(
    goal + SleepRules.neededMostOverGoal,
    goal + strainExtra + debtExtra,
  );

  /// The minutes needed, whole.
  int get minutes => exact.round();
}
