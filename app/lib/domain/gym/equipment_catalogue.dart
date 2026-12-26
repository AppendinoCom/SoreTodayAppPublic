import 'catalogue_item.dart';
import 'equipment_items.dart';

export 'catalogue_item.dart';
export 'equipment_items.dart' show GymItem;

/// Every item of the catalogue, by category in the order a form shows
/// them.
const List<CatalogueItem> equipmentCatalogue = catalogueItems;

final Map<String, CatalogueItem> _byId = {
  for (final item in equipmentCatalogue) item.id: item,
};

/// The item of [id], `null` for an id the catalogue does not know.
CatalogueItem? catalogueItem(String id) => _byId[id];

bool isCatalogueItem(String id) => _byId.containsKey(id);

/// The items of [category] in their order.
List<CatalogueItem> itemsOf(EquipmentCategory category) => [
  for (final item in equipmentCatalogue)
    if (item.category == category) item,
];

/// The ids of [ids] in the order of the catalogue; unknown ids are left
/// out.
List<String> inCatalogueOrder(Iterable<String> ids) {
  final wanted = ids.toSet();
  return [
    for (final item in equipmentCatalogue)
      if (wanted.contains(item.id)) item.id,
  ];
}

/// The items whose name or category matches [query], case and spaces
/// aside; all of them for an empty query. [nameOf] gives an item's name in
/// the lifter's language, found as well as the English one.
List<CatalogueItem> searchCatalogue(
  String query, {
  String? Function(CatalogueItem item)? nameOf,
}) {
  final words = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((word) => word.isEmpty);
  if (words.isEmpty) return equipmentCatalogue;
  return [
    for (final item in equipmentCatalogue)
      if (words.every(
        '${_haystack(item)} ${nameOf?.call(item)?.toLowerCase() ?? ''}'
            .contains,
      ))
        item,
  ];
}

/// Other words lifters use for an item, or names it had before, so a
/// search for them still finds it.
const Map<String, String> _otherNames = {
  GymItem.rowingMachine: 'rower erg',
  GymItem.rowMachine: 'seated row',
  GymItem.armErgometer: 'arm bike hand bike',
  GymItem.stationaryBike: 'exercise bike',
};

String _haystack(CatalogueItem item) =>
    '${item.name} ${item.id.replaceAll('-', ' ')} ${item.category.name} '
            '${_otherNames[item.id] ?? ''}'
        .toLowerCase();
