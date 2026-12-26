import 'readiness.dart';

/// How sure a day's Readiness is (docs/wellness/READINESS_PLAN.md §11.7):
/// what it may say and change.
enum ReadinessConfidence {
  /// No Readiness (Sleep only, or nothing): no line, no offer.
  noScore,

  /// A Readiness without a heart part: from the check-in. It may ask, with
  /// soreness counted once, never apply on its own.
  checkInOnly,

  /// A heart part whose normal is still being learned, or a heart part
  /// without HRV and without Sleep: it may ask, never apply on its own.
  learning,

  /// A heart part with a learned normal and HRV or Sleep among the parts:
  /// it may also apply on its own when the lifter chose that.
  full;

  /// Whether the day's level may be applied without asking.
  bool get appliesOnItsOwn => this == full;
}

/// The confidence of [readiness], from what it is made of.
ReadinessConfidence readinessConfidenceOf(Readiness? readiness) {
  if (readiness == null) return ReadinessConfidence.noScore;
  if (!readiness.hasHeart) return ReadinessConfidence.checkInOnly;
  if (readiness.learning) return ReadinessConfidence.learning;
  final hasSleep = readiness.part(ReadinessPartKind.sleep) != null;
  if (!readiness.hasHrv && !hasSleep) return ReadinessConfidence.learning;
  return ReadinessConfidence.full;
}
