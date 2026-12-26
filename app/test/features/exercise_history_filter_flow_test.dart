import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/features/common/stats/exercise_session_card.dart';
import 'package:soretoday/features/exercises/exercise_list_widgets.dart';

import '../support/pinned_bar.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/workout_builders.dart';

ProgramPosition _at(int cycle, int week) => ProgramPosition(
  programId: 'p',
  cycle: cycle,
  weekNumber: week,
  dayId: 'd1',
);

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    // Bench Press: cycle 1 week 2, once outside a program, and two weeks
    // of cycle 2.
    await seedTraining(db);
    await WorkoutRepository(db).saveAll([
      workoutOn(
        DateTime(2026, 12, 1),
        {
          'press': [loggedSet(82.5, 6)],
        },
        id: 'c2w1',
        lasted: const Duration(minutes: 50),
        position: _at(2, 1),
      ),
      workoutOn(
        DateTime(2026, 12, 4),
        {
          'press': [loggedSet(85, 7)],
        },
        id: 'c2w2',
        lasted: const Duration(minutes: 50),
        position: _at(2, 2),
      ),
    ]);
  });
  tearDown(() => db.close());

  Future<void> choose(WidgetTester tester, String pill, String option) async {
    final target = find.byKey(Key(pill));
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(option),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The page itself, not the row of filters across it.
  final page = find
      .descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      )
      .first;

  // The count stands in the section header, next to its title.
  Finder header(String count) =>
      find.textContaining('History  $count', findRichText: true);

  int cards(WidgetTester tester) => tester
      .widgetList(find.byType(ExerciseSessionCard, skipOffstage: false))
      .length;

  testWidgets('the history of an exercise is narrowed to a cycle, a week, '
      'or what was trained outside a program', (tester) async {
    await pumpTrainingApp(tester, db);
    await openExercises(tester);
    await tester.tap(find.widgetWithText(ExerciseListRow, 'Bench Press'));
    await tester.pumpAndSettle();
    final scope = find.byKey(const Key('exercise_history_scope'));
    await tester.scrollUntilVisible(scope, 200, scrollable: page);
    expect(
      find.descendant(of: scope, matching: find.text('All workouts')),
      findsOneWidget,
    );
    expect(header('4 workouts'), findsOneWidget);
    expect(find.byKey(const Key('exercise_history_week')), findsNothing);

    await choose(tester, 'exercise_history_scope', 'Min-Max · Cycle 2');
    expect(header('2 workouts'), findsOneWidget);
    expect(cards(tester), 2);

    await choose(tester, 'exercise_history_week', 'Week 2');
    expect(header('1 workout'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('85 kg × 7'),
      200,
      scrollable: page,
    );
    expect(find.text('85 kg × 7'), findsOneWidget);
    expect(cards(tester), 1);

    await choose(tester, 'exercise_history_scope', 'Outside a program');
    expect(find.byKey(const Key('exercise_history_week')), findsNothing);
    expect(cards(tester), 1);
    await tester.scrollUntilVisible(
      find.text('85 kg × 6'),
      200,
      scrollable: page,
    );
    expect(find.text('85 kg × 6'), findsOneWidget);

    await choose(tester, 'exercise_history_scope', 'All workouts');
    expect(header('4 workouts'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the menus stay at the top while the history scrolls', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openExercises(tester);
    await tester.tap(find.widgetWithText(ExerciseListRow, 'Bench Press'));
    await tester.pumpAndSettle();
    final scope = find.byKey(const Key('exercise_history_scope'));
    await tester.scrollUntilVisible(scope, 200, scrollable: page);
    await expectPinnedAfterScroll(tester, scope, page: page);

    // A narrower history starts again just under the menus.
    final pinned = tester.getTopLeft(scope).dy;
    await choose(tester, 'exercise_history_scope', 'Min-Max · Cycle 2');
    expect(tester.getTopLeft(scope).dy, pinned);
    expect(cards(tester), 2);
    await closeApp(tester);
  });
}
