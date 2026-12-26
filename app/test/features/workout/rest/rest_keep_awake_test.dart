import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../workout_harness.dart';

/// A rest with the timer's sound on keeps the app running with the screen
/// off, so its own countdown beeps reach a locked phone.
void main() {
  void background(WidgetTester tester) {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  }

  Future<WorkoutHarness> open(
    WidgetTester tester, {
    String beep = 'last5',
    bool holds = true,
  }) async {
    final h = WorkoutHarness(tester);
    h.signals
      ..canKeepAwake = true
      ..holdsAwake = holds;
    await h.open(
      prefs: {AppPrefs.keyTimerStyle: 'normal', AppPrefs.keyTimerBeep: beep},
    );
    return h;
  }

  testWidgets('it counts down out of front and lets go at the end', (
    tester,
  ) async {
    final h = await open(tester);
    await h.logSet('warmup-0', load: '40', count: '8');
    await tester.pump();
    expect(h.signals.awakeUntil, h.signals.doneAt);
    // The app beeps the end itself: the notice is a silent stand-in.
    expect(h.signals.doneSound, isFalse);

    background(tester);
    for (var i = 0; i < 30; i++) {
      await h.wait(1);
    }
    expect(h.signals.beeps, [
      RestBeep.tick,
      RestBeep.tick,
      RestBeep.lastTick,
      RestBeep.lastTick,
      RestBeep.lastTick,
      RestBeep.end,
    ]);
    expect(h.signals.awakeUntil, isNull);
    expect(h.signals.sleeps, 1);
  });

  testWidgets('it follows a longer rest and ends with a skipped one', (
    tester,
  ) async {
    final h = await open(tester);
    await h.logSet('working-0', load: '80', count: '8');
    await tester.pump();
    final until = h.signals.awakeUntil!;

    await h.tap(find.text('+15 s'));
    await tester.pump();
    expect(h.signals.awakeUntil, until.add(const Duration(seconds: 15)));

    await h.tap(find.text('Skip'));
    expect(h.signals.awakeUntil, isNull);
    expect(h.signals.sleeps, 1);
  });

  testWidgets('with the timer sound off nothing keeps the app running', (
    tester,
  ) async {
    final h = await open(tester, beep: 'off');
    await h.logSet('working-0', load: '80', count: '8');
    await tester.pump();
    expect(h.signals.awakeUntil, isNull);
    expect(h.signals.doneAt, isNotNull);
  });

  testWidgets('when the hold fails the notice sounds the end again', (
    tester,
  ) async {
    final h = await open(tester, holds: false);
    await h.logSet('warmup-0', load: '40', count: '8');
    await tester.pump();
    expect(h.signals.doneSound, isTrue);

    background(tester);
    for (var i = 0; i < 30; i++) {
      await h.wait(1);
    }
    expect(h.signals.beeps, isEmpty);
  });

  group('on Android', () {
    void comeBack(WidgetTester tester) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    Future<WorkoutHarness> android(
      WidgetTester tester, {
      bool holds = true,
      bool exact = false,
    }) async {
      final h = WorkoutHarness(tester);
      h.signals
        ..canKeepAwake = true
        ..holdsAwake = holds
        ..systemSoundsEnd = exact
        ..silentInFront = false;
      await h.open(
        prefs: {AppPrefs.keyTimerStyle: 'normal', AppPrefs.keyTimerBeep: 'end'},
      );
      return h;
    }

    for (final exact in [false, true]) {
      testWidgets('kept awake, the app sounds the end once and the notice '
          'is silent (exact alarms: $exact)', (tester) async {
        final h = await android(tester, exact: exact);
        await h.logSet('warmup-0', load: '40', count: '8');
        await tester.pump();
        expect(h.signals.awakeUntil, isNotNull);
        expect(h.signals.doneAt, isNull, reason: 'no notice in front');

        background(tester);
        expect(h.signals.doneAt, isNotNull);
        expect(h.signals.doneSound, isFalse);
        // The silent stand-in showing does not hold the app's end back.
        h.signals.shown = true;
        for (var i = 0; i < 30; i++) {
          await h.wait(1);
        }
        expect(h.signals.beeps, [RestBeep.end]);
        expect(h.signals.awakeUntil, isNull);
        comeBack(tester);
        expect(h.signals.doneAt, isNull);
      });
    }

    testWidgets('when the hold fails the notice leaving the front sounds', (
      tester,
    ) async {
      final h = await android(tester, holds: false);
      await h.logSet('warmup-0', load: '40', count: '8');
      await tester.pump();
      expect(h.signals.doneAt, isNull);

      background(tester);
      expect(h.signals.doneSound, isTrue);
      // The notice came first: the app does not sound the end again.
      h.signals.shown = true;
      for (var i = 0; i < 30; i++) {
        await h.wait(1);
      }
      expect(h.signals.beeps, isEmpty);
      comeBack(tester);
    });
  });
}
