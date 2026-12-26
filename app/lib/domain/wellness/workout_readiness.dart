import 'readiness.dart';

/// How a workout is eased for Readiness
/// (docs/wellness/READINESS_PLAN.md §11.4): what the weight tips, the
/// progression rules and the workout's banner read.
enum ReadinessEase {
  /// An ordinary workout.
  none,

  /// *Keep weights*: no increase on any lift, sets and RIR as planned.
  hold,

  /// *Go lighter*: one set fewer from three, one more rep in reserve
  /// where a target exists, no increase, 95 % on sets without a target.
  lighter,
}

/// The workout's mark (§11.8): the level it was started at, the morning's
/// band and score, and what the applier changed, so *Undo* after the
/// start can put it back. Health data: never logged.
///
/// `null` on a workout means an ordinary one; old rows and old apps have
/// none.
class WorkoutReadiness {
  const WorkoutReadiness({
    required this.level,
    this.band,
    this.score,
    this.removed = const {},
    this.patched = const [],
    this.cardio = const {},
  }) : assert(level != ReadinessEase.none);

  /// Reads the stored mark; `null` when it is not one (or is
  /// [ReadinessEase.none]).
  static WorkoutReadiness? fromJson(Object? json) {
    if (json is! Map) return null;
    final level = _byName(ReadinessEase.values, json['level']);
    if (level == null || level == ReadinessEase.none) return null;
    final score = json['score'];
    final removed = json['removed'];
    final patched = json['patched'];
    final cardio = json['cardio'];
    return WorkoutReadiness(
      level: level,
      band: _byName(ReadinessBand.values, json['band']),
      score: score is num ? score.round() : null,
      removed: {
        if (removed is Map)
          for (final MapEntry(:key, :value) in removed.entries)
            if (key is String && value is List)
              key: [
                for (final index in value)
                  if (index is num) index.toInt(),
              ],
      },
      patched: [
        if (patched is List)
          for (final id in patched)
            if (id is String) id,
      ],
      cardio: {
        if (cardio is Map)
          for (final MapEntry(:key, :value) in cardio.entries)
            if (key is String && value is Map)
              key: {
                for (final MapEntry(key: group, :value) in value.entries)
                  if (group is String) group: value,
              },
      },
    );
  }

  /// [ReadinessEase.hold] or [ReadinessEase.lighter].
  final ReadinessEase level;
  final ReadinessBand? band;
  final int? score;

  /// The working sets the applier took out, by slot id: their indexes
  /// among the slot's working sets.
  final Map<String, List<int>> removed;

  /// The slots the applier gave one more rep in reserve.
  final List<String> patched;

  /// The cardio slots the applier eased (§11.5), by slot id: their set
  /// lists as they were before (`warmups`, `sets`, `extensions`, as
  /// `Slot.toJson` writes them), so *Undo* puts them back.
  final Map<String, Map<String, Object?>> cardio;

  WorkoutReadiness copyWith({
    Map<String, List<int>>? removed,
    List<String>? patched,
    Map<String, Map<String, Object?>>? cardio,
  }) => WorkoutReadiness(
    level: level,
    band: band,
    score: score,
    removed: removed ?? this.removed,
    patched: patched ?? this.patched,
    cardio: cardio ?? this.cardio,
  );

  /// The mark without the morning's band and score, the health data in it.
  WorkoutReadiness withoutScore() => WorkoutReadiness(
    level: level,
    removed: removed,
    patched: patched,
    cardio: cardio,
  );

  /// This mark with the band and score of [other] where it came without
  /// them, as from an automatic backup.
  WorkoutReadiness withScoreOf(WorkoutReadiness? other) =>
      other == null || other.level != level || band != null || score != null
      ? this
      : WorkoutReadiness(
          level: level,
          band: other.band,
          score: other.score,
          removed: removed,
          patched: patched,
          cardio: cardio,
        );

  Map<String, Object?> toJson() => {
    'level': level.name,
    if (band != null) 'band': band!.name,
    if (score != null) 'score': score,
    if (removed.isNotEmpty) 'removed': removed,
    if (patched.isNotEmpty) 'patched': patched,
    if (cardio.isNotEmpty) 'cardio': cardio,
  };
}

/// Whether [mark] eased the cardio and nothing of the lifts: a cardio
/// workout made easier (§11.5), said as such.
bool easedCardioOnly(WorkoutReadiness mark) =>
    mark.cardio.isNotEmpty && mark.removed.isEmpty && mark.patched.isEmpty;

/// How the workout marked [mark] is eased; [ReadinessEase.none] without a
/// mark.
ReadinessEase easeOf(WorkoutReadiness? mark) =>
    mark?.level ?? ReadinessEase.none;

T? _byName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}
