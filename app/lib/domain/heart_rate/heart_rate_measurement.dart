/// One notification of the Bluetooth heart-rate measurement characteristic
/// (`0x2A37`): beats per minute and the beat-to-beat intervals.
class HeartRateMeasurement {
  const HeartRateMeasurement({
    required this.bpm,
    this.rrMillis = const [],
    this.contact,
  });

  final int bpm;

  /// Time between beats in milliseconds (kept for HRV later, §4).
  final List<int> rrMillis;

  /// Whether the strap touches skin; `null` when it does not say.
  final bool? contact;

  /// Reads [bytes] as the Bluetooth SIG heart-rate profile lays them out;
  /// `null` when they are too short.
  static HeartRateMeasurement? parse(List<int> bytes) {
    if (bytes.length < 2) return null;
    final flags = bytes[0];
    final wide = flags & 0x01 != 0;
    var i = 1;
    if (wide && bytes.length < 3) return null;
    final bpm = wide ? bytes[1] | (bytes[2] << 8) : bytes[1];
    i += wide ? 2 : 1;
    final contactKnown = flags & 0x04 != 0;
    final contact = contactKnown ? flags & 0x02 != 0 : null;
    if (flags & 0x08 != 0) i += 2; // energy expended
    final rr = <int>[];
    if (flags & 0x10 != 0) {
      for (; i + 1 < bytes.length; i += 2) {
        // In 1/1024 s.
        rr.add(((bytes[i] | (bytes[i + 1] << 8)) * 1000 / 1024).round());
      }
    }
    return HeartRateMeasurement(bpm: bpm, rrMillis: rr, contact: contact);
  }
}
