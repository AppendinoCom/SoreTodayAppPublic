import '../library/equipment.dart';
import '../model/exercise.dart';
import 'coarse_equipment.dart';
import 'coarse_rules.dart';
import 'name_rules.dart';

/// Where a need of an exercise comes from.
enum NeedSource {
  /// The exercise lists the item (or a coarse value that is one item).
  listed,

  /// A rule placed the exercise on specific items by its name.
  rule,

  /// The exercise lists a coarse group and no rule could place it: any
  /// item of the group will do.
  coarse,
}

/// One thing an exercise needs: any one of [anyOf] will do. An exercise
/// needs all of its needs.
class EquipmentNeed {
  EquipmentNeed(
    Iterable<String> anyOf, {
    required this.label,
    this.source = NeedSource.rule,
  }) : anyOf = Set.unmodifiable(anyOf);

  /// Catalogue ids, any one of which meets the need.
  final Set<String> anyOf;

  /// The id the need is shown by when it is missing: a coarse value or a
  /// catalogue item.
  final String label;
  final NeedSource source;

  /// Whether a gym with [items] meets the need.
  bool metBy(Set<String> items) => anyOf.any(items.contains);

  @override
  bool operator ==(Object other) =>
      other is EquipmentNeed &&
      other.label == label &&
      other.source == source &&
      other.anyOf.length == anyOf.length &&
      other.anyOf.containsAll(anyOf);

  @override
  int get hashCode =>
      Object.hash(label, source, Object.hashAllUnordered(anyOf));

  @override
  String toString() => '$label${anyOf.toList()..sort()}';
}

final Expando<List<EquipmentNeed>> _cache = Expando();

/// Everything [exercise] needs, as catalogue items: from what it lists,
/// placed on specific items by its name where a rule knows how, plus what
/// its name says it is done on (a bench, a rack, a box). Empty for an
/// exercise that needs nothing but a body, and for one that does not say
/// what it needs.
List<EquipmentNeed> needsOf(Exercise exercise) =>
    _cache[exercise] ??= _needsOf(exercise.storedName, exercise.equipment);

List<EquipmentNeed> _needsOf(String rawName, List<String> listed) {
  final name = normalizedName(rawName);
  final needs = <EquipmentNeed>[
    for (final id in listed) ?_listedNeed(id, name),
    ...nameNeeds(name, listed.toSet()),
  ];
  return _tidy(needs);
}

EquipmentNeed? _listedNeed(String id, String name) {
  if (id == Equipment.bodyweight || id == Equipment.other) return null;
  final ruled = coarseRule(id, name);
  if (ruled != null) return ruled;
  final items = coarseNeedItems[id];
  if (items != null) {
    return EquipmentNeed(
      items,
      label: id,
      source: coarseGroups.contains(id) ? NeedSource.coarse : NeedSource.listed,
    );
  }
  // An item of the catalogue an exercise lists itself, or an id nobody
  // knows: then nothing can meet it, and the lifter sees what it is.
  return EquipmentNeed({id}, label: id, source: NeedSource.listed);
}

/// [needs] without repeats, and without a need another one narrows: a
/// bench of the name rules makes the exercise's plain `bench` say nothing.
List<EquipmentNeed> _tidy(List<EquipmentNeed> needs) {
  final kept = <EquipmentNeed>[];
  for (final need in needs) {
    final narrower = needs.any(
      (other) =>
          !identical(other, need) &&
          other.anyOf.length < need.anyOf.length &&
          need.anyOf.containsAll(other.anyOf),
    );
    if (narrower || kept.any((k) => _sameItems(k, need))) continue;
    kept.add(need);
  }
  return kept;
}

bool _sameItems(EquipmentNeed a, EquipmentNeed b) =>
    a.anyOf.length == b.anyOf.length && a.anyOf.containsAll(b.anyOf);

/// Whether a need of [exercise] fell back to a whole coarse group.
bool usesCoarseFallback(Exercise exercise) =>
    needsOf(exercise).any((need) => need.source == NeedSource.coarse);
