/// The groups the catalogue of gym equipment is shown in, in this order.
enum EquipmentCategory {
  freeWeights,
  benchesRacks,
  cable,
  machines,
  bandsSuspension,
  cardio,
  accessories,
}

/// Which weights of a piece of equipment a gym can say it has.
enum WeightKind {
  /// Nothing to choose: a bench, a treadmill.
  none,

  /// Pairs of fixed dumbbells.
  dumbbells,

  /// Kettlebells.
  kettlebells,

  /// A bar and the plates that go on it.
  plates,

  /// A pin-loaded stack: from, to and step.
  stack,

  /// Bands: each by colour, name, strength and count, lightest first.
  bands,
}

/// One piece of equipment a gym can have.
///
/// The [id] is stable: gyms store it, exercises may list it and the API
/// carries it. The [name] is English, the language the app is in; like the
/// name of a library exercise it is shown as it is. [icon] names the small
/// drawing of the item; similar items may share one.
class CatalogueItem {
  const CatalogueItem(
    this.id,
    this.name,
    this.category, {
    required this.icon,
    this.weights = WeightKind.none,
  });

  final String id;
  final String name;
  final EquipmentCategory category;
  final String icon;
  final WeightKind weights;

  bool get carriesWeights => weights != WeightKind.none;

  @override
  String toString() => id;
}
