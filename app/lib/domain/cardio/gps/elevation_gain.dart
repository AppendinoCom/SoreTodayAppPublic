/// Metres climbed, counted with a dead band: GPS altitude wanders by a
/// few metres even on the flat, so a rise counts only once it is
/// [threshold] above the lowest point since the last counted rise, and a
/// fall moves that point only once it is [threshold] below it. Altitudes
/// are first eased (exponential average) to take the spikes out.
class ElevationGain {
  const ElevationGain({
    this.gain = 0,
    this.threshold = 3,
    this._reference,
    this._eased,
    this._samples = 0,
  });

  /// Metres climbed so far.
  final double gain;
  final double threshold;
  final double? _reference;
  final double? _eased;
  final int _samples;

  /// Vertical accuracy above which an altitude is ignored, metres.
  static const maxAltitudeAccuracy = 20.0;

  /// The weight of a new altitude in the eased one; the first few are
  /// averaged instead, so one wild first altitude does not set the start.
  static const _ease = 0.3;

  /// The eased altitude, `null` before the first one.
  double? get altitude => _eased;

  /// Takes [altitude] in, unless its [accuracy] is too poor.
  ElevationGain add(double? altitude, {double? accuracy}) {
    if (altitude == null) return this;
    if (accuracy != null && accuracy > maxAltitudeAccuracy) return this;
    final old = _eased;
    final samples = _samples + 1;
    final weight = 1 / samples > _ease ? 1 / samples : _ease;
    final eased = old == null ? altitude : old + weight * (altitude - old);
    final reference = _reference ?? eased;
    if (eased >= reference + threshold) {
      return _next(gain + eased - reference, eased, eased, samples);
    }
    if (eased <= reference - threshold) {
      return _next(gain, eased, eased, samples);
    }
    return _next(gain, reference, eased, samples);
  }

  ElevationGain _next(
    double gain,
    double reference,
    double eased,
    int samples,
  ) => ElevationGain(
    gain: gain,
    threshold: threshold,
    reference: reference,
    eased: eased,
    samples: samples,
  );
}
