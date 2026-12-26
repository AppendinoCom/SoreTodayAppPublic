import 'dart:math' as math;

import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/baseline.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

/// Readinesses of known scores for the tests of Readiness → plan
/// (docs/wellness/READINESS_PLAN.md).
final planToday = CalendarDay(2026, 12, 15);

CheckIn planCheckIn({
  required int rested,
  required int soreness,
  required int stress,
}) => CheckIn(
  day: planToday,
  rested: rested,
  soreness: soreness,
  stress: stress,
  answeredAt: DateTime.utc(2026, 12, 15, 7),
);

/// From the check-in alone, with a logged [sleep] score when given. The
/// Body part alone is `100 × (rested − 1 + 5 − soreness + 5 − stress) / 12`:
/// 4 → 33 (Low), 5 → 42, 6 → 50, 7 → 58 (Moderate), 8 → 67 (High).
Readiness fromCheckIn({
  required int rested,
  int soreness = 3,
  int stress = 3,
  int? sleep,
}) => readinessOf(
  day: null,
  baselines: const {},
  checkIn: planCheckIn(rested: rested, soreness: soreness, stress: stress),
  sleepScore: sleep,
)!;

/// High (100): rested 5, not sore, calm.
Readiness get highDay => fromCheckIn(rested: 5, soreness: 1, stress: 1);

/// Moderate 58: as planned.
Readiness get moderateDay => fromCheckIn(rested: 4);

/// Moderate 42: the hold zone.
Readiness get holdDay => fromCheckIn(rested: 2);

/// Low 33, soreness at neutral: lighter.
Readiness get lowDay => fromCheckIn(rested: 1);

/// [readiness] with warnings of [points] off: from 8, body signals are
/// off.
Readiness withWarnings(Readiness readiness, {double points = 8}) => Readiness(
  parts: readiness.parts,
  warnings: Warnings([
    ReadinessWarning(
      signal: WarningSignal.breathing,
      value: 18,
      baseline: const Baseline(
        signal: BaselineSignal.respiratoryRate,
        state: BaselineState.ready,
        nights: 30,
        mean: 14,
        sd: 0.6,
      ),
      pointsOff: points,
    ),
  ]),
  loadPenalty: readiness.loadPenalty,
  source: readiness.source,
  soreness: readiness.soreness,
);

Baseline _heartBaseline(BaselineSignal signal, BaselineState state) => Baseline(
  signal: signal,
  state: state,
  nights: state == BaselineState.ready ? 30 : 10,
  mean: signal == BaselineSignal.hrv ? math.log(50) : 55,
  sd: signal == BaselineSignal.hrv ? 0.18 : 2.5,
  kind: signal == BaselineSignal.hrv ? 'sdnn' : 'night',
);

/// From the watch: the heart parts asked for, at the normal (HRV 50 ms,
/// heart rate 55) unless [hrvMs] or [bpm] say otherwise, each of a
/// baseline in [state]; with a measured [sleep] score and a [checkIn]
/// when given.
Readiness fromWatch({
  bool hrv = true,
  bool nightHr = true,
  double hrvMs = 50,
  double bpm = 55,
  BaselineState state = BaselineState.ready,
  int? sleep,
  CheckIn? checkIn,
}) => readinessOf(
  day: WellnessDay(
    day: planToday,
    hrv: hrv ? hrvMs : null,
    hrvKind: hrv ? HrvKind.sdnn : null,
    nightHr: nightHr ? bpm : null,
    restingKind: nightHr ? RestingKind.night : null,
  ),
  baselines: {
    if (hrv) BaselineSignal.hrv: _heartBaseline(BaselineSignal.hrv, state),
    if (nightHr)
      BaselineSignal.nightHr: _heartBaseline(BaselineSignal.nightHr, state),
  },
  checkIn: checkIn,
  sleepScore: sleep,
  sleepMeasured: true,
)!;
