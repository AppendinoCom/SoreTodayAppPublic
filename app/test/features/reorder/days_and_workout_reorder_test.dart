import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';
import 'reorder_harness.dart';
import '../../support/under_bars.dart';

final _days = [for (var d = 0; d < dayCount; d++) 'Day $d'];

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedLongPlans(db);
  });
  tearDown(() => db.close());

  Future<void> openProgramEditor(WidgetTester tester) async {
    await pumpApp(tester, db);
    await push(tester, programEditorRoute('p'));
    await revealClear(tester, find.text('Day 0'));
    await tester.pumpAndSettle();
  }

  group('the days of a program', () {
    testWidgets('the handle drags a day at once', (tester) async {
      await openProgramEditor(tester);
      await dragByHandle(tester, 'Day 1', rowPitch(tester, 'Day 1', 'Day 2'));
      expect(shownOrder(tester, _days.take(4)), [
        'Day 0',
        'Day 2',
        'Day 1',
        'Day 3',
      ]);
    });

    testWidgets('a long press on a day drags it', (tester) async {
      await openProgramEditor(tester);
      await longPressDrag(tester, 'Day 1', rowPitch(tester, 'Day 1', 'Day 2'));
      expect(shownOrder(tester, _days.take(3)), ['Day 0', 'Day 2', 'Day 1']);
    });

    testWidgets('the handle is big enough for a thumb', (tester) async {
      await openProgramEditor(tester);
      final size = tester.getSize(handleOf('Day 1'));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    });

    testWidgets('a drag to the bottom edge scrolls the page', (tester) async {
      await openProgramEditor(tester);
      expect(find.text('Day 11').hitTestable(), findsNothing);
      final screen =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final start = tester.getCenter(handleOf('Day 1'));
      final gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      await gesture.moveTo(Offset(start.dx, screen - 110));
      for (var frame = 0; frame < 120; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      await scrollClear(
        tester,
        find.text('Day 11'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final order = shownOrder(tester, _days);
      // Past the rows in sight at the start (the page runs on under its
      // glass header, so a few more show than below an opaque one).
      expect(order.indexOf('Day 1'), greaterThan(order.indexOf('Day 7')));
    });

    testWidgets('a new order of the days is saved', (tester) async {
      await openProgramEditor(tester);
      await dragByHandle(tester, 'Day 1', rowPitch(tester, 'Day 1', 'Day 2'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final run = (await ProgramRepository(db).activeRun())!;
      expect([for (final day in run.program.days) day.id].take(3), [
        'd0',
        'd2',
        'd1',
      ]);
    });
  });

  group('a workout', () {
    Future<Workout> startFree() => WorkoutRepository(db).start(
      plan: longRoutine(id: 'r', name: 'Long routine'),
      routineId: 'r',
      name: 'Long routine',
      at: testNow,
    );

    Future<void> openReorderSheet(WidgetTester tester, Workout w) async {
      await pumpApp(tester, db);
      await push(tester, workoutRoute(w.id));
      await tester.tap(find.byTooltip('Workout actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reorder exercises'));
      await tester.pumpAndSettle();
    }

    Finder inSheet(String name) => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text(name),
    );

    testWidgets('of its own reorders by the handle', (tester) async {
      final workout = await startFree();
      await openReorderSheet(tester, workout);
      final pitch =
          tester.getTopLeft(inSheet('Exercise 1')).dy -
          tester.getTopLeft(inSheet('Exercise 0')).dy;
      final handle = find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byIcon(Icons.drag_indicator_rounded),
          )
          .first;
      expect(tester.getSize(handle).height, greaterThanOrEqualTo(44));
      final gesture = await tester.startGesture(tester.getCenter(handle));
      for (var step = 0; step < 10; step++) {
        await gesture.moveBy(Offset(0, pitch / 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      final stored = await WorkoutRepository(db).find(workout.id);
      expect([for (final s in stored!.plan!.slots) s.id].take(3), [
        's1',
        's0',
        's2',
      ]);
    });

    testWidgets('of its own reorders by a long press', (tester) async {
      final workout = await startFree();
      await openReorderSheet(tester, workout);
      final pitch =
          tester.getTopLeft(inSheet('Exercise 1')).dy -
          tester.getTopLeft(inSheet('Exercise 0')).dy;
      final gesture = await tester.startGesture(
        blankBeside(tester, inSheet('Exercise 0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      for (var step = 0; step < 10; step++) {
        await gesture.moveBy(Offset(0, pitch / 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      final stored = await WorkoutRepository(db).find(workout.id);
      expect([for (final s in stored!.plan!.slots) s.id].take(2), ['s1', 's0']);
    });
  });
}
