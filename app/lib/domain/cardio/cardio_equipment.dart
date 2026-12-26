import '../gym/equipment_catalogue.dart';
import '../gym/gym.dart';
import 'cardio_modality.dart';

/// The items of the equipment catalogue each cardio machine is done on; a
/// modality may answer to more than one (a spin bike is a bike).
const cardioEquipmentKeys = <CardioModality, List<String>>{
  CardioModality.treadmill: [GymItem.treadmill],
  CardioModality.rowing: [GymItem.rowingMachine],
  CardioModality.bike: [
    GymItem.stationaryBike,
    GymItem.spinBike,
    GymItem.recumbentBike,
  ],
  CardioModality.airBike: [GymItem.airBike],
  CardioModality.elliptical: [GymItem.elliptical],
  CardioModality.stairClimber: [GymItem.stairClimber],
  CardioModality.skiErg: [GymItem.skiErg],
  CardioModality.jumpRope: [GymItem.jumpRope],
  CardioModality.swim: [GymItem.pool],
};

/// The first catalogue item of [modality]; `null` for one done outside
/// or without equipment.
String? equipmentKeyOf(CardioModality modality) =>
    cardioEquipmentKeys[modality]?.first;

/// The modalities a place with the catalogue [items] allows. Without a
/// place (`null`) nothing is ruled out. Running, walking, cycling and
/// hiking outside are always there, and so is swimming: a lifter swims
/// where there is water, not where they lift (the gym's pool is only
/// noted). Outings are chosen only when the lifter prefers them
/// (`chooseModality`). Another activity is never planned, so it is never
/// among them.
Set<CardioModality> availableModalities(Set<String>? items) {
  return {
    for (final modality in CardioModality.values)
      if (modality.isSuggested &&
          (items == null ||
              modality.isOutdoors ||
              modality.isOuting ||
              (cardioEquipmentKeys[modality] ?? const []).any(items.contains)))
        modality,
  };
}

/// What [gym] allows: its equipment read as catalogue items (a gym saved
/// with coarse values included); with no gym, everything.
Set<CardioModality> modalitiesAt(Gym? gym) => availableModalities(gym?.items);
