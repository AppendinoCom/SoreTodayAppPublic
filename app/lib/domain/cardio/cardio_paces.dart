import 'dart:math' as math;

import 'cardio_modality.dart';

/// A stretch covered in one go: a whole session or one segment of it.
class CardioEffort {
  const CardioEffort({
    required this.modality,
    required this.meters,
    required this.seconds,
    required this.at,
  });

  final CardioModality modality;
  final num meters;
  final int seconds;
  final DateTime at;

  /// Seconds per kilometre.
  double get pace => seconds / (meters / 1000);
}

/// The time [effort] predicts over [meters] (Riegel: time grows with
/// distance to the power 1.06).
double predictSeconds(CardioEffort effort, num meters) =>
    effort.seconds * math.pow(meters / effort.meters, 1.06).toDouble();

/// Paces to train at, in seconds per kilometre, all worked out from the
/// pace one could hold over 5 km (or its equivalent on a machine).
class CardioPaces {
  const CardioPaces(this.fiveKPace, {this.isOwn = false});

  /// Seconds per kilometre over a hard 5 km.
  final double fiveKPace;

  /// Worked out from the lifter's own results, not a beginner's default.
  final bool isOwn;

  ({double from, double to}) get easy =>
      (from: fiveKPace * 1.22, to: fiveKPace * 1.38);
  ({double from, double to}) get long =>
      (from: fiveKPace * 1.28, to: fiveKPace * 1.42);
  ({double from, double to}) get tempo =>
      (from: fiveKPace * 1.06, to: fiveKPace * 1.12);
  ({double from, double to}) get interval =>
      (from: fiveKPace * 0.94, to: fiveKPace * 1.0);
  ({double from, double to}) get recovery =>
      (from: fiveKPace * 1.4, to: fiveKPace * 1.6);

  /// Predicted 5 km time in seconds.
  double get fiveKSeconds => fiveKPace * 5;
}

/// A beginner's 5 km pace per modality where a pace means something
/// without any results: a 36-minute 5 km run, a brisk 10-minute km walk,
/// and for a swim a steady 2:15 per 100 m (an hour and fifty minutes
/// over 5 km), which puts easy swimming near 2:45–3:05 per 100 m.
const _beginnerPaces = <CardioModality, double>{
  CardioModality.outdoorRun: 432,
  CardioModality.treadmill: 432,
  CardioModality.walk: 600,
  CardioModality.swim: 1350,
};

/// How far back results count for paces.
const paceLookBack = Duration(days: 56);

/// Efforts shorter than this say little about a sustained pace: a
/// kilometre, or 300 m in the water, where everything is four times
/// slower.
int _minimumMeters(CardioModality modality) =>
    modality == CardioModality.swim ? 300 : 1000;

/// The paces for [modality] from [efforts]: the best 5 km prediction of
/// the efforts on it within [paceLookBack] of [now]. Running outside and
/// on a treadmill share their results. Without any, a beginner's default
/// for running, walking and swimming, `null` for a machine: its sessions
/// go by effort alone.
CardioPaces? pacesFor(
  CardioModality modality,
  Iterable<CardioEffort> efforts, {
  required DateTime now,
}) {
  final since = now.subtract(paceLookBack);
  double? best;
  for (final effort in efforts) {
    if (!_sameFamily(effort.modality, modality)) continue;
    if (effort.at.isBefore(since) || effort.meters < _minimumMeters(modality)) {
      continue;
    }
    if (effort.seconds <= 0) continue;
    final fiveK = predictSeconds(effort, 5000) / 5;
    if (best == null || fiveK < best) best = fiveK;
  }
  if (best != null) return CardioPaces(best, isOwn: true);
  final beginner = _beginnerPaces[modality];
  return beginner == null ? null : CardioPaces(beginner);
}

bool _sameFamily(CardioModality a, CardioModality b) =>
    a == b || (a.isRunning && b.isRunning);
