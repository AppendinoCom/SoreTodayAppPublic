import '../progression/progression_rule.dart';
import 'effort_tracking.dart';
import 'slot.dart';

/// An ordered list of slots: the unit a lifter starts a workout from.
///
/// Stands alone (a saved routine) or is one day of a [Program].
class Routine {
  const Routine({
    required this.id,
    required this.name,
    this.slots = const [],
    this.progression,
    this.effort,
    this.note,
    this.origin,
  });

  factory Routine.fromJson(Map<String, Object?> json) => Routine(
    id: json['id']! as String,
    name: json['name']! as String,
    slots: [
      for (final slot in (json['slots'] as List<Object?>? ?? const []))
        Slot.fromJson(slot! as Map<String, Object?>),
    ],
    progression: ProgressionRule.fromJson(json['progression']),
    effort: EffortTracking.fromJson(json['effort']),
    note: switch (json['note']) {
      final String note when note.trim().isNotEmpty => note,
      _ => null,
    },
    origin: json['origin'] as String?,
  );

  final String id;
  final String name;
  final List<Slot> slots;

  /// How the weights of its exercises move from session to session; a slot
  /// may follow a rule of its own. `null` is no rule.
  final ProgressionRule? progression;

  /// Whether a standalone routine tracks effort (RIR/RPE) whatever the
  /// app's setting says; `null` follows the setting. A program decides
  /// for its days instead (see `Program.effort`).
  final EffortTracking? effort;

  /// The lifter's note on the routine, shown when a workout of it is on:
  /// a cue, a setup, what the day is for. `null` for none.
  final String? note;

  /// The ready-made plan it was added from (`PlanOffer.id`), so the app can
  /// tell that the lifter has that one; it says nothing about how much of
  /// it is still the same. `null` for a routine of the lifter's own.
  final String? origin;

  bool get isRest => slots.isEmpty;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    if (slots.isNotEmpty) 'slots': [for (final slot in slots) slot.toJson()],
    if (progression != null && progression != ProgressionRule.none)
      'progression': progression!.jsonName,
    'effort': ?effort?.name,
    'note': ?note,
    'origin': ?origin,
  };

  /// The same routine with other [slots], a new [name], another rule or
  /// another [origin].
  Routine copyWith({
    String? id,
    String? name,
    List<Slot>? slots,
    ProgressionRule? progression,
    String? origin,
  }) => Routine(
    id: id ?? this.id,
    name: name ?? this.name,
    slots: slots ?? this.slots,
    progression: progression ?? this.progression,
    effort: effort,
    note: note,
    origin: origin ?? this.origin,
  );

  /// The same routine with [note]; blank takes it off.
  Routine withNote(String? note) => Routine(
    id: id,
    name: name,
    slots: slots,
    progression: progression,
    effort: effort,
    note: note == null || note.trim().isEmpty ? null : note,
    origin: origin,
  );

  /// The same routine tracking effort by [effort] (`null`: the setting).
  Routine withEffort(EffortTracking? effort) => Routine(
    id: id,
    name: name,
    slots: slots,
    progression: progression,
    effort: effort,
    note: note,
    origin: origin,
  );
}
