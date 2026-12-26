import '../library/equipment.dart';
import '../model/band_role.dart';
import '../model/exercise.dart';

/// What lists only how an exercise is held or done on, not a load.
const _notALoad = {
  Equipment.band,
  Equipment.bodyweight,
  Equipment.pullUpBar,
  Equipment.dipStation,
  Equipment.bench,
  Equipment.stabilityBall,
  Equipment.bosu,
  Equipment.other,
};

final _assisted = RegExp(r'\bassist(ed|ance)?\b');

/// What a band does in [exercise] by default, from what it lists and its
/// name: `null` for an exercise that lists no band. A band with a name
/// that says it assists ("Band Assisted Pull-Up") helps; a band beside a
/// bar, dumbbells or a machine is added to that weight; any other band is
/// the load. The same rule reads the lifter's own exercises, so ticking
/// "Band" and naming it "Assisted dip" is how they say so; a slot can
/// still say otherwise.
BandRole? defaultBandRoleOf(Exercise exercise) {
  if (!exercise.equipment.contains(Equipment.band)) return null;
  if (_assisted.hasMatch(exercise.storedName.toLowerCase())) {
    return BandRole.assistance;
  }
  final loaded = exercise.equipment.any((id) => !_notALoad.contains(id));
  return loaded ? BandRole.addedToWeight : BandRole.resistance;
}
