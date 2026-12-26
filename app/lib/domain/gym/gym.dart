import 'coarse_equipment.dart';
import 'equipment_catalogue.dart';
import 'gym_weights.dart';

export 'gym_presets.dart';
export 'gym_weights.dart';

final Expando<Set<String>> _items = Expando();

/// A place the lifter trains at, known by what it has.
///
/// The equipment is a set of ids of the equipment catalogue
/// (`equipment_catalogue.dart`); coarse values of a gym stored before the
/// catalogue are read as the items they stand for. The weights say which
/// dumbbells, kettlebells, plates and stacks it has, where it said.
class Gym {
  const Gym({
    required this.id,
    required this.name,
    this.equipment = const {},
    this.weights = GymWeights.unsaid,
    this.note,
  });

  factory Gym.fromJson(Map<String, Object?> json) {
    final weights = json['weights'];
    return Gym(
      id: json['id']! as String,
      name: json['name']! as String,
      equipment: tidyEquipment(
        (json['equipment'] as List<Object?>? ?? const []).whereType<String>(),
      ),
      weights: weights is Map<String, Object?>
          ? GymWeights.fromJson(weights)
          : GymWeights.unsaid,
      note: json['note'] as String?,
    );
  }

  final String id;
  final String name;

  /// What the gym has, as catalogue ids. A body is always there and is
  /// not listed; what needs no place at all (a run outside) is no gym's.
  final Set<String> equipment;
  final GymWeights weights;
  final String? note;

  /// What the gym has as catalogue items: [equipment] with any coarse
  /// value read as the items it stands for (a gym made in code or by an
  /// older app may still list one).
  Set<String> get items => _items[this] ??= gymItemsOf(equipment);

  /// Whether the gym has the catalogue item [id].
  bool has(String id) => items.contains(id);

  /// The equipment in the order of the catalogue.
  List<String> get equipmentInOrder => inCatalogueOrder(items);

  Gym copyWith({
    String? id,
    String? name,
    Set<String>? equipment,
    GymWeights? weights,
    String? Function()? note,
  }) => Gym(
    id: id ?? this.id,
    name: name ?? this.name,
    equipment: equipment ?? this.equipment,
    weights: weights ?? this.weights,
    note: note == null ? this.note : note(),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'equipment': equipmentInOrder,
    if (!weights.isUnsaid) 'weights': weights.toJson(),
    'note': ?note,
  };

  /// The catalogue items of stored equipment [ids]: catalogue ids as they
  /// are, coarse values as the items they stand for, unknown ids dropped.
  static Set<String> tidyEquipment(Iterable<String> ids) => gymItemsOf(ids);
}
