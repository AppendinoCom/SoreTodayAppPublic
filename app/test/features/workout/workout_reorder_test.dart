import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_session_repository.dart';

import 'workout_harness.dart';

/// The exercises of the test day, in the program's order.
const _names = ['Bench press', 'Cable fly', 'Curl', 'Pushdown', 'Plank'];

Finder _sheet() => find.byType(ReorderableListView);

Finder _inSheet(String name) =>
    find.descendant(of: _sheet(), matching: find.text(name));

/// The drag handle of the row of the reorder sheet that shows [name].
Finder _handle(String name) => find
    .descendant(
      of: find.ancestor(of: _inSheet(name), matching: find.byType(Row)),
      matching: find.byIcon(Icons.drag_indicator_rounded),
    )
    .first;

/// Drags the row that shows [name] by its handle to where the row that
/// shows [target] is, just above it or, with [below], just below it.
Future<void> _drag(
  WidgetTester tester,
  String name,
  String target, {
  bool below = false,
}) async {
  final from = tester.getCenter(_handle(name));
  final targetRect = tester.getRect(
    find.ancestor(of: _inSheet(target), matching: find.byType(Material)).first,
  );
  final to = below ? targetRect.bottom - 4 : targetRect.top + 4;
  final gesture = await tester.startGesture(
    from,
    kind: PointerDeviceKind.touch,
  );
  await tester.pump(kPressTimeout);
  const steps = 12;
  for (var i = 1; i <= steps; i++) {
    await gesture.moveTo(Offset(from.dx, from.dy + (to - from.dy) * i / steps));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

/// The exercises' cards on the workout screen, top to bottom.
List<String> _cardOrder(WidgetTester tester, WorkoutHarness h) {
  final shown = [
    for (final name in [..._names, 'Dip'])
      if (h.card(name).evaluate().isNotEmpty) name,
  ];
  return shown..sort(
    (a, b) => tester
        .getTopLeft(h.card(a))
        .dy
        .compareTo(tester.getTopLeft(h.card(b)).dy),
  );
}

Future<void> _openSheet(WorkoutHarness h) async {
  await h.tap(find.byTooltip('Workout actions'));
  await h.tap(find.text('Reorder exercises'));
}

Future<void> _closeSheet(WorkoutHarness h) => h.tap(find.text('Done'));

void main() {
  testWidgets('a day of a program can be reordered from the workout menu', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await _openSheet(h);
    expect(_sheet(), findsOneWidget);
    await _drag(tester, 'Plank', 'Bench press');
    await _closeSheet(h);
    expect(_cardOrder(tester, h), [
      'Plank',
      'Bench press',
      'Cable fly',
      'Curl',
      'Pushdown',
    ]);
    // The day keeps its order in the program: only this workout moved.
    final run = await ProgramRepository(h.db).activeRun();
    expect(
      [for (final slot in run!.program.days.first.slots) slot.id],
      ['s.press', 's.fly', 's.curl', 's.pushdown', 's.plank'],
    );
    expect((await h.workout()).exerciseOrder, [
      's.plank',
      's.press',
      's.fly',
      's.curl',
      's.pushdown',
    ]);
  });

  testWidgets('the list below the cards and each card offer to reorder', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.tap(find.widgetWithText(OutlinedButton, 'Reorder'));
    expect(_sheet(), findsOneWidget);
    await _closeSheet(h);
    await h.openMenuOf('Cable fly', 'Reorder exercises');
    expect(_sheet(), findsOneWidget);
  });

  testWidgets('a superset moves as one row and stays together', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await _openSheet(h);
    expect(
      find.descendant(of: _sheet(), matching: find.text('SUPERSET')),
      findsOneWidget,
    );
    await _drag(tester, 'Curl', 'Bench press');
    await _closeSheet(h);
    expect(_cardOrder(tester, h), [
      'Curl',
      'Pushdown',
      'Bench press',
      'Cable fly',
      'Plank',
    ]);
  });

  testWidgets('logged sets, the open card and the rest go along with a move', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    expect(find.text('REST · BENCH PRESS'), findsOneWidget);
    await _openSheet(h);
    await _drag(tester, 'Bench press', 'Plank', below: true);
    await _closeSheet(h);
    expect(_cardOrder(tester, h).last, 'Bench press');
    // The rest runs on, and the card of the bench press is still open.
    expect(find.text('REST · BENCH PRESS'), findsOneWidget);
    expect(h.row('working-1'), findsOneWidget);
    final press = await h.done('press');
    expect(press.sets.single.weight, 80);
  });

  testWidgets('an exercise just added can be moved to the top', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      seed: (workoutId) =>
          WorkoutSessionRepository(h.db)
              .addExercise(workoutId, exerciseId: 'dip', setCount: 2),
    );
    expect(_cardOrder(tester, h).last, 'Dip');
    await _openSheet(h);
    await _drag(tester, 'Dip', 'Bench press');
    await _closeSheet(h);
    expect(_cardOrder(tester, h).first, 'Dip');
  });

  testWidgets('the order is there again when the workout is opened again', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await _openSheet(h);
    await _drag(tester, 'Cable fly', 'Bench press');
    await _closeSheet(h);
    await h.tap(find.byTooltip('Back'));
    // A new order is work done: leaving asks, and the workout stays.
    await h.tap(find.text('Keep workout running'));
    expect(h.card('Bench press'), findsNothing);
    await h.tap(find.text('open'));
    expect(_cardOrder(tester, h).take(2), ['Cable fly', 'Bench press']);
  });

  testWidgets('a free workout takes the order into its own plan', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(free: ['press', 'fly', 'plank']);
    await _openSheet(h);
    await _drag(tester, 'Plank', 'Bench press');
    await _closeSheet(h);
    expect(_cardOrder(tester, h), ['Plank', 'Bench press', 'Cable fly']);
    final plan = (await h.workout()).plan!;
    expect(
      [for (final slot in plan.slots) slot.exerciseId],
      ['plank', 'press', 'fly'],
    );
  });
}
