/// A lifter's own change to a slot of a running program, in force from one
/// day of the run onwards: "from cycle 3, week 5, do shrugs with a barbell".
///
/// This is what makes an edit carry over to the following weeks.
class SlotChange {
  const SlotChange({
    required this.slotId,
    required this.cycle,
    required this.weekNumber,
    required this.dayId,
    this.patch,
    this.changedAt,
  });

  factory SlotChange.fromJson(Map<String, Object?> json) => SlotChange(
    slotId: json['slot']! as String,
    cycle: json['cycle']! as int,
    weekNumber: json['week']! as int,
    dayId: json['day']! as String,
    patch: json['patch'] as Map<String, Object?>?,
    changedAt: json['changedAt'] == null
        ? null
        : DateTime.parse(json['changedAt']! as String),
  );

  final String slotId;

  /// First cycle, week and day the change applies to.
  final int cycle;
  final int weekNumber;
  final String dayId;

  /// JSON merge patch of the slot's fields, applied after the program's own
  /// week patch. `null` goes back to what the program prescribes.
  final Map<String, Object?>? patch;
  final DateTime? changedAt;

  Map<String, Object?> toJson() => {
    'slot': slotId,
    'cycle': cycle,
    'week': weekNumber,
    'day': dayId,
    'patch': ?patch,
    'changedAt': ?changedAt?.toIso8601String(),
  };
}
