import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';

import '../../support/app_harness.dart';

/// How many exercises a plan of these tests has: more than a phone shows
/// at once, so every list has to scroll.
const exerciseCount = 9;

/// How many days the program of these tests has: more than fit on a
/// phone below the fields of its editor.
const dayCount = 12;

/// The names of the exercises, in the order the plans list them.
final exerciseNames = [for (var i = 0; i < exerciseCount; i++) 'Exercise $i'];

const _set = PlannedSet(reps: RepTarget.range(6, 8));

/// A routine of [exerciseCount] exercises, slot ids `<prefix>0`, ….
Routine longRoutine({
  required String id,
  required String name,
  String prefix = 's',
}) => Routine(
  id: id,
  name: name,
  slots: [
    for (var i = 0; i < exerciseCount; i++)
      Slot(id: '$prefix$i', exerciseId: 'e$i', sets: const [_set]),
  ],
);

/// A program of [dayCount] long days, so that its editor has to scroll too.
Program longProgram({List<ProgramWeek> weeks = const []}) => Program(
  id: 'p',
  name: 'Mine',
  days: [
    for (var d = 0; d < dayCount; d++)
      longRoutine(id: 'd$d', name: 'Day $d', prefix: 'd${d}s'),
  ],
  weeks: weeks,
);

/// The exercises, a long program in use and a long routine of its own.
Future<void> seedLongPlans(
  AppDatabase db, {
  List<ProgramWeek> weeks = const [],
}) async {
  await ExerciseRepository(db).saveAll([
    for (var i = 0; i < exerciseCount; i++)
      Exercise(id: 'e$i', name: exerciseNames[i]),
  ]);
  final programs = ProgramRepository(db);
  await programs.save(longProgram(weeks: weeks));
  await programs.switchTo('p', at: testNow);
  await RoutineRepository(db).save(
    longRoutine(id: 'r', name: 'Long routine'),
    at: testNow,
  );
}

/// Opens [route] over whatever the app shows.
Future<void> push(WidgetTester tester, String route) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push(route);
  await tester.pumpAndSettle();
}

/// The row that shows [name], whatever builds it.
Finder rowOf(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(Row)).first;

/// The handle of the row that shows [name].
Finder handleOf(String name) => find
    .descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(Row)),
      matching: find.byIcon(Icons.drag_indicator_rounded),
    )
    .first;

/// How far apart two neighbouring rows stand.
double rowPitch(WidgetTester tester, String first, String second) =>
    tester.getTopLeft(find.text(second)).dy -
    tester.getTopLeft(find.text(first)).dy;

/// Drags the row of [name] by its handle, the way a thumb does: down,
/// a steady move of [by], up. No wait before the move.
Future<void> dragByHandle(WidgetTester tester, String name, double by) async {
  final gesture = await tester.startGesture(
    tester.getCenter(handleOf(name)),
    kind: PointerDeviceKind.touch,
  );
  await _moveAndLift(tester, gesture, by);
}

/// A point on the blank part of the row of [name]: right of its words,
/// left of anything at its end. A thumb lands there as often as on text.
Offset blankOf(WidgetTester tester, String name) =>
    blankBeside(tester, find.text(name));

/// A point on the blank part of the row that shows [text].
Offset blankBeside(WidgetTester tester, Finder text) {
  final words = tester.getRect(text);
  final row = tester.getRect(
    find.ancestor(of: text, matching: find.byType(Row)).first,
  );
  return Offset((words.right + row.right - 56) / 2, row.center.dy);
}

/// Holds the blank part of the row of [name] down, then drags it by [by].
Future<void> longPressDrag(WidgetTester tester, String name, double by) async {
  final gesture = await tester.startGesture(
    blankOf(tester, name),
    kind: PointerDeviceKind.touch,
  );
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
  await _moveAndLift(tester, gesture, by);
}

Future<void> _moveAndLift(
  WidgetTester tester,
  TestGesture gesture,
  double by,
) async {
  const steps = 12;
  for (var step = 0; step < steps; step++) {
    await gesture.moveBy(Offset(0, by / steps));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

/// The names among [names] that are on screen, top to bottom.
List<String> shownOrder(WidgetTester tester, Iterable<String> names) {
  final shown = [
    for (final name in names)
      if (find.text(name).evaluate().isNotEmpty) name,
  ];
  return shown..sort(
    (a, b) => tester
        .getTopLeft(find.text(a).first)
        .dy
        .compareTo(tester.getTopLeft(find.text(b).first).dy),
  );
}
