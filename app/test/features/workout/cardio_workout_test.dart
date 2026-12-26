import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/common/formatting.dart';
import 'package:soretoday/features/workout/cardio/cardio_set_row.dart';

import 'workout_harness.dart';
import '../../support/under_bars.dart';

/// A day of a warm-up jog and a 5 km run in 30 minutes, then a press.
final _cardioProgram = Program.fromJson({
  'id': 'c',
  'name': 'Cardio program',
  'exercises': [
    {
      'id': 'run',
      'name': 'Run',
      'muscles': ['Cardio'],
      'input': 'distance',
    },
    {
      'id': 'press',
      'name': 'Bench press',
      'muscles': ['Chest'],
    },
  ],
  'days': [
    {
      'id': 'c1',
      'name': 'Run day',
      'slots': [
        {
          'id': 's.run',
          'exercise': 'run',
          'input': 'distance',
          'warmups': [
            {'seconds': 300},
          ],
          'sets': [
            {'seconds': 1800, 'meters': 5000},
          ],
        },
        {
          'id': 's.press',
          'exercise': 'press',
          'sets': [
            {'reps': '6-8', 'rir': 1},
          ],
        },
      ],
    },
  ],
});

void main() {
  testWidgets('a run is logged by time and distance and shows its pace', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _cardioProgram);
    await h.open();

    expect(find.byType(CardioSetRow), findsNWidgets(2));
    // The plan's target: 30 minutes over 5 km; no weight, no reps.
    expect(find.text('30:00 · 5 km'), findsOneWidget);
    expect(find.text('kg'), findsNothing);
    expect(find.text('Reps'), findsNothing);

    final run = h.row('working-0');
    await revealClear(tester, run);
    await tester.enterText(
      find.descendant(of: run, matching: find.byKey(const ValueKey('time'))),
      '25:30',
    );
    await tester.enterText(
      find.descendant(
        of: run,
        matching: find.byKey(const ValueKey('distance')),
      ),
      '5.2',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('4:54 /km · 12.2 km/h'), findsOneWidget);

    await h.tap(h.tickOf('working-0'));
    final set = (await h.done('run')).sets.single;
    expect(
      (set.seconds, set.meters, set.weight, set.reps),
      (1530, 5200, null, null),
    );
  });

  testWidgets('a logged run starts no rest', (tester) async {
    final h = WorkoutHarness(tester, program: _cardioProgram);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'});
    final run = h.row('working-0');
    await revealClear(tester, run);
    await tester.enterText(
      find.descendant(of: run, matching: find.byKey(const ValueKey('time'))),
      '25:30',
    );
    await h.tap(h.tickOf('working-0'));
    expect((await h.done('run')).sets.single.seconds, 1530);
    expect(find.textContaining('REST ·'), findsNothing);
    expect(h.signals.doneAt, isNull);
  });

  testWidgets('the stopwatch fills in the time it ran', (tester) async {
    final h = WorkoutHarness(tester, program: _cardioProgram);
    await h.open();
    final warmup = h.row('warmup-0');
    final stopwatch = find.descendant(
      of: warmup,
      matching: find.byKey(const ValueKey('stopwatch')),
    );

    await revealClear(tester, warmup);
    await tester.enterText(
      find.descendant(
        of: warmup,
        matching: find.byKey(const ValueKey('distance')),
      ),
      '1',
    );
    await h.tap(stopwatch);
    h.now = h.now.add(const Duration(seconds: 65));
    await tester.pump(const Duration(seconds: 1));
    // A time still running makes no pace.
    expect(find.textContaining('/km'), findsNothing);
    final time = find.descendant(
      of: warmup,
      matching: find.byKey(const ValueKey('time')),
    );
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: time, matching: find.byType(TextField)),
          )
          .controller!
          .text,
      '1:05',
    );

    h.now = h.now.add(const Duration(seconds: 10));
    await h.tap(stopwatch);
    await tester.pump(const Duration(seconds: 2));
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: time, matching: find.byType(TextField)),
          )
          .controller!
          .text,
      '1:15',
    );
    expect(find.textContaining('1:15 /km'), findsOneWidget);
  });

  testWidgets('a warm-up never asks for effort', (tester) async {
    final h = WorkoutHarness(tester, program: _cardioProgram);
    await h.open();
    expect(
      find.descendant(
        of: h.row('warmup-0'),
        matching: find.byKey(const ValueKey('rir')),
      ),
      findsNothing,
    );
  });

  testWidgets('on RPE the plan and the effort field read as RPE', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyEffortScale: 'rpe'});

    // The press asks for RIR 0-1: RPE 9-10.
    expect(find.textContaining(unbroken('RPE 9-10')), findsOneWidget);
    expect(find.textContaining('RIR'), findsNothing);
    expect(find.text('6-8 · RPE 9'), findsOneWidget);

    await h.logSet('working-0', load: '80', count: '8');
    await h.expand('working-0');
    await tester.enterText(h.fieldOf('working-0', 2), '8.5');
    await tester.pumpAndSettle();
    // Kept as RIR.
    expect((await h.done('press')).sets.single.rir, 1.5);
  });

  testWidgets('on RIR nothing about a strength workout changes', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    expect(find.textContaining(unbroken('RIR 0-1')), findsOneWidget);
    expect(find.textContaining('RPE'), findsNothing);
    expect(find.byType(CardioSetRow), findsNothing);
    expect(find.byKey(const ValueKey('stopwatch')), findsNothing);
  });
}
