import '../gym/gym_bands.dart';
import '../model/band_role.dart';
import 'band_scale.dart';

/// The load of a set picked on a band ladder, in kilograms, worked out
/// from the gym's bands and the lifter's bodyweight: an estimate (a band
/// pulls more the further it stretches; the middle of its range is taken).
///
/// Assistance: the body less the band's pull, the body alone for
/// [noBandLabel]. Resistance: the band's pull. `null` whenever a number
/// it needs is not known: no bodyweight, a band without a strength, or a
/// label that names no band of [bands]. Never below zero.
double? estimatedBandLoadKg({
  required BandRole role,
  required String? label,
  required List<GymBand> bands,
  double? bodyweightKg,
}) {
  if (label == null || !role.isPicked) return null;
  if (role == BandRole.assistance &&
      label.trim().toLowerCase() == noBandLabel.toLowerCase()) {
    return bodyweightKg;
  }
  final band = bandNamed(label, bands);
  final pull = band?.midKg;
  if (pull == null) return null;
  if (role == BandRole.resistance) return pull;
  if (bodyweightKg == null) return null;
  final load = bodyweightKg - pull;
  return load < 0 ? 0 : load;
}

/// The band of [bands] that [label] names, by the ladder's labels (or a
/// band's colour name).
GymBand? bandNamed(String label, List<GymBand> bands) {
  final scale = bandScale(BandRole.resistance, bands);
  if (bands.isEmpty) return null;
  final index = scale.indexOf(label);
  return index == null ? null : bands[index];
}
