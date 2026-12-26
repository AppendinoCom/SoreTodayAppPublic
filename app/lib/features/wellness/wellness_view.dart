import 'dart:math' as math;

import '../../domain/wellness/baseline.dart';
import '../../domain/wellness/wellness_day.dart';
import '../../domain/wellness/wellness_rules.dart';

/// Why the Readiness and Sleep dials are empty (docs/WELLNESS.md §5.2).
/// Their scores come in later slices; until then each dial is drawn empty
/// with the reason that applies first.
enum ScoresState {
  /// No health store connected (and no check-in): one Strain card and the
  /// card that says what connecting adds (W2).
  notConnected,

  /// Connected before Wellness read sleep and heart data: the question for
  /// them was never asked (W5).
  needsAccess,

  /// Nothing came in for the night (W3).
  noNight,

  /// Fewer nights than a ready baseline (W4).
  learning,

  /// The night and the baseline are there; the score is not calculated
  /// yet.
  notScored,
}

/// What the dial row shows for a day.
class ScoresView {
  const ScoresView({required this.state, this.nights = 0, this.asleepMinutes});

  final ScoresState state;

  /// Valid nights in the heart baselines (the more of HRV and night heart
  /// rate).
  final int nights;

  /// Minutes asleep of the day's main sleep.
  final int? asleepMinutes;

  /// The step the Learning counter shows: of 7 nights, then of 21.
  int get learningOf => nights < baselineMinimumNights
      ? baselineMinimumNights
      : baselineReadyNights;
}

/// The dials' state for [day], the stored day (`null` without one).
ScoresView scoresViewOf({
  required bool connected,
  required bool asked,
  required WellnessDay? day,
  required Map<BaselineSignal, Baseline> baselines,
}) {
  if (!connected) return const ScoresView(state: ScoresState.notConnected);
  if (!asked) return const ScoresView(state: ScoresState.needsAccess);
  final asleep = day?.sleep?.asleepMinutes;
  if (day == null ||
      (day.sleep == null && day.hrv == null && day.nightHr == null)) {
    return const ScoresView(state: ScoresState.noNight);
  }
  final nights = math.max(
    baselines[BaselineSignal.hrv]?.nights ?? 0,
    baselines[BaselineSignal.nightHr]?.nights ?? 0,
  );
  return ScoresView(
    state: nights < baselineReadyNights
        ? ScoresState.learning
        : ScoresState.notScored,
    nights: nights,
    asleepMinutes: asleep,
  );
}
