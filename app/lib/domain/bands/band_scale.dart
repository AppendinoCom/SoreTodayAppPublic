import '../gym/gym_weights.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../program_resolver.dart';

/// The value of an assistance ladder for a set done without a band: the
/// hardest rung before added weight. Stored as the set's label, like a
/// band colour.
const noBandLabel = 'No band';

/// The ladder used where the gym lists no bands: plain colours in the
/// order most band sets run, lightest first.
const genericBands = [
  GymBand(color: '#F9D648'),
  GymBand(color: '#D94141'),
  GymBand(color: '#3E9B4F'),
  GymBand(color: '#3C6FD1'),
  GymBand(color: '#2B2B2B'),
  GymBand(color: '#7B4FC4'),
];

/// A list that stands for the gym's bands in [role]: what a plan stores.
/// Its own values are the generic ladder, for readers that do not know
/// gyms; where the workout is laid out the gym's bands take their place.
ChoiceScale gymBandScale(BandRole role, {String? target}) =>
    bandScale(role, const [], target: target);

/// The ladder of [bands] (lightest first) for a band in [role]: each band
/// by its label and colour, and for assistance [noBandLabel] before the
/// lightest band, the hardest rung. With no bands listed, [genericBands].
///
/// A band answers to its colour's name too, and to the labels of [legacy]
/// values of the same colour: so sets logged on an older list of colours
/// still find their band.
ChoiceScale bandScale(
  BandRole role,
  List<GymBand> bands, {
  String? target,
  List<ChoiceValue> legacy = const [],
}) {
  final listed = bands.isEmpty ? genericBands : bands;
  final labels = bandLabels(listed);
  final values = [
    for (final (index, band) in listed.indexed)
      ChoiceValue(
        labels[index],
        color: band.color,
        formerLabels: _formerLabels(band, labels[index], legacy),
      ),
  ];
  final isAssist = role == BandRole.assistance;
  return ChoiceScale(
    values: [if (isAssist) const ChoiceValue(noBandLabel), ...values],
    direction: isAssist ? ScaleDirection.easier : ScaleDirection.harder,
    source: ChoiceSource.gymBands,
    bandRole: role,
    target: target,
  );
}

List<String> _formerLabels(
  GymBand band,
  String label,
  List<ChoiceValue> legacy,
) {
  final names = <String>{
    band.colourName,
    for (final value in legacy)
      if (value.color?.toUpperCase() == band.color) ...[
        value.label,
        ...value.formerLabels,
      ],
  };
  return [
    for (final name in names)
      if (name.toLowerCase() != label.toLowerCase()) name,
  ];
}

/// [scale] with its values filled in from the gym of the workout when it
/// stands for the gym's bands; any other list as it is. A gym that lists
/// no bands (or no gym) gives the generic ladder, so logging still works.
ChoiceScale resolveChoices(ChoiceScale scale, GymWeights? weights) {
  if (!scale.isGymBands) return scale;
  return bandScale(
    scale.bandRole ?? BandRole.resistance,
    weights?.bandList ?? const [],
    target: scale.target,
    legacy: scale.values,
  );
}

/// An own list of bands turned into the gym's bands: the role from which
/// way it ran (easier later: assistance). Its values stay as stored, so a
/// set logged under one of their labels finds the gym band of the same
/// colour, and an older app still reads the same list.
ChoiceScale asGymBands(ChoiceScale own) => own.copyWith(
  source: ChoiceSource.gymBands,
  bandRole: () => own.direction == ScaleDirection.easier
      ? BandRole.assistance
      : BandRole.resistance,
);

/// The band role of the slot: its list's own, else [fallback] (the
/// exercise's default) for a slot logged by weight that says nothing
/// else. `null` for a slot without bands.
BandRole? bandRoleOfSlot(Slot slot, BandRole? fallback) {
  if (slot.inputMode == SetInputMode.choice) {
    final scale = slot.choices;
    return scale != null && scale.isGymBands ? scale.bandRole : null;
  }
  if (slot.inputMode != SetInputMode.numeric || slot.choices != null) {
    return null;
  }
  return fallback != null && fallback.isPicked ? fallback : null;
}

/// [plan] as it is trained at a gym with [weights]: every slot whose band
/// is picked per set ([bandRoleOfSlot], [roleOf] giving an exercise's
/// default) logs on that gym's band ladder.
Routine withGymBands(
  Routine plan, {
  required BandRole? Function(String exerciseId) roleOf,
  GymWeights? weights,
}) => plan.copyWith(
  slots: [for (final slot in plan.slots) _withGymBands(slot, roleOf, weights)],
);

Slot _withGymBands(
  Slot slot,
  BandRole? Function(String exerciseId) roleOf,
  GymWeights? weights,
) {
  final role = bandRoleOfSlot(slot, roleOf(slot.exerciseId));
  if (role == null) return slot;
  final stored = slot.inputMode == SetInputMode.choice
      ? slot.choices!
      : gymBandScale(role);
  return applySlotPatch(slot, {
    'input': SetInputMode.choice.name,
    'choices': resolveChoices(stored, weights).toJson(),
  });
}
