import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/beep_audio.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import 'workout_harness.dart';

void main() {
  testWidgets('a logged set starts its rest, which can be changed and cut', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'});

    await h.logSet('working-0', load: '80', count: '8');
    expect(find.text('REST · BENCH PRESS'), findsOneWidget);
    expect(find.text('2:30'), findsOneWidget);
    // In the background the system says when the rest is over.
    expect(h.signals.doneAt, h.now.add(const Duration(seconds: 150)));
    expect(h.signals.doneBody, 'Next set: Bench press');

    await h.tap(find.text('+15 s'));
    expect(find.text('2:45'), findsOneWidget);
    await h.tap(find.text('−15 s'));
    await h.tap(find.text('−15 s'));
    expect(find.text('2:15'), findsOneWidget);
    expect(h.signals.doneAt, h.now.add(const Duration(seconds: 135)));

    await h.wait(40);
    expect(find.text('1:35'), findsOneWidget);
    await h.tap(find.text('Skip'));
    expect(find.text('REST · BENCH PRESS'), findsNothing);
    expect(h.signals.doneAt, isNull);
    // Until the next set the rest counts as what the timer ran.
    expect((await h.done('press')).sets.single.restSecondsActual, 40);
    // A logged set folds to a line; opened again it tells its rest.
    await h.expand('working-0');
    expect(find.textContaining('rested 0:40'), findsOneWidget);

    // The next set tells how long the rest really was.
    await h.wait(60);
    await h.logSet('working-1', load: '80', count: '8');
    expect((await h.done('press')).sets.first.restSecondsActual, 100);
  });

  testWidgets('a set of a workout without a plan rests 90 s', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'}, free: ['press']);

    await h.logSet('working-0', load: '80', count: '8');
    expect(find.text('REST · BENCH PRESS'), findsOneWidget);
    expect(find.text('1:30'), findsOneWidget);
    expect(h.signals.doneAt, h.now.add(const Duration(seconds: 90)));
  });

  testWidgets('with the rest timer off a free workout rests not at all', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {
        AppPrefs.keyTimerStyle: 'normal',
        AppPrefs.keyTimerEnabled: false,
      },
      free: ['press'],
    );

    await h.logSet('working-0', load: '80', count: '8');
    expect((await h.done('press')).sets.single.reps, 8);
    expect(find.text('REST · BENCH PRESS'), findsNothing);
    expect(h.signals.doneAt, isNull);
  });

  testWidgets('an edit of a logged set starts no rest', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'});
    await h.logSet('working-0', load: '80', count: '8');
    await h.tap(find.text('Skip'));

    await h.expand('working-0');
    await tester.enterText(h.fieldOf('working-0', 2), '1');
    await tester.pumpAndSettle();
    expect((await h.done('press')).sets.single.rir, 1);
    expect(find.text('REST · BENCH PRESS'), findsNothing);
  });

  testWidgets('the rest counts down with beeps and ends with a buzz', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {AppPrefs.keyTimerStyle: 'normal', AppPrefs.keyTimerBeep: 'last5'},
    );
    // A warm-up rests 30 s.
    await h.logSet('warmup-0', load: '40', count: '8');
    expect(find.text('WARM-UP REST · BENCH PRESS'), findsOneWidget);
    expect(find.text('0:30'), findsOneWidget);

    await h.wait(24);
    expect(find.text('0:06'), findsOneWidget);
    expect(h.signals.beeps, isEmpty);
    for (var second = 0; second < 5; second++) {
      await h.wait(1);
    }
    expect(h.signals.beeps, [
      RestBeep.tick,
      RestBeep.tick,
      RestBeep.lastTick,
      RestBeep.lastTick,
      RestBeep.lastTick,
    ]);
    expect(h.signals.vibrations, 0);

    await h.wait(1);
    expect(h.signals.beeps.last, RestBeep.end);
    expect(h.signals.vibrations, 1);
    expect(find.text('WARM-UP REST · BENCH PRESS'), findsNothing);
    expect((await h.done('press')).sets.single.restSecondsActual, 30);
  });

  testWidgets('beeps play over other audio without lowering it', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {AppPrefs.keyTimerStyle: 'normal', AppPrefs.keyTimerBeep: 'end'},
    );
    await h.logSet('warmup-0', load: '40', count: '8');
    await h.wait(30);
    expect(h.signals.beeps, [RestBeep.end]);
    expect(h.signals.beepAudio, [BeepAudio.mix]);
  });

  testWidgets('with lowering on, every beep of the countdown ducks', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {
        AppPrefs.keyTimerStyle: 'normal',
        AppPrefs.keyTimerBeep: 'last5',
        AppPrefs.keyTimerLowersAudio: true,
      },
    );
    await h.logSet('warmup-0', load: '40', count: '8');
    await h.wait(24);
    for (var second = 0; second < 6; second++) {
      await h.wait(1);
    }
    expect(h.signals.beeps, hasLength(6));
    expect(h.signals.beepAudio, everyElement(BeepAudio.duck));
  });

  testWidgets('a rest that ended long ago does not beep on return', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'});
    await h.logSet('warmup-0', load: '40', count: '8');
    // The app was in the background while the rest ran out.
    await h.wait(300);
    expect(find.text('WARM-UP REST · BENCH PRESS'), findsNothing);
    expect(h.signals.beeps, isEmpty);
    expect(h.signals.vibrations, 0);
  });

  testWidgets('the small timer sits in the bar and opens on a tap', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'mini'});
    await h.logSet('warmup-0', load: '40', count: '8');
    expect(find.text('WARM-UP REST · BENCH PRESS'), findsNothing);
    expect(find.text('30'), findsOneWidget);

    await h.tap(find.byTooltip('Show timer'));
    expect(find.text('0:30'), findsOneWidget);
    await h.tap(find.byTooltip('Shrink timer'));
    expect(find.text('0:30'), findsNothing);
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('the automatic timer shrinks after a while', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    expect(find.text('2:30'), findsOneWidget);
    await h.wait(15);
    expect(find.text('2:15'), findsOneWidget);
    expect(find.text('REST · BENCH PRESS'), findsNothing);
  });

  testWidgets('with the timer off no rest starts', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    await h.logSet('working-0', load: '80', count: '8');
    expect(find.text('REST · BENCH PRESS'), findsNothing);
    expect(h.signals.doneAt, isNull);
  });

  testWidgets('a rest can be started by hand', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'});
    await h.tap(find.text('Rest 2:30'));
    expect(find.text('REST · BENCH PRESS'), findsOneWidget);
    expect(find.text('2:30'), findsOneWidget);
    // The plan's rest guidance, in the card's menu, does the same.
    await h.tap(find.text('Skip'));
    await h.openMenuOf('Bench press', 'Rest 2-3 min');
    expect(find.text('2:30'), findsOneWidget);
  });

  testWidgets('finishing the workout stops its rest', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'});
    await h.logSet('working-0', load: '80', count: '8');
    await h.tap(find.text('Finish workout'));
    expect(find.text('REST · BENCH PRESS'), findsNothing);
    expect(h.signals.doneAt, isNull);
  });
}
