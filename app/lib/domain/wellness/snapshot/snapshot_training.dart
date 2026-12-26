import '../../week_plan/calendar_day.dart';
import '../energy.dart';
import '../load_points.dart';
import '../readiness.dart';
import '../readiness_advice.dart';
import '../readiness_rules.dart';
import '../strain.dart';
import '../training_load.dart';
import 'snapshot_inputs.dart';

/// The training load of [day] against the usual week.
TrainingLoad loadOn(SnapshotInputs inputs, CalendarDay day) =>
    trainingLoadOf(inputs.history.loads, day, logStart: inputs.logStart);

/// The Strain of [day], where its scale comes from, the range [readiness]
/// sets for it and the sessions behind it.
Map<String, Object?> strainDetails(
  SnapshotInputs inputs,
  CalendarDay day,
  Readiness? readiness,
) {
  final strain = dayStrainOf(inputs.history.loads, day);
  final target = readiness == null ? null : strainTargetOf(readiness.band);
  final expected = inputs.plannedOn(day)?.expectedStrain;
  final sessions = inputs.sessions[day] ?? const [];
  return {
    'value': strain.shown,
    'lifting': brief(strain.load.lifting),
    'cardio': brief(strain.load.cardio),
    if (strain.usualDay case final usual?) ...{
      'usualDay': brief(usual),
      'usualDayReads': strain.usualDayReads,
    },
    if (target != null)
      'target': rangeEntries((low: target.low, high: target.high)),
    if (expected != null) 'planned': expected.round(),
    if (sessions.isNotEmpty)
      'sessions': [for (final session in sessions) _session(session)],
  };
}

Map<String, Object?> _session(SessionLoad session) => {
  'workout': session.workout.id,
  if (session.hardSets > 0) 'hardSets': session.hardSets,
  if (session.easySets > 0) 'easySets': session.easySets,
  if (session.lifting > 0) 'lifting': brief(session.lifting),
  if (session.cardio.isNotEmpty)
    'cardio': [
      for (final cardio in session.cardio)
        {
          'exercise': cardio.exerciseId,
          'points': brief(cardio.points),
          'minutes': brief(cardio.minutes),
          if (cardio.weight case final weight?) 'weight': brief(weight),
          if (cardio.zoneMinutes case final zones?)
            'zones': [for (final minutes in zones) brief(minutes)],
        },
    ],
};

/// The last 7 days against the usual week, with the six blocks of the
/// chart, oldest first.
Map<String, Object?> loadDetails(
  SnapshotInputs inputs,
  CalendarDay day,
  TrainingLoad load,
) {
  Map<String, Object?> parts(DayLoad of) => {
    'lifting': brief(of.lifting),
    'cardio': brief(of.cardio),
  };
  final ratio = load.ratio;
  final scores = inputs.history.scoresUpTo(day, ReadinessRules.recoveringDays);
  return {
    'status': load.status.name,
    ...parts(load.week),
    if (ratio != null) 'usual': brief(load.usual),
    if (ratio != null) 'ratio': brief(ratio),
    if (notRecoveringWell(load.status, scores)) 'notRecovering': true,
    'weeks': [
      for (final week in weeklyLoadsOf(inputs.history.loads, day)) parts(week),
    ],
  };
}

/// The minutes awake the course of Energy is written for.
const _energyMinutes = 24 * 60;

/// Energy over today: the number from each moment it changes, counted in
/// minutes after waking, as long as nothing more is trained. So whoever
/// shows it later reads the number of that moment and works nothing out.
/// `null` on another day, without a Readiness or without a wake time.
Map<String, Object?>? energyDetails(SnapshotInputs inputs, CalendarDay day) {
  if (inputs.today?.day != day) return null;
  final sleep = inputs.history.sleep;
  final readiness = inputs.history.scoreOn(day);
  final wokeAt = wokeAtOf(sleep.nightOf(day), day);
  if (readiness == null || wokeAt == null) return null;
  final estimate = energyEstimateOf(
    readiness: readiness,
    wokeAt: wokeAt,
    now: wokeAt,
    strainSoFar: dayStrainOf(inputs.history.loads, day).shown.toDouble(),
    strainByTonight: inputs.today?.expectedStrain?.roundToDouble(),
    stress: sleep.checkIns[day]?.stress,
    usualBedtime: sleep.usualBedtimeBefore(day.addDays(1)),
  );
  if (estimate == null) return null;
  final start = estimate.now;
  final tonight = estimate.tonight;
  return {
    'wokeAt': wokeAt.toUtc().toIso8601String(),
    'strain': brief(start.strain),
    'trainingPoints': brief(start.trainingPart),
    'stress': ?start.stress,
    'stressPoints': brief(start.stressPart),
    'course': _course(start),
    if (tonight != null) ...{
      'tonight': tonight.value,
      'tonightStrain': brief(tonight.strain),
      'bedtime': estimate.bedtime!.toUtc().toIso8601String(),
    },
  };
}

List<Map<String, Object?>> _course(Energy start) {
  final course = <Map<String, Object?>>[];
  int? last;
  for (var minute = 0; minute <= _energyMinutes; minute++) {
    final value = Energy(
      readiness: start.readiness,
      strain: start.strain,
      stress: start.stress,
      hoursAwake: minute / 60,
    ).value;
    if (value == last) continue;
    last = value;
    course.add({'after': minute, 'value': value});
  }
  return course;
}
