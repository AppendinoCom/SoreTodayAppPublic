import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';
import 'reorder_harness.dart';
import '../../support/under_bars.dart';

/// Every way into the editor of a day's or a routine's exercises.
final _editors = <String, String>{
  'a day opened on its own': dayEditorRoute('p', 1, 'd0'),
  'a day opened from the program editor': dayEditorRoute(
    'p',
    1,
    'd0',
    inProgramEditor: true,
  ),
  'a routine': routineEditorRoute('r'),
};

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedLongPlans(db);
  });
  tearDown(() => db.close());

  final first = exerciseNames[0], second = exerciseNames[1];

  for (final MapEntry(key: path, value: route) in _editors.entries) {
    group(path, () {
      testWidgets('the handle is big enough for a thumb', (tester) async {
        await pumpApp(tester, db);
        await push(tester, route);
        final size = tester.getSize(handleOf(first));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      });

      testWidgets('the handle drags at once', (tester) async {
        await pumpApp(tester, db);
        await push(tester, route);
        final pitch = rowPitch(tester, first, second);
        await dragByHandle(tester, first, pitch * 2);
        expect(shownOrder(tester, exerciseNames.take(4)), [
          exerciseNames[1],
          exerciseNames[2],
          first,
          exerciseNames[3],
        ]);
      });

      testWidgets('a long press on the row drags too', (tester) async {
        await pumpApp(tester, db);
        await push(tester, route);
        final pitch = rowPitch(tester, first, second);
        await longPressDrag(tester, first, pitch);
        expect(shownOrder(tester, exerciseNames.take(3)), [
          second,
          first,
          exerciseNames[2],
        ]);
      });

      testWidgets('picking a row up is felt', (tester) async {
        final calls = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              calls.add('${call.arguments}');
            }
            return null;
          },
        );
        await pumpApp(tester, db);
        await push(tester, route);
        await dragByHandle(tester, first, rowPitch(tester, first, second));
        expect(calls, isNotEmpty);
      });

      testWidgets('a drag to the bottom edge scrolls the list', (tester) async {
        await pumpApp(tester, db);
        await push(tester, route);
        final last = exerciseNames.last;
        expect(find.text(last).hitTestable(), findsNothing);
        final screen =
            tester.view.physicalSize.height / tester.view.devicePixelRatio;
        final start = tester.getCenter(handleOf(first));
        final gesture = await tester.startGesture(start);
        await gesture.moveBy(const Offset(0, 20));
        await tester.pump();
        await gesture.moveTo(Offset(start.dx, screen - 100));
        for (var frame = 0; frame < 120; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await tester.pumpAndSettle();
        // It went past the exercises that did not fit on the screen.
        await scrollClear(
          tester,
          find.text(last),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        final order = shownOrder(tester, exerciseNames);
        expect(order.indexOf(first), greaterThan(order.indexOf('Exercise 6')));
      });

      testWidgets('a swipe to the left still takes an exercise out', (
        tester,
      ) async {
        await pumpApp(tester, db);
        await push(tester, route);
        await tester.drag(find.text(second), const Offset(-500, 0));
        await tester.pumpAndSettle();
        expect(find.text(second), findsNothing);
        expect(find.text('Undo'), findsOneWidget);
      });

      testWidgets('a vertical drag on a row scrolls, nothing else', (
        tester,
      ) async {
        await pumpApp(tester, db);
        await push(tester, route);
        final before = tester.getTopLeft(find.text(second)).dy;
        await tester.timedDrag(
          find.text(second),
          const Offset(-30, -200),
          const Duration(milliseconds: 400),
        );
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(find.text(second)).dy, lessThan(before));
        expect(find.text('Undo'), findsNothing);
        expect(shownOrder(tester, exerciseNames.take(3)).first, first);
      });
    });
  }

  testWidgets('a new order of a day is saved for the weeks chosen', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await push(tester, dayEditorRoute('p', 1, 'd0'));
    await dragByHandle(tester, first, rowPitch(tester, first, second));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final run = (await ProgramRepository(db).activeRun())!;
    expect([for (final s in run.day(1, 'd0').slots) s.id].take(3), [
      'd0s1',
      'd0s0',
      'd0s2',
    ]);
  });

  testWidgets('a new order of a routine is saved', (tester) async {
    await pumpApp(tester, db);
    await push(tester, routineEditorRoute('r'));
    await dragByHandle(tester, first, rowPitch(tester, first, second));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final routine = (await RoutineRepository(db).find('r'))!;
    expect([for (final s in routine.slots) s.id].take(3), ['s1', 's0', 's2']);
  });
}
