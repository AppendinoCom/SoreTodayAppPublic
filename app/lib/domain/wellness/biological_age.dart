import 'dart:math' as math;

import '../week_plan/calendar_day.dart';
import 'biological_age_rules.dart';
import 'biomarkers.dart' show meanOf;
import 'sleep_day.dart';

/// The habits the biological age is read from (docs/WELLNESS.md part 9),
/// each a mean over its window; `null` where there was nothing to average.
class AgeHabits {
  const AgeHabits({
    required this.minutesPerWeek,
    required this.liftingDaysPerWeek,
    this.age,
    this.sleepHours,
    this.sleepNights = 0,
    this.nightHr,
    this.heartDays = 0,
    this.hrv,
    this.hrvDays = 0,
    this.stress,
    this.checkIns = 0,
  });

  /// Calendar age that year; `null` without a birth year.
  final int? age;

  /// Mean time asleep of the nights with data in the last 30 days.
  final double? sleepHours;
  final int sleepNights;

  /// Mean night heart rate (else the typed resting heart rate), bpm.
  final double? nightHr;
  final int heartDays;

  /// Mean HRV (else the typed one), ms.
  final double? hrv;
  final int hrvDays;

  /// Minutes of logged training and days with lifting, a week, over the
  /// last 14 days: always there, they come from the log.
  final double minutesPerWeek;
  final double liftingDaysPerWeek;

  /// Mean check-in stress, 1 to 5.
  final double? stress;
  final int checkIns;
}

enum AgeFactorKind { sleep, nightHr, hrv, activity, strength, stress }

/// One factor: what went in and the years it adds (positive) or takes
/// off (negative), rounded to [AgeRules.factorDecimals].
class AgeFactor {
  const AgeFactor({
    required this.kind,
    required this.years,
    required this.input,
    this.expected,
  });

  final AgeFactorKind kind;
  final double years;

  /// Hours, bpm, ms, minutes a week, days a week or the stress answer.
  final double input;

  /// For HRV: the value expected at the lifter's age, ms.
  final double? expected;
}

/// Why there is no estimate.
enum AgeMissing {
  /// No birth year: the calendar age is not known.
  birthYear,

  /// Fewer than [AgeRules.minimumSleepNights] days with a sleep value.
  sleep,
}

/// The estimate and what moves it. [factors] are the ones with data,
/// biggest first; [leftOut] the ones without.
class BiologicalAge {
  const BiologicalAge({
    required this.habits,
    required this.factors,
    required this.leftOut,
    this.missing,
  });

  final AgeHabits habits;
  final List<AgeFactor> factors;
  final List<AgeFactorKind> leftOut;

  /// `null` when there is an estimate.
  final AgeMissing? missing;

  int? get age => habits.age;

  /// The sum of the factors, held within ±[AgeRules.mostYears]; `null`
  /// without an estimate.
  double? get years {
    if (missing != null) return null;
    final sum = factors.fold(0.0, (s, f) => s + f.years);
    return sum.clamp(-AgeRules.mostYears, AgeRules.mostYears);
  }

  /// The estimate, to one decimal; `null` without one.
  double? get estimate {
    final years = this.years;
    final age = this.age;
    if (years == null || age == null) return null;
    return ((age + years) * 10).round() / 10;
  }
}

/// The biological age of [habits]: `age + (Σ factors, held within ±12)`.
BiologicalAge biologicalAgeOf(AgeHabits habits) {
  final age = habits.age;
  final sleep = habits.sleepHours;
  final heart = habits.nightHr;
  final hrv = habits.hrv;
  final stress = habits.stress;
  final all = <AgeFactorKind, AgeFactor?>{
    AgeFactorKind.sleep: sleep == null
        ? null
        : _factor(AgeFactorKind.sleep, sleepYears(sleep), sleep),
    AgeFactorKind.nightHr: heart == null
        ? null
        : _factor(AgeFactorKind.nightHr, heartRateYears(heart), heart),
    AgeFactorKind.hrv: hrv == null || age == null
        ? null
        : _factor(
            AgeFactorKind.hrv,
            hrvYears(hrv, age),
            hrv,
            expected: expectedHrv(age),
          ),
    AgeFactorKind.activity: _factor(
      AgeFactorKind.activity,
      activityYears(habits.minutesPerWeek),
      habits.minutesPerWeek,
    ),
    AgeFactorKind.strength: _factor(
      AgeFactorKind.strength,
      strengthYears(habits.liftingDaysPerWeek),
      habits.liftingDaysPerWeek,
    ),
    AgeFactorKind.stress: stress == null
        ? null
        : _factor(AgeFactorKind.stress, stressYears(stress), stress),
  };
  final factors = [...all.values.nonNulls]
    ..sort((a, b) => b.years.abs().compareTo(a.years.abs()));
  return BiologicalAge(
    habits: habits,
    factors: factors,
    leftOut: [
      for (final MapEntry(:key, :value) in all.entries)
        if (value == null) key,
    ],
    missing: age == null
        ? AgeMissing.birthYear
        : habits.sleepNights < AgeRules.minimumSleepNights
        ? AgeMissing.sleep
        : null,
  );
}

AgeFactor _factor(
  AgeFactorKind kind,
  double years,
  double input, {
  double? expected,
}) {
  final scale = math.pow(10, AgeRules.factorDecimals);
  // Through a string first, so 1.035 (1.0349999… in binary) rounds to
  // 1.04 as written.
  final shifted = double.parse((years * scale).toStringAsFixed(6));
  return AgeFactor(
    kind: kind,
    years: shifted.round() / scale,
    input: input,
    expected: expected,
  );
}

/// Under 7 h: `(7 − hours) × 1.2`; over 9 h: `(hours − 9) × 0.8`;
/// otherwise −0.6.
double sleepYears(double hours) {
  if (hours < AgeRules.sleepShortUnder) {
    return (AgeRules.sleepShortUnder - hours) * AgeRules.sleepShortPerHour;
  }
  if (hours > AgeRules.sleepLongOver) {
    return (hours - AgeRules.sleepLongOver) * AgeRules.sleepLongPerHour;
  }
  return AgeRules.sleepInRange;
}

/// `(mean − 62) × 0.15`, held within −3 … +4.
double heartRateYears(double bpm) =>
    ((bpm - AgeRules.heartRatePivot) * AgeRules.heartRatePerBeat).clamp(
      AgeRules.heartRateLeast,
      AgeRules.heartRateMost,
    );

/// `62 − 0.55 × (age − 20)` ms.
double expectedHrv(int age) =>
    AgeRules.hrvAt20 - AgeRules.hrvPerYearOfAge * (age - AgeRules.hrvAgeFrom);

/// `(expected − mean) × 0.06`, held within −3 … +3.
double hrvYears(double ms, int age) =>
    ((expectedHrv(age) - ms) * AgeRules.hrvPerMs).clamp(
      AgeRules.hrvLeast,
      AgeRules.hrvMost,
    );

double activityYears(double minutesPerWeek) {
  for (final (from, years) in AgeRules.activitySteps) {
    if (minutesPerWeek >= from) return years;
  }
  return AgeRules.activityUnder;
}

double strengthYears(double daysPerWeek) {
  for (final (from, years) in AgeRules.strengthSteps) {
    if (daysPerWeek >= from) return years;
  }
  return AgeRules.strengthUnder;
}

double stressYears(double mean) {
  if (mean >= AgeRules.stressHighFrom) return AgeRules.stressHigh;
  if (mean > AgeRules.stressRaisedOver) return AgeRules.stressRaised;
  return AgeRules.stressLow;
}

/// The habits for [on] from the nights, heart values and check-ins in
/// [sleep] (the 30 days up to [on]) and from the log (the 14 days up to
/// [on]): [trainingMinutes] of a day, and whether the lifter [lifted] on
/// it. A watch value wins over a typed one of the same day.
AgeHabits ageHabitsOf({
  required SleepInputs sleep,
  required CalendarDay on,
  required double Function(CalendarDay day) trainingMinutes,
  required bool Function(CalendarDay day) lifted,
  int? birthYear,
}) {
  final asleep = <double>[], heart = <double>[], hrv = <double>[];
  final stress = <double>[];
  for (var back = 0; back < AgeRules.habitDays; back++) {
    final day = on.addDays(-back);
    final stored = sleep.days[day];
    final checkIn = sleep.checkIns[day];
    if (sleep.nightOf(day)?.asleepMinutes case final minutes?) {
      asleep.add(minutes / 60);
    }
    if (stored?.nightHr ?? checkIn?.restingHr?.toDouble() case final hr?) {
      heart.add(hr);
    }
    if (stored?.hrv ?? checkIn?.hrv case final ms? when ms > 0) hrv.add(ms);
    if (checkIn != null) stress.add(checkIn.stress.toDouble());
  }
  var minutes = 0.0, liftingDays = 0;
  for (var back = 0; back < AgeRules.trainingDays; back++) {
    final day = on.addDays(-back);
    minutes += trainingMinutes(day);
    if (lifted(day)) liftingDays++;
  }
  const weeks = AgeRules.trainingDays / 7;
  return AgeHabits(
    age: birthYear == null ? null : on.year - birthYear,
    sleepHours: meanOf(asleep),
    sleepNights: asleep.length,
    nightHr: meanOf(heart),
    heartDays: heart.length,
    hrv: meanOf(hrv),
    hrvDays: hrv.length,
    stress: meanOf(stress),
    checkIns: stress.length,
    minutesPerWeek: minutes / weeks,
    liftingDaysPerWeek: liftingDays / weeks,
  );
}
