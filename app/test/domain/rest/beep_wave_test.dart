import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/beep_wave.dart';

void main() {
  test('the silent loop is a PCM WAV of a second with no sound in it', () {
    final wav = silentWav();
    final bytes = ByteData.sublistView(wav);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
    expect(bytes.getUint16(20, Endian.little), 1, reason: 'PCM');
    final rate = bytes.getUint32(24, Endian.little);
    final dataLength = bytes.getUint32(40, Endian.little);
    expect(dataLength ~/ 2, rate, reason: 'one second of 16-bit mono');
    expect(wav.sublist(44).every((byte) => byte == 0), isTrue);
  });
}
