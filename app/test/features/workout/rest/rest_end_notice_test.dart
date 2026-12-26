import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../workout_harness.dart';

/// The end of a rest while the app is not in front: the system's notice,
/// scheduled and withdrawn with the rest.
void main() {
  testWidgets('the notice follows the rest: start, change, next set, skip', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'});
    await h.logSet('working-0', load: '80', count: '8');
    expect(h.signals.doneAt, h.now.add(const Duration(seconds: 150)));
    expect(h.signals.doneSound, isTrue);

    await h.tap(find.text('+15 s'));
    expect(h.signals.doneAt, h.now.add(const Duration(seconds: 165)));

    // The next set's rest takes the place of the one running.
    await h.wait(20);
    final before = h.signals.doneAt;
    await h.logSet('working-1', load: '80', count: '8');
    expect(h.signals.doneAt, isNot(before));
    expect(h.signals.doneAt!.isAfter(h.now), isTrue);

    await h.tap(find.text('Skip'));
    expect(h.signals.doneAt, isNull);
  });

  testWidgets('with the timer sound off the notice comes without a tone', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {AppPrefs.keyTimerStyle: 'normal', AppPrefs.keyTimerBeep: 'off'},
    );
    await h.logSet('working-0', load: '80', count: '8');
    expect(h.signals.doneAt, isNotNull);
    expect(h.signals.doneSound, isFalse);
  });

  testWidgets('out of front on iOS the app leaves the end to the notice', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {AppPrefs.keyTimerStyle: 'normal', AppPrefs.keyTimerBeep: 'last5'},
    );
    await h.logSet('warmup-0', load: '40', count: '8');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    for (var i = 0; i < 30; i++) {
      await h.wait(1);
    }
    expect(h.signals.beeps, isEmpty);
    // The notice stays: it is what the lifter hears. The app kept running
    // (a workout mirrored from the watch) and used to withdraw it the
    // moment the rest ran out, cutting the end tone off.
    expect(h.signals.doneAt, isNotNull);
    expect(h.signals.cancels, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    // Back in front it is taken off the lock screen.
    expect(h.signals.doneAt, isNull);
  });

  testWidgets('a rest started with the Rest button schedules the notice too', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'});
    await h.tap(find.text('Rest 2:30'));
    expect(h.signals.doneAt, isNotNull);
    expect(h.signals.doneAt!.isAfter(h.now), isTrue);
    expect(h.signals.doneSound, isTrue);
  });

  group('on Android', () {
    void leave(WidgetTester tester) {
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    }

    void comeBack(WidgetTester tester) {
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    Future<WorkoutHarness> android(
      WidgetTester tester, {
      bool exact = false,
    }) async {
      final h = WorkoutHarness(tester);
      h.signals
        ..systemSoundsEnd = exact
        ..silentInFront = false;
      await h.open(
        prefs: {AppPrefs.keyTimerStyle: 'normal', AppPrefs.keyTimerBeep: 'end'},
      );
      return h;
    }

    testWidgets('in front the app alone ends the rest: no notice waits', (
      tester,
    ) async {
      final h = await android(tester);
      await h.logSet('warmup-0', load: '40', count: '8');
      expect(h.signals.doneAt, isNull);
      for (var i = 0; i < 30; i++) {
        await h.wait(1);
      }
      expect(h.signals.beeps, [RestBeep.end]);
      expect(h.signals.doneAt, isNull);
    });

    testWidgets('leaving schedules the notice, coming back withdraws it', (
      tester,
    ) async {
      final h = await android(tester);
      await h.logSet('warmup-0', load: '40', count: '8');
      leave(tester);
      expect(h.signals.doneAt, isNotNull);
      expect(h.signals.doneSound, isTrue);
      comeBack(tester);
      expect(h.signals.doneAt, isNull);
    });

    testWidgets('out of front the app beeps as long as it runs', (
      tester,
    ) async {
      final h = await android(tester);
      await h.logSet('warmup-0', load: '40', count: '8');
      leave(tester);
      for (var i = 0; i < 30; i++) {
        await h.wait(1);
      }
      expect(h.signals.beeps, [RestBeep.end]);
      comeBack(tester);
    });

    testWidgets('the end sounds once when the notice came first', (
      tester,
    ) async {
      final h = await android(tester);
      await h.logSet('warmup-0', load: '40', count: '8');
      leave(tester);
      h.signals.shown = true;
      for (var i = 0; i < 30; i++) {
        await h.wait(1);
      }
      expect(h.signals.beeps, isEmpty);
      comeBack(tester);
    });

    testWidgets('with exact alarms the notice alone ends it out of front', (
      tester,
    ) async {
      final h = await android(tester, exact: true);
      await h.logSet('warmup-0', load: '40', count: '8');
      leave(tester);
      for (var i = 0; i < 30; i++) {
        await h.wait(1);
      }
      expect(h.signals.beeps, isEmpty);
      comeBack(tester);
    });
  });
}
