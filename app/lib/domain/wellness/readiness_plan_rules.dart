/// The tunable values of Readiness → plan (docs/wellness/READINESS_PLAN.md
/// §11.10), beside `ReadinessRules`. Starting values to tune on real
/// data; every rule of the part reads them from here.
///
/// Values the part shares with code that already had them stay where they
/// are and are not repeated here:
/// - `lighterFromSets`: `ReadinessRules.lighterFromSets`;
/// - `easyOnlyShare`: the 66 % of `suggestCardio`
///   (`domain/cardio/cardio_suggestion.dart`);
/// - `smartMinSets`: `smartMinSets` (`domain/generator/goal_prescription.dart`);
/// - `planDaysKept`: `WellnessPrefs.skippedDaysKept`.
library;

abstract final class ReadinessPlanRules {
  /// A Moderate score under this is the *hold zone* (§11.3): the day's
  /// level is `hold`. From it up to High the day is as planned.
  static const holdBelow = 50;

  /// Reps in reserve added on a `lighter` day where a target exists.
  static const lighterRirAdd = 1;

  /// The weight of a lighter set without a RIR target, as a share of the
  /// held weight (§11.4.1).
  static const lowLoadShare = 0.95;

  /// The lowest share the weight grid may round a lighter set to; under it
  /// the weight is held.
  static const lowLoadFloor = 0.90;

  /// The main part of planned cardio on a `lighter` day (§11.5).
  static const lowCardioShare = 0.75;

  /// A lighter cardio session is at least this long, or as planned when
  /// the plan is shorter.
  static const lowCardioMinMinutes = 15;

  /// The effort cap of work segments on a `lighter` day (zone 2).
  static const lowCardioEffortCap = 5;

  /// The share of a Smart workout's working sets kept on a `lighter` day
  /// (§11.6).
  static const smartLowSetShare = 0.8;

  /// The longest cardio block of a Smart workout on a `lighter` day.
  static const smartLowBlockMinutes = 10;

  /// The soreness answer a score is worked out again with, to tell a sore
  /// day from a tired one (§11.6 rule 4): the middle of the 1–5 scale.
  static const neutralSoreness = 3;
}
