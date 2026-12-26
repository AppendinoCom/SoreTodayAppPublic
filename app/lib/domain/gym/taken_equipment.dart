import '../library/equipment.dart';
import '../model/exercise.dart';
import 'coarse_equipment.dart';
import 'equipment_catalogue.dart';
import 'gym.dart';
import 'gym_fit.dart';
import 'substitutes.dart';

/// Somebody else is on the equipment of an exercise: what that is, and
/// what can be done meanwhile on other equipment.

/// How many exercises are offered instead of one whose equipment is
/// taken.
const takenSuggestionCount = 4;

/// What stands in one place of the gym, so one person can hold it.
const _stations = {
  EquipmentCategory.benchesRacks,
  EquipmentCategory.cable,
  EquipmentCategory.machines,
  EquipmentCategory.cardio,
};

bool _isStation(EquipmentNeed need) =>
    need.anyOf.every((id) => _stations.contains(catalogueItem(id)?.category));

bool _isBench(EquipmentNeed need) => need.label == Equipment.bench;

/// The station [exercise] is done at, a bench aside; the narrowest where
/// it needs several.
EquipmentNeed? _stationOf(Exercise exercise) {
  EquipmentNeed? best;
  for (final need in needsOf(exercise)) {
    if (!_isStation(need) || _isBench(need)) continue;
    if (best == null || need.anyOf.length < best.anyOf.length) best = need;
  }
  return best;
}

/// What of the equipment of [exercise] is taken when the lifter cannot do
/// it: its machine, cable or rack. Its bench only when it needs none of
/// those (a taken bench press is no reason to leave out dumbbells on a
/// bench), and what it is lifted with only when it needs no station at
/// all. `null` for an exercise that needs nothing somebody could hold.
EquipmentNeed? takenNeedOf(Exercise exercise) {
  final needs = needsOf(exercise);
  return _stationOf(exercise) ??
      needs.where(_isBench).firstOrNull ??
      needs.firstOrNull;
}

/// [gym] without what is [taken]. Without a gym everything else is there.
/// The cable columns go together: a cable fly may need two of them, yet
/// who finds them taken is not helped by another cable exercise.
Gym gymWithout(Gym? gym, EquipmentNeed taken) => Gym(
  id: gym?.id ?? '',
  name: gym?.name ?? '',
  equipment: (gym?.items ?? _everyItem).difference({
    ...taken.anyOf,
    if (taken.anyOf.any(cableColumns.contains)) ...cableColumns,
  }),
);

final Set<String> _everyItem = {for (final item in equipmentCatalogue) item.id};

/// The id [need] is shown by in [gym]: any cable as a cable, else the item
/// that meets it there. A gym without any of them shows what the need is
/// known by.
String shownNeed(EquipmentNeed need, Gym? gym) {
  final there = gym == null ? need.anyOf : need.anyOf.intersection(gym.items);
  final items = there.isEmpty ? need.anyOf : there;
  if (items.any(cableColumns.contains)) return Equipment.cable;
  if (items.length == 1) return items.single;
  return items.contains(need.label) || !isCatalogueItem(need.label)
      ? need.label
      : inCatalogueOrder(items).firstOrNull ?? need.label;
}

/// Everything [exercise] is done with in [gym], as ids to show.
List<String> shownEquipment(Exercise exercise, Gym? gym) =>
    {for (final need in needsOf(exercise)) shownNeed(need, gym)}.toList();

/// The part of [gym] an exercise is done in: its station, else what it is
/// lifted with. Two exercises of one place are taken together.
String _placeOf(Exercise exercise, Gym gym) {
  final needs = needsOf(exercise);
  final need =
      _stationOf(exercise) ??
      needs.where((need) => !_isBench(need)).firstOrNull ??
      needs.firstOrNull;
  return need == null ? Equipment.bodyweight : shownNeed(need, gym);
}

/// What to do instead of [current] while its equipment is taken, best
/// first: the choices of the plan ([planned]) that need nothing taken,
/// then the best substitutes for [like] (the plan's own exercise of the
/// slot). At most one exercise per place of the gym, so that a second
/// taken station leaves another way. Empty when nothing of [current] can
/// be taken.
List<Exercise> substitutesElsewhere({
  required Exercise current,
  required Exercise like,
  required Iterable<Exercise> catalogue,
  Iterable<Exercise> planned = const [],
  Gym? gym,
  Set<String> trained = const {},
  Set<String> except = const {},
  int limit = takenSuggestionCount,
}) {
  final taken = takenNeedOf(current);
  if (taken == null) return const [];
  final free = gymWithout(gym, taken);
  final out = {...except, current.id};
  final places = <String>{};
  final offered = <Exercise>[];
  void offer(Exercise exercise) {
    if (offered.length >= limit || out.contains(exercise.id)) return;
    if (!canDoIn(exercise, free)) return;
    if (places.add(_placeOf(exercise, free))) offered.add(exercise);
  }

  planned.forEach(offer);
  rankSubstitutes(
    like,
    catalogue,
    gym: free,
    trained: trained,
    except: out,
    onOtherEquipment: true,
  ).forEach(offer);
  return offered;
}

/// Whether [exercise] can be done while [taken] is not free: nothing it
/// needs is only met by that.
bool canDoWithout(Exercise exercise, EquipmentNeed taken, Gym? gym) =>
    canDoIn(exercise, gymWithout(gym, taken));
