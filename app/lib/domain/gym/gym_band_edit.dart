import 'gym_weights.dart';

/// [weights] with [bands] as the gym's bands, lightest first; none listed
/// is the gym not saying (bands of unknown colours).
GymWeights withBands(GymWeights weights, List<GymBand> bands) =>
    weights.copyWith(bands: () => bands);

/// The colour a new band gets: the first of the palette no band of
/// [bands] has yet, else the first.
String nextBandColour(List<GymBand> bands) {
  final used = {for (final band in bands) band.color};
  for (final colour in bandPalette) {
    if (!used.contains(colour.hex)) return colour.hex;
  }
  return bandPalette.first.hex;
}

/// [bands] with a new band at the end, the heaviest.
List<GymBand> addedBand(List<GymBand> bands) => [
  ...bands,
  GymBand(color: nextBandColour(bands)),
];

/// [bands] with the band at [index] replaced by [band].
List<GymBand> replacedBand(List<GymBand> bands, int index, GymBand band) =>
    [...bands]..[index] = band;

List<GymBand> removedBand(List<GymBand> bands, int index) =>
    [...bands]..removeAt(index);

/// [bands] with the band at [from] moved to [to] (places before the move,
/// as a reorderable list gives them).
List<GymBand> movedBand(List<GymBand> bands, int from, int to) {
  if (from == to) return bands;
  final list = [...bands];
  final band = list.removeAt(from);
  list.insert(to.clamp(0, list.length), band);
  return list;
}

/// [bands] ordered by strength, lightest first: bands without a strength
/// keep their place relative to each other, after the known ones.
List<GymBand> sortedByStrength(List<GymBand> bands) {
  final known = [
    for (final band in bands)
      if (band.midKg != null) band,
  ]..sort((a, b) => a.midKg!.compareTo(b.midKg!));
  return [
    ...known,
    for (final band in bands)
      if (band.midKg == null) band,
  ];
}
