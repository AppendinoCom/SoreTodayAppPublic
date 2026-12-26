import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/features/exercises/exercise_list_widgets.dart';

import '../../support/app_harness.dart';
import '../../support/exercise_filter.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../reorder/reorder_harness.dart';

const _exercises = [
  Exercise(id: 'curl', name: 'Curl', primaryMuscles: ['Biceps']),
  Exercise(id: 'pushdown', name: 'Pushdown', primaryMuscles: ['Triceps']),
  Exercise(id: 'squat', name: 'Squat', primaryMuscles: ['Quads']),
  Exercise(id: 'press', name: 'Press', primaryMuscles: ['Chest']),
];

/// The muscle filter takes several muscles: a whole part of the body at
/// once from its heading, Clear to start over, and a single muscle passed
/// in (a replacement) still works.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await ExerciseRepository(db).saveAll(_exercises);
  });
  tearDown(() => db.close());

  Finder row(String name) => find.widgetWithText(ExerciseListRow, name);

  testWidgets('a heading ticks its muscles, Clear unticks all', (tester) async {
    await pumpApp(tester, db);
    await openExercises(tester);
    await openFilter(tester);
    await tapInFilter(tester, const Key('exercise_filter_muscle'));

    // Arms: biceps and triceps (forearms find nothing, so are not shown).
    await tapInFilter(tester, const Key('choice_group_Arms'));
    final ticks = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byIcon(Icons.check_rounded),
    );
    expect(ticks, findsNWidgets(2));
    expect(
      find.byKey(const Key('choice_list_clear')),
      findsOneWidget,
      reason: 'Clear shows while anything is ticked',
    );
    await tapInFilter(tester, const Key('choice_list_back'));
    expect(inFilter('Biceps, Triceps'), findsOneWidget);
    expect(inFilter('Show 2 exercises'), findsOneWidget);

    // A third muscle: the summary counts them.
    await tapInFilter(tester, const Key('exercise_filter_muscle'));
    await tester.tap(inFilter('Quads'));
    await tester.pumpAndSettle();
    await tapInFilter(tester, const Key('choice_list_back'));
    expect(inFilter('3 muscles'), findsOneWidget);
    await filterDone(tester);
    expect(row('Curl'), findsOneWidget);
    expect(row('Squat'), findsOneWidget);
    expect(row('Press'), findsNothing);
    expect(find.text('Showing 3 muscles'), findsOneWidget);

    // The heading again unticks the whole group; Clear the rest.
    await openFilter(tester);
    await tapInFilter(tester, const Key('exercise_filter_muscle'));
    await tapInFilter(tester, const Key('choice_group_Arms'));
    expect(ticks, findsOneWidget);
    await tapInFilter(tester, const Key('choice_list_clear'));
    expect(ticks, findsOneWidget, reason: 'only All muscles is ticked');
    expect(find.byKey(const Key('choice_list_clear')), findsNothing);
    await tapInFilter(tester, const Key('choice_list_back'));
    expect(inFilter('All muscles'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('Replace opens the picker at the muscle of the exercise', (
    tester,
  ) async {
    await RoutineRepository(db).save(
      const Routine(
        id: 'r',
        name: 'Arms',
        slots: [
          Slot(id: 's1', exerciseId: 'curl', sets: [PlannedSet()]),
        ],
      ),
      at: testNow,
    );
    await pumpApp(tester, db);
    await push(tester, routineEditorRoute('r'));
    await tester.tap(find.byTooltip('Exercise options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replace exercise'));
    await tester.pumpAndSettle();

    expect(find.text('Showing Biceps'), findsOneWidget);
    expect(find.text('Curl'), findsOneWidget);
    expect(find.text('Pushdown'), findsNothing);

    // The one muscle passed in is a filter like any other: widen it.
    await openFilter(tester);
    await tapInFilter(tester, const Key('exercise_filter_muscle'));
    await tester.tap(inFilter('Triceps'));
    await tester.pumpAndSettle();
    await tapInFilter(tester, const Key('choice_list_back'));
    expect(inFilter('Biceps, Triceps'), findsOneWidget);
    await filterDone(tester);
    expect(find.text('Pushdown'), findsOneWidget);
    await tester.tap(find.text('Pushdown'));
    await tester.pumpAndSettle();
    expect(find.text('Pushdown'), findsOneWidget);
    expect(find.text('Curl'), findsNothing);
  });
}
