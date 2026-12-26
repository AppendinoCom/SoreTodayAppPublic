import 'package:collection/collection.dart';

import '../../domain/gym/equipment_catalogue.dart';
import '../../domain/gym/gym.dart';

/// What the gym editor holds while the lifter changes a gym: the ticked
/// items and the weights. Plain data, so the rules of ticking are tested
/// without a screen.
class GymDraft {
  const GymDraft({this.equipment = const {}, this.weights = GymWeights.unsaid});

  factory GymDraft.of(Gym gym) =>
      GymDraft(equipment: {...gym.items}, weights: gym.weights);

  final Set<String> equipment;
  final GymWeights weights;

  bool has(String id) => equipment.contains(id);

  /// With [id] ticked or unticked.
  GymDraft toggled(String id) {
    final next = {...equipment};
    if (!next.remove(id)) next.add(id);
    return copyWith(equipment: next);
  }

  /// The ticked items of [category].
  int selectedIn(EquipmentCategory category) =>
      itemsOf(category).where((item) => has(item.id)).length;

  bool hasAllOf(EquipmentCategory category) =>
      selectedIn(category) == itemsOf(category).length;

  /// With every item of [category] ticked, or none when [on] is false.
  GymDraft withCategory(EquipmentCategory category, {required bool on}) {
    final ids = {for (final item in itemsOf(category)) item.id};
    return copyWith(
      equipment: on ? {...equipment, ...ids} : equipment.difference(ids),
    );
  }

  /// With the equipment of [preset]; weights the lifter set stay.
  GymDraft withPreset(GymPreset preset) =>
      copyWith(equipment: {...preset.equipment});

  /// The kinds of weights the ticked items carry, in the order the editor
  /// shows them.
  List<WeightKind> get weightKinds {
    final kinds = {for (final id in equipment) ?catalogueItem(id)?.weights}
      ..remove(WeightKind.none);
    return [
      for (final kind in WeightKind.values)
        if (kinds.contains(kind)) kind,
    ];
  }

  /// The items of the catalogue that match [query], by category, with
  /// the categories that have none left out.
  static Map<EquipmentCategory, List<CatalogueItem>> shown(
    String query, {
    String? Function(CatalogueItem item)? nameOf,
  }) {
    final found = searchCatalogue(query, nameOf: nameOf);
    return {
      for (final category in EquipmentCategory.values)
        if (found.any((item) => item.category == category))
          category: [
            for (final item in found)
              if (item.category == category) item,
          ],
    };
  }

  /// Whether the editor holds something [saved] does not: other items or
  /// weights, or another [name] or [note] (spaces around them aside). A
  /// new gym ([saved] `null`) is changed once anything is in it. A change
  /// undone is no change.
  bool differsFrom(Gym? saved, {required String name, required String note}) {
    final base = saved == null ? const GymDraft() : GymDraft.of(saved);
    return !const SetEquality<String>().equals(equipment, base.equipment) ||
        weights != base.weights ||
        name.trim() != (saved?.name ?? '').trim() ||
        note.trim() != (saved?.note ?? '').trim();
  }

  /// The ticked items by category, in the order of the catalogue, with
  /// the categories that have none left out.
  Map<EquipmentCategory, List<CatalogueItem>> get selectedByCategory => {
    for (final category in EquipmentCategory.values)
      if (selectedIn(category) > 0)
        category: [
          for (final item in itemsOf(category))
            if (has(item.id)) item,
        ],
  };

  /// [gym] with what the draft holds.
  Gym applyTo(Gym gym) => gym.copyWith(equipment: equipment, weights: weights);

  GymDraft copyWith({Set<String>? equipment, GymWeights? weights}) => GymDraft(
    equipment: equipment ?? this.equipment,
    weights: weights ?? this.weights,
  );
}

/// Up to how many ticked items the summary of a gym shows in full.
const summaryFoldedCount = 9;

/// How many items of each category a folded summary shows.
const summaryFoldedPerCategory = 2;

/// What the summary of [byCategory] shows: everything when [expanded] or
/// when there are at most [summaryFoldedCount] items, else the first
/// [summaryFoldedPerCategory] of every category, so each still shows.
Map<EquipmentCategory, List<CatalogueItem>> summaryShown(
  Map<EquipmentCategory, List<CatalogueItem>> byCategory, {
  required bool expanded,
}) {
  final count = byCategory.values.fold(0, (sum, items) => sum + items.length);
  if (expanded || count <= summaryFoldedCount) return byCategory;
  return {
    for (final MapEntry(key: category, value: items) in byCategory.entries)
      category: items.take(summaryFoldedPerCategory).toList(),
  };
}
