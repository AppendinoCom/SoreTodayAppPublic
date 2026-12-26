import 'cardio_equipment.dart';
import 'cardio_modality.dart';

/// Where an activity stands in the list the lifter chooses from.
enum ActivityGroup {
  /// Done on equipment the current gym has (every machine when no gym is
  /// chosen).
  atGym,

  /// Needs no equipment: outside, or a sport of the lifter's own.
  noEquipment,

  /// Needs equipment the current gym does not have: still offered, after
  /// the rest.
  elsewhere,

  /// Not among the activities the lifter does: still there to start by
  /// hand, last of all.
  skipped,
}

/// One activity of the list and its group.
class ActivityOption {
  const ActivityOption(this.modality, this.group);

  final CardioModality modality;
  final ActivityGroup group;

  @override
  bool operator ==(Object other) =>
      other is ActivityOption &&
      other.modality == modality &&
      other.group == group;

  @override
  int get hashCode => Object.hash(modality, group);
}

/// Every cardio activity of the catalogue, grouped and in order: those
/// the gym with the catalogue [items] has equipment for, then those that
/// need none, then the rest. Without a gym (`null`) every machine counts
/// as there. What the lifter does not do ([skipped]) comes last whatever
/// it needs. Within a group, [recent] (most recent first) lead, then the
/// catalogue's order.
List<ActivityOption> activityOptions(
  Set<String>? items, {
  List<CardioModality> recent = const [],
  Set<CardioModality> skipped = const {},
}) {
  ActivityGroup groupOf(CardioModality modality) {
    if (skipped.contains(modality)) return ActivityGroup.skipped;
    final keys = cardioEquipmentKeys[modality];
    if (keys == null) return ActivityGroup.noEquipment;
    if (items == null || keys.any(items.contains)) return ActivityGroup.atGym;
    return ActivityGroup.elsewhere;
  }

  int rank(CardioModality modality) {
    final i = recent.indexOf(modality);
    return i < 0 ? recent.length + modality.index : i;
  }

  final options = [
    for (final modality in CardioModality.values)
      ActivityOption(modality, groupOf(modality)),
  ];
  options.sort((a, b) {
    final byGroup = a.group.index.compareTo(b.group.index);
    return byGroup != 0
        ? byGroup
        : rank(a.modality).compareTo(rank(b.modality));
  });
  return options;
}
