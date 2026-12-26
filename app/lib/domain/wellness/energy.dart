import 'dart:math' as math;

import '../week_plan/calendar_day.dart';
import 'sleep_day.dart';

/// The weights of Energy (docs/WELLNESS.md §7.2): starting values, named
/// so they can be tuned without touching the logic.
abstract final class EnergyRules {
  /// Points taken for each point of Strain.
  static const strainWeight = 0.45;

  /// Points taken for each step of the stress answer above [calmStress].
  static const stressWeight = 4.0;

  /// The stress answer that takes nothing; only answers above it count.
  static const calmStress = 2;

  /// The most steps of stress that count (5 − 2).
  static const stressSteps = 3;

  /// Points taken for each hour awake after [freeHours].
  static const awakeWeight = 2.5;

  /// The hours awake that take nothing.
  static const freeHours = 8.0;
}

/// Energy at one moment of a day and the four things it is made of: what
/// is left of this morning's Readiness after the training, the stress and
/// the hours awake.
class Energy {
  const Energy({
    required this.readiness,
    required this.strain,
    required this.hoursAwake,
    this.stress,
  });

  /// This morning's Readiness, the start.
  final int readiness;

  /// The Strain counted: so far, or done plus still planned for tonight.
  final double strain;

  /// The check-in's stress answer, 1 … 5; `null` without one (its term is
  /// then 0).
  final int? stress;

  /// Hours since waking.
  final double hoursAwake;

  /// The points the training takes.
  double get trainingPart => EnergyRules.strainWeight * strain;

  /// The points the stress answer takes: none up to 2, then 4 a step.
  double get stressPart {
    final answer = stress;
    if (answer == null) return 0;
    final steps = (answer - EnergyRules.calmStress).clamp(
      0,
      EnergyRules.stressSteps,
    );
    return EnergyRules.stressWeight * steps;
  }

  /// The points the hours awake take: none in the first 8, then 2.5 an
  /// hour.
  double get awakePart =>
      EnergyRules.awakeWeight * math.max(0, hoursAwake - EnergyRules.freeHours);

  /// The sum before rounding; can be under 0.
  double get exact => readiness - trainingPart - stressPart - awakePart;

  /// The number shown: rounded, held within 0 … 100.
  int get value => exact.round().clamp(0, 100);
}

/// The hours from [from] to [to], never under 0.
double hoursBetween(DateTime from, DateTime to) =>
    math.max(0, to.difference(from).inSeconds) / 3600;

/// When the lifter woke on [day]: the end of the main sleep the store
/// recorded, else the wake time typed in the check-in; `null` without a
/// night.
DateTime? wokeAtOf(SleepNight? night, CalendarDay day) => switch (night) {
  MeasuredNight(:final sleep) => sleep.end.toLocal(),
  LoggedNight(:final wakeTime) => day.at(wakeTime.hour, wakeTime.minute),
  null => null,
};

/// The first moment after [wokeAt] that the clock reads [minuteOfDay]
/// (minutes after midnight): the usual bedtime that ends this day awake,
/// past midnight when it is earlier on the clock than the wake time.
DateTime bedtimeAfter(DateTime wokeAt, int minuteOfDay) {
  final local = wokeAt.toLocal();
  var at = DateTime(
    local.year,
    local.month,
    local.day,
    minuteOfDay ~/ 60,
    minuteOfDay % 60,
  );
  if (!at.isAfter(local)) {
    at = DateTime(
      local.year,
      local.month,
      local.day + 1,
      minuteOfDay ~/ 60,
      minuteOfDay % 60,
    );
  }
  return at;
}

/// Energy now and by tonight for one day (§7.2).
class EnergyEstimate {
  const EnergyEstimate({
    required this.now,
    required this.at,
    required this.wokeAt,
    this.tonight,
    this.bedtime,
  });

  final Energy now;

  /// The moment [now] is for.
  final DateTime at;
  final DateTime wokeAt;

  /// The same sum at the usual bedtime with the training done and still
  /// planned; `null` without a usual bedtime.
  final Energy? tonight;
  final DateTime? bedtime;
}

/// Energy at [now] on a day: `null` without this morning's [readiness] or
/// without a wake time ([wokeAt]). [strainSoFar] is the Strain shown now;
/// [strainByTonight] the Strain of the load done plus the load still
/// planned (`null`: nothing planned, the same as so far). [usualBedtime]
/// in minutes after midnight; without it there is no *By tonight*. When
/// the usual bedtime has passed, tonight counts the hours awake so far.
EnergyEstimate? energyEstimateOf({
  required int? readiness,
  required DateTime? wokeAt,
  required DateTime now,
  required double strainSoFar,
  double? strainByTonight,
  int? stress,
  int? usualBedtime,
}) {
  if (readiness == null || wokeAt == null) return null;
  final awake = hoursBetween(wokeAt, now);
  final bedtime = usualBedtime == null
      ? null
      : bedtimeAfter(wokeAt, usualBedtime);
  return EnergyEstimate(
    now: Energy(
      readiness: readiness,
      strain: strainSoFar,
      stress: stress,
      hoursAwake: awake,
    ),
    at: now,
    wokeAt: wokeAt,
    bedtime: bedtime,
    tonight: bedtime == null
        ? null
        : Energy(
            readiness: readiness,
            strain: strainByTonight ?? strainSoFar,
            stress: stress,
            hoursAwake: math.max(awake, hoursBetween(wokeAt, bedtime)),
          ),
  );
}
