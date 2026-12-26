import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/stats/training_sets.dart';

import 'workout_harness.dart';

const _noTimer = {AppPrefs.keyTimerEnabled: false};
const _plain = <String, Object?>{};

/// Three working sets of squats, then rows.
final _program = Program.fromJson({
  'id': 'p',
  'name': 'Three sets',
  'exercises': [
    {'id': 'squat', 'name': 'Squat'},
    {'id': 'row', 'name': 'Row'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Legs',
      'slots': [
        {
          'id': 's.squat',
          'exercise': 'squat',
          'warmups': [_plain],
          'sets': [
            {'reps': '5', 'rest': 120},
            {'reps': '5', 'rest': 120},
            {'reps': '5', 'rest': 120},
          ],
        },
        {
          'id': 's.row',
          'exercise': 'row',
          'sets': [_plain, _plain],
        },
      ],
    },
  ],
  'weeks': [_plain],
});

Finder _menuItem(String label) => find.text(label);

Future<void> _openMenu(WorkoutHarness h, String name) => h.tap(
  find.descendant(
    of: h.card(name),
    matching: find.byTooltip('Exercise actions'),
  ),
);

void main() {
  testWidgets('completing keeps the sets done and entered, and moves on', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: _noTimer);

    // Nothing done yet: Complete is not offered, Skip is.
    await _openMenu(h, 'Squat');
    expect(_menuItem('Complete exercise'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await h.logSet('working-0', load: '100', count: '5');
    // The second set typed and not ticked; the third left on its hints.
    await tester.enterText(h.fieldOf('working-1', 0), '100');
    await tester.enterText(h.fieldOf('working-1', 1), '4');
    await tester.pumpAndSettle();

    await h.openMenuOf('Squat', 'Complete exercise');

    final squat = await h.done('squat');
    expect(squat.completedAt, WorkoutHarness.start);
    expect(
      [for (final set in squat.sets) (set.weight, set.reps)],
      [(100, 5), (100, 4)],
    );
    expect(find.text('COMPLETED'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    // The rows are up now.
    expect(h.rowLabels, ['1', '2']);

    // Finished, it counts two sets and their volume, nothing else.
    final totals = WorkoutTotals.of(await h.workout());
    expect((totals.sets, totals.volume), (2, 900));
  });

  testWidgets('reopening takes the open sets up again', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: _noTimer);
    await h.logSet('working-0', load: '100', count: '5');
    await h.openMenuOf('Squat', 'Complete exercise');
    expect(find.text('COMPLETED'), findsOneWidget);

    await h.openMenuOf('Squat', 'Reopen exercise');
    expect(find.text('COMPLETED'), findsNothing);
    expect((await h.done('squat')).completedAt, isNull);
    expect((await h.done('squat')).sets, hasLength(1));
    expect(h.rowLabels, ['W1', '1', '2', '3']);
  });

  testWidgets('typed values only count where something was entered', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: _noTimer);
    // Only the reps typed: the load is what a tick would log, last time's
    // or none at all for a first time.
    await tester.enterText(h.fieldOf('working-0', 1), '5');
    await tester.pumpAndSettle();
    await h.openMenuOf('Squat', 'Complete exercise');

    final squat = await h.done('squat');
    expect(squat.sets.single.reps, 5);
    expect(squat.sets.single.weight, isNull);
    expect(squat.completedAt, isNotNull);
  });

  testWidgets('completing starts no rest, whatever it logs', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: {AppPrefs.keyTimerStyle: 'normal'});
    // A ticked set rests; its rest is skipped to start from none.
    await h.logSet('working-0', load: '100', count: '5');
    expect(find.text('REST · SQUAT'), findsOneWidget);
    await h.tap(find.text('Skip'));
    // The second set typed, so completing logs it.
    await tester.enterText(h.fieldOf('working-1', 0), '100');
    await tester.enterText(h.fieldOf('working-1', 1), '4');
    await tester.pumpAndSettle();

    await h.openMenuOf('Squat', 'Complete exercise');

    expect((await h.done('squat')).sets, hasLength(2));
    expect(find.text('REST · SQUAT'), findsNothing);
    expect(h.signals.doneAt, isNull);
  });

  testWidgets('unticking every set takes the completion back', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: _noTimer);
    await h.logSet('working-0', load: '100', count: '5');
    await h.logSet('working-1', load: '100', count: '5');
    await h.openMenuOf('Squat', 'Complete exercise');
    await h.tap(find.text('Squat'));

    // One set taken back: still completed.
    await h.tap(_untick('working-1'));
    expect(find.text('COMPLETED'), findsOneWidget);
    expect((await h.done('squat')).completedAt, isNotNull);

    // The last one too: an exercise to do like any other.
    await h.tap(_untick('working-0'));
    expect(find.text('COMPLETED'), findsNothing);
    final workout = await h.workout();
    expect(workout.exercises.where((e) => e.exerciseId == 'squat'), isEmpty);
    expect(h.rowLabels, ['W1', '1', '2', '3']);
  });
}

/// The tick of a logged set, which takes it back.
Finder _untick(String rowId) => find.descendant(
  of: find.byKey(ValueKey(rowId)),
  matching: find.byTooltip('Take set back'),
);
