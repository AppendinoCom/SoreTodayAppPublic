import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/beep_audio.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';

void main() {
  test('with lowering off a beep mixes and asks for no focus', () {
    final audio = beepAudioFor(lowerOthers: false);
    expect(audio, BeepAudio.mix);
    expect(audio.lowersOthers, isFalse);
    expect(audio.iosOptions, {IosBeepOption.mixWithOthers});
    expect(audio.androidFocus, AndroidBeepFocus.none);
  });

  test('with lowering on a beep ducks, and still mixes', () {
    final audio = beepAudioFor(lowerOthers: true);
    expect(audio, BeepAudio.duck);
    expect(audio.lowersOthers, isTrue);
    expect(audio.iosOptions, {
      IosBeepOption.mixWithOthers,
      IosBeepOption.duckOthers,
    });
    expect(audio.androidFocus, AndroidBeepFocus.transientMayDuck);
  });

  test('the session outlives the gap between two countdown beeps', () {
    // Beeps come a second apart, up to a tick (250 ms) late.
    const gap = Duration(milliseconds: 1250);
    for (final beep in RestBeep.values) {
      expect(holdFor(beep), greaterThan(gap));
      expect(holdFor(beep), lessThan(const Duration(seconds: 2)));
    }
  });
}
