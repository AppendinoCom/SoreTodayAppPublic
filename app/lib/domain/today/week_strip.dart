import '../library/muscles.dart';
import '../recovery/recovery.dart';
import '../recovery/recovery_summary.dart';
import '../week_plan/calendar_day.dart';
import '../week_planner/planned_session.dart';

/// How a day of this week shows in Today's week strip.
enum StripMark {
  /// Something was trained.
  trained,

  /// Lifting is planned and not done yet.
  lifting,

  /// Only cardio is planned and not done yet.
  cardio,

  /// Nothing planned and nothing done.
  free,
}

/// One day of the week strip.
class StripDay {
  const StripDay({required this.day, required this.mark, this.isToday = false});

  final CalendarDay day;
  final StripMark mark;
  final bool isToday;
}

/// Monday to Sunday of [today]'s week: each day [trained] or as [planned]
/// (rest leaves a day free). A day planned before today and not trained
/// shows free: the strip shows what happened, the plan says what is
/// missed.
List<StripDay> weekStrip({
  required CalendarDay today,
  required Set<CalendarDay> trained,
  required Map<CalendarDay, Set<PlannedKind>> planned,
}) => [
  for (final day in today.week)
    StripDay(
      day: day,
      isToday: day == today,
      mark: trained.contains(day)
          ? StripMark.trained
          : today.isAfter(day)
          ? StripMark.free
          : _plannedMark(planned[day] ?? const {}),
    ),
];

StripMark _plannedMark(Set<PlannedKind> kinds) =>
    kinds.contains(PlannedKind.strength)
    ? StripMark.lifting
    : kinds.contains(PlannedKind.cardio)
    ? StripMark.cardio
    : StripMark.free;

/// The parts of the body the week strip and the rest day speak of.
enum BodyPart {
  /// Quads, hamstrings, glutes, calves.
  legs,

  /// Chest, shoulders and triceps: what pushes.
  push,

  /// Back and biceps: what pulls.
  pull;

  List<MuscleRegion> get regions => switch (this) {
    BodyPart.legs => const [MuscleRegion.legs],
    BodyPart.push => const [MuscleRegion.chest, MuscleRegion.shoulders],
    BodyPart.pull => const [MuscleRegion.back, MuscleRegion.arms],
  };
}

/// How a [part] of the body stands: the mean freshness of its regions.
class PartRecovery {
  const PartRecovery({
    required this.part,
    required this.freshness,
    this.readyAt,
  });

  final BodyPart part;

  /// 0 (just trained hard) to 1 (fresh).
  final double freshness;

  /// When its last tired muscle is ready again; `null` when none is tired.
  final DateTime? readyAt;

  bool get isFresh => freshness >= readyFreshness;
}

/// Legs, then pushing, then pulling muscles.
List<PartRecovery> partRecovery(RecoveryState state) => [
  for (final part in BodyPart.values) _partOf(state, part),
];

PartRecovery _partOf(RecoveryState state, BodyPart part) {
  final regions = part.regions;
  final freshness =
      regions.map(state.freshnessOfRegion).reduce((a, b) => a + b) /
      regions.length;
  DateTime? readyAt;
  for (final region in regions) {
    for (final muscle in musclesOfRegion(state, region)) {
      final ready = muscle.readyAt;
      if (muscle.freshness >= readyFreshness || ready == null) continue;
      if (readyAt == null || ready.isAfter(readyAt)) readyAt = ready;
    }
  }
  return PartRecovery(part: part, freshness: freshness, readyAt: readyAt);
}

/// The one line of recovery under the week strip: legs, and the upper
/// body as one, each recovering or fresh. `null` before anything was
/// trained in the time recovery looks back.
({bool legsFresh, bool upperFresh})? recoveryLine(RecoveryState state) {
  if (state.muscles.every((m) => m.lastTrainedAt == null)) return null;
  final parts = partRecovery(state);
  final legs = parts.firstWhere((p) => p.part == BodyPart.legs);
  final upper = parts.where((p) => p.part != BodyPart.legs);
  return (legsFresh: legs.isFresh, upperFresh: upper.every((p) => p.isFresh));
}
