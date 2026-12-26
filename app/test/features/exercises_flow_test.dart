import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/features/common/stats/stats_widgets.dart';
import 'package:soretoday/features/exercises/exercise_detail_screen.dart';
import 'package:soretoday/features/exercises/exercise_list_widgets.dart';
import 'package:soretoday/features/exercises/exercise_video_header.dart';
import 'package:soretoday/features/history/history_workout_screen.dart';

import '../support/exercise_filter.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/under_bars.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  Finder row(String name) => find.widgetWithText(ExerciseListRow, name);

  // Scrolls the sheet to a control, then taps it.
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await revealClear(tester, finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  // The fields of the sheet, not the search box of the list behind it.
  Finder formField(int index) => find
      .descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      )
      .at(index);

  // A text in the sheet on top, the one opened last.
  Finder inSheet(String text) => find.descendant(
    of: find.byType(BottomSheet).last,
    matching: find.text(text),
  );

  testWidgets('every exercise is listed with when it was last done', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openExercises(tester);

    expect(find.text('4 exercises'), findsOneWidget);
    expect(find.byType(ExerciseListRow), findsNWidgets(4));
    expect(
      find.descendant(
        of: row('Bench Press'),
        matching: find.textContaining('5 days ago'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: row('Cable Curl'),
        matching: find.textContaining('2 days ago'),
      ),
      findsOneWidget,
    );
    // An exercise never trained only says what it is.
    expect(
      find.descendant(of: row('Dip'), matching: find.text('Chest')),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('the list is searched, filtered and grouped', (tester) async {
    await pumpTrainingApp(tester, db);
    await openExercises(tester);

    await tester.enterText(find.byType(TextField), 'squa');
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseListRow), findsOneWidget);
    expect(row('Back Squat'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseListRow), findsNWidgets(4));

    await showScope(tester, 'used');
    expect(find.byType(ExerciseListRow), findsNWidgets(3));
    expect(row('Dip'), findsNothing);
    expect(find.text('Showing Used'), findsOneWidget);
    await tester.tap(find.byKey(const Key('filter_summary_clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('filter_summary')), findsNothing);

    await pickMuscle(tester, 'Chest');
    expect(find.text('2 exercises'), findsOneWidget);
    expect(row('Bench Press'), findsOneWidget);
    expect(row('Dip'), findsOneWidget);
    expect(find.text('Showing Chest'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('exercise_filter_button')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    await pickMuscle(tester, 'All muscles');
    expect(find.text('4 exercises'), findsOneWidget);

    // By muscle: a heading per muscle group instead of per letter.
    expect(find.widgetWithText(ExerciseSectionTitle, 'B'), findsOneWidget);
    await tester.tap(find.text('Muscle'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ExerciseSectionTitle, 'B'), findsNothing);
    expect(find.widgetWithText(ExerciseSectionTitle, 'QUADS'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('an exercise of one’s own is made, edited and deleted', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openExercises(tester);
    await tester.tap(find.byTooltip('New exercise'));
    await tester.pumpAndSettle();

    // Without a name it is not saved.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Give the exercise a name'), findsOneWidget);

    await tester.enterText(formField(0), 'Cable Y raise');
    await tapVisible(tester, find.byKey(const Key('exercise_form_muscle')));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('Shoulders'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('exercise_form_equipment')));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('Cable'));
    await tester.tap(inSheet('Barbell'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Cable, Barbell'), findsOneWidget);
    await tapVisible(tester, find.text('Time'));
    await tester.enterText(formField(1), 'youtu.be/abcdefghijk');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Saved, and its page opens.
    var mine = (await ExerciseRepository(
      db,
    ).all()).values.singleWhere((exercise) => exercise.isCustom);
    expect(mine.id, startsWith('own.'));
    expect((mine.name, mine.inputMode), ('Cable Y raise', SetInputMode.time));
    expect(mine.primaryMuscles, ['Shoulders']);
    expect(mine.equipment, ['cable', 'barbell']);
    expect(mine.source, ExerciseSource.own);
    expect(mine.videoUrl, 'https://youtu.be/abcdefghijk');
    expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    expect(find.text('Own'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit exercise'));
    await tester.pumpAndSettle();
    await tester.enterText(formField(0), 'Y raise');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    mine = (await ExerciseRepository(db).all())[mine.id]!;
    expect(mine.name, 'Y raise');
    expect(find.text('Y raise'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete exercise'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Y raise?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseDetailScreen), findsNothing);
    expect(find.text('4 exercises'), findsOneWidget);
    expect((await ExerciseRepository(db).all()).containsKey(mine.id), isFalse);
    await closeApp(tester);
  });

  testWidgets(
    'an exercise shows its video, records, alternatives and history',
    (tester) async {
      final opened = <Uri>[];
      await pumpTrainingApp(tester, db, openedLinks: opened);
      await openExercises(tester);
      await tester.tap(row('Bench Press'));
      await tester.pumpAndSettle();

      expect(find.text('Pause on the chest.'), findsOneWidget);
      expect(find.text('Seat 4'), findsOneWidget);
      await tester.tap(find.byType(ExerciseVideoHeader));
      expect(opened.single.toString(), 'https://youtu.be/dQw4w9WgXcQ');

      // Records: 85 kg lifted; 85 × 6 is 102 kg by Epley; eight reps;
      // 80 × 8 + 80 × 7 moved in one session.
      await scrollClear(tester, find.text('BEST VOLUME'), 200);
      for (final value in ['85 kg', '102 kg', '8 reps', '1,200 kg']) {
        expect(
          find.descendant(
            of: find.byType(StatTile),
            matching: find.text(value),
          ),
          findsOneWidget,
          reason: value,
        );
      }

      await scrollClear(tester, find.text('Alternatives'), 200);
      expect(find.text('Dip'), findsOneWidget);

      // Both sessions, the newer one first; one opens its workout. The
      // page scrolls, not the row of history filters across it.
      final page = find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first;
      await scrollClear(
        tester,
        find.textContaining('2 workouts'),
        200,
        scrollable: page,
      );
      await scrollClear(tester, find.text('85 kg × 6'), 200, scrollable: page);
      expect(find.text('85 kg × 6'), findsOneWidget);
      await scrollClear(tester, find.text('80 kg × 7'), 200, scrollable: page);
      expect(find.textContaining('Cycle 1 · Week 2 · Push'), findsOneWidget);
      await revealClear(tester, find.text('80 kg × 7'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('80 kg × 7'));
      await tester.pumpAndSettle();
      expect(find.byType(HistoryWorkoutScreen), findsOneWidget);
      await closeApp(tester);
    },
  );

  testWidgets('notes are added, edited and deleted on the exercise', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openExercises(tester);
    await tester.tap(row('Back Squat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Heels on plates');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Heels on plates'), findsOneWidget);
    var notes = await ExerciseRepository(db).notesOf({'squat'});
    expect(notes.single.createdAt.toLocal(), trainingNow);

    await tester.tap(find.text('Heels on plates'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Heels on 5 kg plates');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    notes = await ExerciseRepository(db).notesOf({'squat'});
    expect(notes.single.text, 'Heels on 5 kg plates');
    expect(notes.single.editedAt, isNotNull);

    await tester.tap(find.text('Heels on 5 kg plates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete note'));
    await tester.pumpAndSettle();
    expect(find.text('Heels on 5 kg plates'), findsNothing);
    expect(await ExerciseRepository(db).notesOf({'squat'}), isEmpty);
    await closeApp(tester);
  });
}
