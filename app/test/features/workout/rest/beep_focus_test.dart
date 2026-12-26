import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/beep_audio.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/features/workout/rest/beep_focus.dart';

class _Port implements AudioFocusPort {
  final calls = <String>[];

  @override
  Future<void> take(BeepAudio audio) async => calls.add('take $audio');

  @override
  Future<void> give(BeepAudio audio) async => calls.add('give $audio');
}

void main() {
  late _Port port;
  late BeepFocus focus;
  var played = 0;

  Future<void> beep(WidgetTester tester, BeepAudio audio, RestBeep sound) =>
      focus.around(audio, holdFor(sound), () async => played++);

  setUp(() {
    port = _Port();
    focus = BeepFocus(port);
    played = 0;
  });

  testWidgets('a countdown takes the session once and gives it back after', (
    tester,
  ) async {
    for (var i = 0; i < 5; i++) {
      await beep(tester, BeepAudio.duck, RestBeep.tick);
      await tester.pump(const Duration(seconds: 1));
    }
    await beep(tester, BeepAudio.duck, RestBeep.end);
    expect(played, 6);
    expect(port.calls, ['take BeepAudio.duck']);

    await tester.pump(holdFor(RestBeep.end));
    expect(port.calls, ['take BeepAudio.duck', 'give BeepAudio.duck']);
  });

  testWidgets('beeps far apart each take and give back', (tester) async {
    await beep(tester, BeepAudio.mix, RestBeep.end);
    await tester.pump(const Duration(seconds: 5));
    await beep(tester, BeepAudio.mix, RestBeep.end);
    await tester.pump(const Duration(seconds: 5));
    expect(port.calls, [
      'take BeepAudio.mix',
      'give BeepAudio.mix',
      'take BeepAudio.mix',
      'give BeepAudio.mix',
    ]);
  });

  testWidgets('a changed setting swaps the session at the next beep', (
    tester,
  ) async {
    await beep(tester, BeepAudio.mix, RestBeep.tick);
    await tester.pump(const Duration(seconds: 1));
    await beep(tester, BeepAudio.duck, RestBeep.tick);
    await focus.dispose();
    expect(port.calls, [
      'take BeepAudio.mix',
      'give BeepAudio.mix',
      'take BeepAudio.duck',
      'give BeepAudio.duck',
    ]);
  });
}
