import 'dart:math' as math;
import 'dart:typed_data';

import 'rest_timer.dart';

/// The tone of each beep: its pitch in hertz and length in milliseconds.
(int hertz, int milliseconds) beepTone(RestBeep beep) => switch (beep) {
  RestBeep.tick => (800, 110),
  RestBeep.lastTick => (1000, 130),
  RestBeep.end => (1200, 520),
};

/// A sine tone as a 16-bit mono WAV file, faded in and out so it does not
/// click.
Uint8List sineWav({
  required int hertz,
  required int milliseconds,
  int sampleRate = 22050,
  double volume = 0.6,
}) {
  final sampleCount = sampleRate * milliseconds ~/ 1000;
  final fade = math.min(sampleRate ~/ 100, sampleCount ~/ 2);
  final dataLength = sampleCount * 2;
  final bytes = ByteData(44 + dataLength);
  void ascii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      bytes.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataLength, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little); // PCM
  bytes.setUint16(22, 1, Endian.little); // mono
  bytes.setUint32(24, sampleRate, Endian.little);
  bytes.setUint32(28, sampleRate * 2, Endian.little);
  bytes.setUint16(32, 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  bytes.setUint32(40, dataLength, Endian.little);
  for (var i = 0; i < sampleCount; i++) {
    final edge = math.min(i, sampleCount - 1 - i);
    final gain = fade == 0 ? 1.0 : math.min(1.0, edge / fade);
    final sample = math.sin(2 * math.pi * hertz * i / sampleRate);
    bytes.setInt16(
      44 + i * 2,
      (sample * gain * volume * 32767).round(),
      Endian.little,
    );
  }
  return bytes.buffer.asUint8List();
}

/// Silence as a WAV file: what iOS plays in a loop under the beeps to keep
/// the app running through a rest with the screen off.
Uint8List silentWav({int milliseconds = 1000}) =>
    sineWav(hertz: 1, milliseconds: milliseconds, sampleRate: 8000, volume: 0);
