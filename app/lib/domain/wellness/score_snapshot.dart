import 'package:collection/collection.dart';

import '../cardio/heart_zones.dart';
import '../week_plan/calendar_day.dart';
import 'snapshot/snapshot_body.dart';
import 'snapshot/snapshot_inputs.dart';
import 'snapshot/snapshot_readiness.dart';
import 'snapshot/snapshot_sleep.dart';
import 'snapshot/snapshot_training.dart';

export 'snapshot/snapshot_changes.dart' show firstChangedDay;
export 'snapshot/snapshot_inputs.dart' show SnapshotInputs, TodayPlanned;

/// Version of the formulas and of the snapshot's shape. Raise it when a
/// formula, weight or threshold changes, or a day older than the ones the
/// app goes over anyway has to say more: the app then rewrites the
/// snapshots of its stored days once. A field added for the days the
/// trends show needs no new version, for a day that says less than it
/// would now is written again. 3 added what the numbers are made of,
/// Strain and load, Energy, the markers' normal ranges and the biological
/// age.
const wellnessAlgorithm = 3;

/// The key of the snapshot in a stored day's document.
const scoresKey = 'scores';

/// The key of the moment the numbers of a snapshot last changed.
const snapshotAtKey = 'at';

/// The numbers of [day] as this device works them out now, for the server
/// (docs/WELLNESS.md 1.7): the API, the web and MCP answer from it so the
/// formulas live in the app only. The app itself never reads it back; it
/// always recomputes. What the day does not have is left out. Muscle
/// recovery is not here: the server works it out from the log it already
/// has, by the same shared cases, so there is one number for it.
Map<String, Object?> scoreSnapshotOf(SnapshotInputs inputs, CalendarDay day) {
  final history = inputs.history;
  final sleep = history.sleepOn(day);
  final readiness = history.on(day);
  final load = loadOn(inputs, day);
  final checkIn = history.sleep.checkIns[day];
  final markers = markerDetails(inputs, day);
  final normals = scoreNormals(inputs, day);
  return {
    'algorithm': wellnessAlgorithm,
    'sleep': ?sleep.score,
    if (sleep.night != null) 'sleepNeeded': sleep.needed.minutes,
    'readiness': ?readiness?.score,
    'readinessBand': ?readiness?.band.name,
    'bodySignalsOff': ?readiness?.bodySignalsOff,
    // The check-in these numbers count, by when it was answered: whoever
    // has a later one knows they do not count it yet.
    'checkInAt': ?checkIn?.answeredAt.toUtc().toIso8601String(),
    if (readiness != null)
      'readinessDetails': readinessDetails(inputs, day, readiness, load),
    'sleepDetails': sleepDetails(sleep),
    'strain': strainDetails(inputs, day, readiness),
    'load': loadDetails(inputs, day, load),
    'energy': ?energyDetails(inputs, day),
    if (markers.isNotEmpty) 'markers': markers,
    if (normals.isNotEmpty) 'normals': normals,
    'age': ageDetails(inputs, day),
    'heartZones': ?_zones(inputs.zonesOn(day)),
  };
}

/// The lowest bpm of zones 2 to 5, and what they were worked out from.
Map<String, Object?>? _zones(AutomaticZones? automatic) => automatic == null
    ? null
    : {'lowers': automatic.zones.lowers, 'from': automatic.from.name};

/// The algorithm version a stored snapshot was computed with; `null`
/// without one.
int? snapshotAlgorithm(Object? scores) => switch (scores) {
  {'algorithm': final int version} => version,
  _ => null,
};

/// Whether the stored [scores] lack the numbers of today's formulas. One
/// from a newer app on another device is left as it is.
bool isOutdatedSnapshot(Object? scores) =>
    (snapshotAlgorithm(scores) ?? 0) < wellnessAlgorithm;

/// Whether [stored] says the same as [scores]; the moment it was written
/// does not count, nor does the order of its keys.
bool sameSnapshot(Object? stored, Map<String, Object?> scores) =>
    stored is Map<String, Object?> &&
    const DeepCollectionEquality().equals(
      {...stored}..remove(snapshotAtKey),
      scores,
    );
