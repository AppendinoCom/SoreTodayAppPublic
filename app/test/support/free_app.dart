import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';

import '../features/workout/workout_harness.dart';
import 'training_app.dart';
import 'first_start.dart';
import 'under_bars.dart';

/// A routine of the lifter's own over the exercises of [seedTraining]:
/// two plain sets of bench press and one of squats, no effort target.
const upperRoutine = Routine(
  id: 'r.upper',
  name: 'Upper',
  slots: [
    Slot(
      id: 'u.press',
      exerciseId: 'press',
      sets: [PlannedSet(), PlannedSet()],
    ),
    Slot(id: 'u.squat', exerciseId: 'squat', sets: [PlannedSet()]),
  ],
);

/// The whole app at [trainingNow] over [db], with the rest timer off and
/// nothing of the phone behind it, so that sets can be logged in it.
Future<void> pumpFreeApp(WidgetTester tester, AppDatabase db) async {
  await SettingsRepository(db).put(AppPrefs.keyTimerEnabled, false);
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...skipFirstStart,
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => trainingNow),
        restSignalsProvider.overrideWithValue(FakeRestSignals()),
      ],
      child: const SoreTodayApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> saveRoutine(AppDatabase db, Routine routine) =>
    RoutineRepository(db).save(routine, at: DateTime(2026, 12));

/// Scrolls the screen until [finder] is built and in view, for the parts
/// of a long list that are only built once they come near.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await scrollClear(
      tester,
      finder,
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
  }
  await revealClear(tester, finder);
}

/// Taps [finder], scrolled into view first, and lets the screen settle.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// A set's row of the open exercise card, by kind and position.
Finder setRow(String id) => find.byKey(ValueKey(id));

/// Types a load and a count into a set of the open card and ticks it.
Future<void> logSetOf(
  WidgetTester tester,
  String rowId, {
  required String load,
  required String count,
}) async {
  await revealClear(tester, setRow(rowId));
  await tester.pumpAndSettle();
  Finder field(int index) => find
      .descendant(of: setRow(rowId), matching: find.byType(TextField))
      .at(index);
  await tester.enterText(field(0), load);
  await tester.enterText(field(1), count);
  await tapOn(
    tester,
    find.descendant(
      of: setRow(rowId),
      matching: find.byIcon(Icons.check_rounded),
    ),
  );
}

/// Start on a session's timer opens the live view; back to the workout.
Future<void> leaveLiveView(WidgetTester tester) async {
  expect(find.byKey(const Key('live_elapsed')), findsOneWidget);
  await tester.pageBack();
  await tester.pumpAndSettle();
}
