import '../../week_plan/calendar_day.dart';
import '../readiness.dart';
import '../readiness_advice.dart';
import '../readiness_confidence.dart';
import '../readiness_plan.dart';
import '../readiness_rules.dart';
import '../training_load.dart';
import 'snapshot_inputs.dart';

/// What the Readiness page says of [readiness], the morning of [day]: its
/// parts with their points, the warnings, what it suggests for the plan
/// and the line of advice.
Map<String, Object?> readinessDetails(
  SnapshotInputs inputs,
  CalendarDay day,
  Readiness readiness,
  TrainingLoad load,
) {
  final yesterday = inputs.history.on(day.addDays(-1))?.band;
  final level = readinessLevelOf(readiness);
  return {
    'source': readiness.source.name,
    'confidence': readinessConfidenceOf(readiness).name,
    if (readiness.learning) 'learning': true,
    'parts': [for (final part in readiness.parts) _part(readiness, part)],
    'weighted': brief(readiness.weighted),
    'warnings': [for (final w in readiness.warnings.all) _warning(w)],
    'warningPoints': brief(readiness.warnings.total),
    if (readiness.loadPenalty > 0) ...{
      'loadPenalty': brief(readiness.loadPenalty),
      'yesterdayStrain': brief(readiness.yesterdayStrain ?? 0),
    },
    'level': level.name,
    if (level == ReadinessLevel.lighter &&
        (readiness.bodySignalsOff || yesterday == ReadinessBand.low))
      'restFirst': true,
    ..._advice(inputs, day, readiness, load),
  };
}

Map<String, Object?> _part(Readiness readiness, ReadinessPart part) => {
  'part': part.kind.name,
  'points': brief(part.points),
  'weight': brief(100 * readiness.shareOf(part)),
  'value': ?switch (part.value) {
    final value? => brief(value),
    null => null,
  },
  'from': ?part.source?.name,
  'kind': ?part.baseline?.kind,
  ...rangeEntries(part.baseline?.normalRange),
};

Map<String, Object?> _warning(ReadinessWarning warning) => {
  'signal': warning.signal.name,
  'value': brief(warning.value),
  'fromMean': brief(warning.fromMean),
  'points': brief(warning.pointsOff),
  ...rangeEntries(warning.baseline.normalRange),
};

/// The line of the day and the session it names, as the app words it.
Map<String, Object?> _advice(
  SnapshotInputs inputs,
  CalendarDay day,
  Readiness readiness,
  TrainingLoad load,
) {
  final planned = inputs.plannedOn(day);
  final lifting = planned?.lifting ?? false;
  final expected = planned?.expectedStrain ?? double.infinity;
  final line = readinessLineOf(
    readiness: readiness,
    hardSessionPlanned: lifting && expected > ReadinessRules.lowTarget.high,
    liftingPlanned: lifting,
    cardioPlanned: planned?.cardio ?? false,
    holdZone: inHoldZone(readiness),
    load: load.status,
    sleepDebt: inputs.history.sleep.bankOn(day).debt,
    before: inputs.history.bandsBefore(day, 2),
  );
  return {'line': line.name, 'lineFor': ?planned?.name};
}
