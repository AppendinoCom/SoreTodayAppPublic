import '../../../domain/library/equipment.dart';
import '../../../domain/library/muscles.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'gym_item_labels.dart';

/// A muscle group in the lifter's language. The vocabulary
/// (`domain/library/muscles.dart`) and programs name them in English; a
/// name the app does not know is shown as it is.
String muscleLabel(AppLocalizations l10n, String muscle) =>
    switch (muscleKey(muscle)) {
      'chest' => l10n.muscleChest,
      'back' => l10n.muscleBack,
      'lats' => l10n.muscleLats,
      'mid back' => l10n.muscleMidBack,
      'lower back' => l10n.muscleLowerBack,
      'traps' => l10n.muscleTraps,
      'neck' => l10n.libMuscleNeck,
      'shoulders' => l10n.muscleShoulders,
      'front delts' => l10n.libMuscleFrontDelts,
      'side delts' => l10n.muscleSideDelts,
      'rear delts' => l10n.muscleRearDelts,
      'biceps' => l10n.muscleBiceps,
      'triceps' => l10n.muscleTriceps,
      'forearms' => l10n.muscleForearms,
      'abs' => l10n.muscleAbs,
      'obliques' => l10n.libMuscleObliques,
      'serratus' => l10n.libMuscleSerratus,
      'glutes' => l10n.muscleGlutes,
      'quads' => l10n.muscleQuads,
      'hamstrings' => l10n.muscleHamstrings,
      'adductors' => l10n.muscleAdductors,
      'abductors' => l10n.libMuscleAbductors,
      'hip flexors' => l10n.libMuscleHipFlexors,
      'calves' => l10n.muscleCalves,
      'legs' => l10n.muscleLegs,
      'full body' => l10n.muscleFullBody,
      'cardio' => l10n.muscleCardio,
      'weak point' => l10n.muscleWeakPoint,
      '' => l10n.muscleOther,
      _ => muscle,
    };

/// A part of the body in the lifter's language.
String regionLabel(AppLocalizations l10n, MuscleRegion region) =>
    switch (region) {
      MuscleRegion.chest => l10n.libRegionChest,
      MuscleRegion.back => l10n.libRegionBack,
      MuscleRegion.shoulders => l10n.libRegionShoulders,
      MuscleRegion.arms => l10n.libRegionArms,
      MuscleRegion.core => l10n.libRegionCore,
      MuscleRegion.legs => l10n.libRegionLegs,
      MuscleRegion.cardio => l10n.libRegionCardio,
      MuscleRegion.other => l10n.libRegionOther,
    };

/// A piece of equipment of the vocabulary (`domain/library/equipment.dart`)
/// in the lifter's language; an item of the gym catalogue by its name; an
/// id the app does not know is shown as it is.
String equipmentLabel(AppLocalizations l10n, String id) => switch (id) {
  Equipment.bodyweight => l10n.libEqBodyweight,
  Equipment.barbell => l10n.libEqBarbell,
  Equipment.dumbbell => l10n.libEqDumbbell,
  Equipment.kettlebell => l10n.libEqKettlebell,
  Equipment.ezBar => l10n.libEqEzBar,
  Equipment.trapBar => l10n.libEqTrapBar,
  Equipment.cable => l10n.libEqCable,
  Equipment.machine => l10n.libEqMachine,
  Equipment.smithMachine => l10n.libEqSmithMachine,
  Equipment.sledMachine => l10n.libEqSledMachine,
  Equipment.band => l10n.libEqBand,
  Equipment.pullUpBar => l10n.libEqPullUpBar,
  Equipment.dipStation => l10n.libEqDipStation,
  Equipment.bench => l10n.libEqBench,
  Equipment.addedWeight => l10n.libEqAddedWeight,
  Equipment.stabilityBall => l10n.libEqStabilityBall,
  Equipment.medicineBall => l10n.libEqMedicineBall,
  Equipment.bosu => l10n.libEqBosu,
  Equipment.foamRoller => l10n.libEqFoamRoller,
  Equipment.abWheel => l10n.libEqAbWheel,
  Equipment.rope => l10n.libEqRope,
  Equipment.cardioMachine => l10n.libEqCardioMachine,
  Equipment.other => l10n.libEqOther,
  _ => gymItemLabel(l10n, id) ?? id,
};
