import 'package:material_ui/material_ui.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/under_bars.dart';
import 'workout_harness.dart';

const _noTimer = {AppPrefs.keyTimerEnabled: false};
const _plain = <String, Object?>{};

/// One warm-up and two working sets of lateral raises, then curls.
final _program = Program.fromJson({
  'id': 'p',
  'name': 'Upper',
  'exercises': [
    {'id': 'raise', 'name': 'Lateral raise'},
    {'id': 'curl', 'name': 'Curl'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Upper',
      'slots': [
        {
          'id': 's.raise',
          'exercise': 'raise',
          'warmups': [_plain],
          'sets': [
            {'reps': '6-8', 'rir': 1},
            {'reps': '8-10', 'rir': 0},
          ],
        },
        {
          'id': 's.curl',
          'exercise': 'curl',
          'sets': [_plain, _plain],
        },
      ],
    },
  ],
  'weeks': [_plain],
});

Finder _currentIn(WorkoutHarness h, String rowId) => find.descendant(
  of: h.row(rowId),
  matching: find.byKey(const ValueKey('current_set')),
);

String _text(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

Future<WorkoutHarness> _open(WidgetTester tester) async {
  final h = WorkoutHarness(tester, program: _program);
  await h.open(prefs: _noTimer);
  return h;
}

void main() {
  testWidgets('a swipe takes a planned set out of this workout only', (
    tester,
  ) async {
    final h = await _open(tester);
    expect(h.rowLabels, ['W1', '1', '2']);
    await h.swipeRow('working-0');
    expect(h.row('working-0'), findsNothing);
    // The set that was second is now the first, with its own target.
    expect(h.rowLabels, ['W1', '1']);
    expect(h.row('working-1'), findsOneWidget);
    expect(find.text('0/1'), findsOneWidget);
    final raise = await h.done('raise');
    expect(raise.removedSets, {
      SetType.working: [0],
    });
    // The program keeps both sets for this day and every later one.
    final program = (await ProgramRepository(h.db).forEditing('p'))!.program;
    final slot = program.days.single.slots.first;
    expect(slot.sets.where((set) => set.type == SetType.working), hasLength(2));
  });

  testWidgets('a warm-up swipes away to the left', (tester) async {
    final h = await _open(tester);
    await h.swipeRow('warmup-0');
    expect(h.rowLabels, ['1', '2']);
  });

  testWidgets('a swipe to the right copies a logged set, not done', (
    tester,
  ) async {
    final h = await _open(tester);
    await h.logSet('working-1', load: '12', count: '9');
    await h.swipeRow('working-1', left: false);
    // The source stays; the copy comes in after it, a working set too.
    expect(h.rowLabels, ['W1', '1', '2', '3']);
    expect(h.loggedLineOf('working-1'), findsOneWidget);
    expect(h.loggedLineOf('working-2'), findsNothing);
    expect(_text(tester, h.fieldOf('working-2', 0)), '12');
    expect(_text(tester, h.fieldOf('working-2', 1)), '9');
    // Its RIR is rated anew.
    expect(_text(tester, h.fieldOf('working-2', 2)), isEmpty);
    final raise = await h.done('raise');
    expect(raise.extraSets[SetType.working], 1);
    expect(raise.sets.where((s) => s.type == SetType.working), hasLength(1));
  });

  testWidgets('a copy starts from what was typed and not ticked', (
    tester,
  ) async {
    final h = await _open(tester);
    await revealClear(tester, h.row('warmup-0'));
    await tester.enterText(h.fieldOf('warmup-0', 0), '6');
    await tester.enterText(h.fieldOf('warmup-0', 1), '12');
    await tester.pumpAndSettle();
    await h.swipeRow('warmup-0', left: false);
    // A warm-up stays a warm-up: it goes in before the working sets.
    expect(h.rowLabels, ['W1', 'W2', '1', '2']);
    expect(_text(tester, h.fieldOf('warmup-1', 0)), '6');
    expect(_text(tester, h.fieldOf('warmup-1', 1)), '12');
    expect(_text(tester, h.fieldOf('warmup-0', 0)), '6');
    expect((await h.done('raise')).sets, isEmpty);
  });

  testWidgets('an empty set copies as an empty set', (tester) async {
    final h = await _open(tester);
    await h.swipeRow('working-1', left: false);
    expect(h.rowLabels, ['W1', '1', '2', '3']);
    expect(_text(tester, h.fieldOf('working-2', 0)), isEmpty);
  });

  testWidgets('the copy of a set in a free workout joins its plan', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: _noTimer, free: ['curl']);
    final before = h.rowLabels.length;
    await h.logSet('working-0', load: '20', count: '8');
    await h.swipeRow('working-0', left: false);
    expect(h.rowLabels, hasLength(before + 1));
    final last = 'working-$before';
    expect(_text(tester, h.fieldOf(last, 0)), '20');
    expect(_text(tester, h.fieldOf(last, 1)), '8');
    expect((await h.workout()).plan!.slots.single.sets, hasLength(before + 1));
  });

  testWidgets('a logged set swiped away comes back with Undo', (tester) async {
    final h = await _open(tester);
    await h.logSet('working-0', load: '12', count: '9');
    await h.swipeRow('working-0');
    expect(h.row('working-0'), findsNothing);
    expect(
      (await h.done('raise')).sets.where((s) => s.type == SetType.working),
      isEmpty,
    );
    expect(find.text('Set removed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(h.rowLabels, ['W1', '1', '2']);
    expect(h.loggedLineOf('working-0'), findsOneWidget);
    final back = (await h.done('raise')).sets
        .singleWhere((set) => set.type == SetType.working);
    expect((back.weight, back.reps), (12, 9));
    expect((await h.done('raise')).removedSets, isEmpty);
  });

  testWidgets('a set not logged goes without a message', (tester) async {
    final h = await _open(tester);
    await h.swipeRow('working-1');
    expect(h.rowLabels, ['W1', '1']);
    expect(find.text('Set removed'), findsNothing);
  });

  testWidgets('the current set swiped away hands over to the next', (
    tester,
  ) async {
    final h = await _open(tester);
    await h.logSet('warmup-0', load: '7', count: '10');
    expect(_currentIn(h, 'working-0'), findsOneWidget);
    await h.swipeRow('working-0');
    expect(_currentIn(h, 'working-1'), findsOneWidget);
  });

  testWidgets('the last set that counts stays', (tester) async {
    final h = await _open(tester);
    await h.swipeRow('working-0');
    // It can still be copied, but there is nothing to remove it with.
    final swipe = tester.widget<Slidable>(
      find
          .ancestor(of: h.row('working-1'), matching: find.byType(Slidable))
          .first,
    );
    expect(swipe.startActionPane, isNotNull);
    expect(swipe.endActionPane, isNull);
    await h.swipeRow('working-1');
    expect(h.rowLabels, ['W1', '1']);
  });

  testWidgets('an added set at the end goes for good', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: {..._noTimer, AppPrefs.keyAllowExtraSets: true});
    await h.tap(find.byTooltip('Add set'));
    expect(h.rowLabels, ['W1', '1', '2', '3']);
    await h.swipeRow('working-2');
    expect(h.rowLabels, ['W1', '1', '2']);
    final raise = await h.done('raise');
    expect(raise.extraSets[SetType.working] ?? 0, 0);
    expect(raise.removedSets, isEmpty);
  });

  testWidgets('a free workout loses the set from its own plan', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: _noTimer, free: ['curl']);
    final before = h.rowLabels.length;
    expect(before, greaterThan(1));
    await h.swipeRow('working-${before - 1}');
    expect(h.rowLabels, hasLength(before - 1));
    final plan = (await h.workout()).plan!;
    expect(plan.slots.single.sets, hasLength(before - 1));
    expect((await h.done('curl')).removedSets, isEmpty);
  });
}
