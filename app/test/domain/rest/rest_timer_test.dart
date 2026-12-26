import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/beep_wave.dart';
import 'package:soretoday/domain/rest/rest_rules.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

final _start = DateTime.utc(2026, 12, 5, 9);
DateTime _after(num seconds) =>
    _start.add(Duration(milliseconds: (seconds * 1000).round()));

RestTimer _timer([int seconds = 90]) =>
    RestTimer.start(RestPlan(seconds, RestKind.set), now: _start);

void main() {
  test('a timer knows what is left from the time it ends', () {
    final timer = _timer();
    expect(timer.total, const Duration(seconds: 90));
    expect(timer.secondsLeft(_start), 90);
    // Whole seconds round up, so "1" shows until the very end.
    expect(timer.secondsLeft(_after(0.2)), 90);
    expect(timer.secondsLeft(_after(89.1)), 1);
    expect(timer.secondsLeft(_after(90)), 0);
    expect(timer.secondsLeft(_after(500)), 0);
    expect(timer.isOver(_after(89.9)), isFalse);
    expect(timer.isOver(_after(90)), isTrue);
    expect(timer.progress(_after(45)), 0.5);
    expect(timer.progress(_after(500)), 1);
    expect(timer.elapsedSeconds(_after(30.9)), 30);
  });

  test('a rest can be made longer and shorter, but not end in the past', () {
    final timer = _timer();
    expect(timer.shifted(15, now: _after(10)).secondsLeft(_after(10)), 95);
    expect(timer.shifted(-15, now: _after(10)).secondsLeft(_after(10)), 65);
    final cut = timer.shifted(-15, now: _after(80));
    expect(cut.isOver(_after(80)), isTrue);
    expect(cut.startedAt, _start);
  });

  test('beeps follow the setting', () {
    List<RestBeep?> beeps(TimerBeep setting) => [
      for (final left in [11, 10, 6, 5, 4, 3, 1, 0]) beepFor(setting, left),
    ];
    const tick = RestBeep.tick, last = RestBeep.lastTick, end = RestBeep.end;
    expect(beeps(TimerBeep.off), everyElement(isNull));
    expect(beeps(TimerBeep.end), [
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      end,
    ]);
    expect(beeps(TimerBeep.last5), [
      null,
      null,
      null,
      tick,
      tick,
      last,
      last,
      end,
    ]);
    expect(beeps(TimerBeep.last10), [
      null,
      tick,
      tick,
      tick,
      tick,
      last,
      last,
      end,
    ]);
    expect(beepFor(TimerBeep.last5, -1), isNull);
  });

  test('the style decides the form of the timer until the lifter does', () {
    RestDisplay display(
      TimerStyle style, {
      int shownFor = 0,
      bool isCovered = false,
      RestDisplay? choice,
    }) => restDisplay(
      style,
      shownFor: Duration(seconds: shownFor),
      isCovered: isCovered,
      choice: choice,
    );

    expect(display(TimerStyle.normal, shownFor: 60), RestDisplay.card);
    expect(display(TimerStyle.normal, isCovered: true), RestDisplay.card);
    expect(display(TimerStyle.mini), RestDisplay.mini);
    expect(display(TimerStyle.automatic), RestDisplay.card);
    expect(display(TimerStyle.automatic, shownFor: 14), RestDisplay.card);
    expect(display(TimerStyle.automatic, shownFor: 15), RestDisplay.mini);
    expect(display(TimerStyle.automatic, isCovered: true), RestDisplay.mini);
    expect(
      display(TimerStyle.mini, choice: RestDisplay.card),
      RestDisplay.card,
    );
    expect(
      display(TimerStyle.normal, choice: RestDisplay.mini),
      RestDisplay.mini,
    );
  });

  test('the rest taken is the time to the next set, within reason', () {
    final timer = _timer();
    expect(restTaken(timer, _after(75)), 75);
    expect(restTaken(timer, _after(maxRestTakenSeconds)), maxRestTakenSeconds);
    expect(restTaken(timer, _after(maxRestTakenSeconds + 1)), isNull);
    expect(restTaken(timer, _after(-5)), isNull);
  });

  test('a beep is a short mono 16-bit WAV', () {
    final (hertz, milliseconds) = beepTone(RestBeep.end);
    final wav = sineWav(hertz: hertz, milliseconds: milliseconds);
    final data = ByteData.sublistView(wav);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
    expect(data.getUint16(22, Endian.little), 1, reason: 'mono');
    expect(data.getUint32(24, Endian.little), 22050);
    expect(data.getUint16(34, Endian.little), 16);
    final samples = 22050 * milliseconds ~/ 1000;
    expect(data.getUint32(40, Endian.little), samples * 2);
    expect(wav.length, 44 + samples * 2);
    // It fades in and out, so it does not click.
    expect(data.getInt16(44, Endian.little), 0);
    expect(data.getInt16(wav.length - 2, Endian.little).abs(), lessThan(400));
    // The last ticks are higher and the end longer than a plain tick.
    expect(
      beepTone(RestBeep.lastTick).$1,
      greaterThan(beepTone(RestBeep.tick).$1),
    );
    expect(beepTone(RestBeep.end).$2, greaterThan(beepTone(RestBeep.tick).$2));
  });
}
