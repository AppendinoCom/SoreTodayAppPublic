import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import 'workout_harness.dart';

void main() {
  const noTimer = {AppPrefs.keyTimerEnabled: false};

  Future<List<SlotChange>> changes(WorkoutHarness h) async =>
      (await ProgramRepository(h.db).activeRun())!.changes;

  testWidgets('an exercise is swapped for this workout only', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);

    // The alternatives are in the card's menu.
    await h.openMenuOf('Bench press', 'Swap');
    expect(find.text('Instead of Bench press'), findsOneWidget);
    expect(find.text('NOW'), findsOneWidget);
    // Nothing is picked yet.
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Swap'))
          .onPressed,
      isNull,
    );
    await h.tap(find.text('Dip'));
    await h.tap(find.widgetWithText(FilledButton, 'Swap'));

    expect(find.text('Dip'), findsOneWidget);
    expect(find.text('Bench press'), findsNothing);
    expect(find.text('ALT'), findsOneWidget);
    // The cue is the new exercise's own, the sets are the slot's.
    expect(find.text('Lean forward.'), findsOneWidget);
    expect(h.rowLabels, ['W1', '1', '2']);
    expect(await changes(h), isEmpty);

    await h.logSet('working-0', load: '20', count: '8');
    final dip = await h.done('dip');
    expect((dip.slotId, dip.sets.single.weight), ('s.press', 20));

    // And back to what the program asks for.
    await h.openMenuOf('Dip', 'Swap');
    expect(find.text('PROGRAM'), findsOneWidget);
    await h.tap(find.text('Bench press'));
    await h.tap(find.widgetWithText(FilledButton, 'Swap'));
    expect(find.text('ALT'), findsNothing);
    expect(find.text('Elbows tucked.'), findsOneWidget);
    // What was done as Dip stays in the workout, outside the plan.
    expect(find.text('Dip'), findsOneWidget);
    expect(find.text('Outside the plan'), findsOneWidget);
  });

  testWidgets('a swap from now on changes the plan from this day', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);

    await h.openMenuOf('Bench press', 'Swap');
    await h.tap(find.text('Dip'));
    await h.tap(find.text('From now on'));
    await h.tap(find.widgetWithText(FilledButton, 'Swap'));
    expect(find.text('ALT'), findsOneWidget);

    var change = (await changes(h)).single;
    expect(
      (change.slotId, change.cycle, change.weekNumber, change.dayId),
      ('s.press', 1, 1, 'd1'),
    );
    expect(change.patch, {'exercise': 'dip', 'note': null});
    expect(change.changedAt, h.now);

    // Back to the program's exercise, also from now on.
    await h.openMenuOf('Dip', 'Swap');
    await h.tap(find.text('Bench press'));
    await h.tap(find.text('From now on'));
    await h.tap(find.widgetWithText(FilledButton, 'Swap'));
    expect(find.text('ALT'), findsNothing);
    change = (await changes(h)).last;
    expect(change.patch, isNull);
  });

  testWidgets('notes are written, shown on the card, changed and removed', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);

    await h.openMenuOf('Bench press', 'Add note');
    await tester.enterText(find.byType(TextField).last, 'Seat on 4');
    await h.tap(find.text('Save'));
    expect(find.text('Seat on 4'), findsOneWidget);
    // The menu offers all the notes, counted.
    await h.tap(
      find.descendant(
        of: h.card('Bench press'),
        matching: find.byTooltip('Exercise actions'),
      ),
    );
    expect(find.text('Notes · 1'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    var notes = await ExerciseRepository(h.db).latestNotes({'press'});
    expect(notes['press']!.text, 'Seat on 4');
    expect(notes['press']!.position!.weekNumber, 1);

    // The card's note opens them all.
    await h.tap(find.text('Seat on 4'));
    expect(find.textContaining('cycle 1, week 1'), findsOneWidget);
    await h.tap(find.byTooltip('Edit note'));
    await tester.enterText(find.byType(TextField).last, 'Seat on 5');
    await h.tap(find.text('Save'));
    expect(find.text('Seat on 5'), findsWidgets);
    expect(find.textContaining('edited'), findsOneWidget);

    await h.tap(find.byTooltip('Delete note'));
    expect(find.text('Delete this note?'), findsOneWidget);
    await h.tap(find.text('Delete note'));
    expect(find.text('No notes on this exercise yet.'), findsOneWidget);
    notes = await ExerciseRepository(h.db).latestNotes({'press'});
    expect(notes, isEmpty);
  });

  testWidgets('the video opens outside the app, the name the exercise', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);

    await h.openMenuOf('Bench press', 'Video');
    expect(h.openedLinks.single.toString(), 'https://youtu.be/dQw4w9WgXcQ');
    // The open card's picture plays it too.
    await h.tap(find.byTooltip('Video'));
    expect(h.openedLinks, hasLength(2));

    // Cable fly has no video to offer.
    await h.tap(
      find.descendant(
        of: h.card('Cable fly'),
        matching: find.byTooltip('Exercise actions'),
      ),
    );
    expect(find.text('Video'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await h.tap(find.text('Bench press'));
    expect(find.text('exercise page press'), findsOneWidget);
  });

  testWidgets('a skipped exercise is passed over and can be taken up', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);

    await h.openMenuOf('Bench press', 'Skip');
    expect(find.text('SKIPPED'), findsOneWidget);
    expect(h.rowLabels, ['1', 'D1', 'M1', 'SH']);
    expect((await h.done('press')).isSkipped, isTrue);

    await h.openMenuOf('Bench press', 'Do it after all');
    expect(find.text('SKIPPED'), findsNothing);
    expect(h.rowLabels, ['W1', '1', '2']);
    expect((await h.workout()).exercises.where((e) => e.isSkipped), isEmpty);
  });

  testWidgets('an exercise can be reset', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);
    await h.logSet('warmup-0', load: '40', count: '8');
    await h.logSet('working-0', load: '80', count: '8');
    expect(find.text('1/2'), findsOneWidget);

    await h.openMenuOf('Bench press', 'Reset');
    expect(find.text('Reset this exercise?'), findsOneWidget);
    await h.tap(find.text('Reset').last);
    expect(find.text('1/2'), findsNothing);
    expect((await h.workout()).exercises, isEmpty);
    // The fields are empty again, not left with what was logged.
    for (final row in ['warmup-0', 'working-0']) {
      final field = tester.widget<TextField>(h.fieldOf(row, 0));
      expect(field.controller!.text, isEmpty);
    }
    // An exercise with nothing done has nothing to reset.
    await h.tap(
      find.descendant(
        of: h.card('Bench press'),
        matching: find.byTooltip('Exercise actions'),
      ),
    );
    expect(find.text('Reset'), findsNothing);
  });

  testWidgets('the technique of the set extensions is explained', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);
    // From the card's menu...
    await h.openMenuOf('Cable fly', 'Drop set');
    expect(find.text('Strip the weight.'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    // ...and from its badge on the header.
    await h.tap(
      find.descendant(of: h.card('Cable fly'), matching: find.text('DROP SET')),
    );
    expect(find.text('Strip the weight.'), findsOneWidget);
  });
}
