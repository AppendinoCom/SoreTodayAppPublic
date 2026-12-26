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
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/features/workout/exercise_actions.dart';
import 'package:soretoday/features/workout/workout_view.dart';

import '../../../support/app_harness.dart';
import '../../../support/test_database.dart';
import '../../reorder/reorder_harness.dart';

const _mine = Exercise(id: 'own.1', name: 'My curl', isCustom: true);
const _library = Exercise(
  id: 'lib.1',
  name: 'Bench press',
  source: ExerciseSource.library,
);

/// The lifter renames an exercise of their own from the editor of a plan;
/// the library's exercises are not theirs to rename.
void main() {
  test('only an exercise of the lifter\'s own, not deleted, can be edited', () {
    expect(_mine.canEdit, isTrue);
    expect(_library.canEdit, isFalse);
    expect(const Exercise(id: 'p', name: 'Program').canEdit, isFalse);
    expect(
      const Exercise(
        id: 'own.2',
        name: 'Gone',
        isCustom: true,
        isArchived: true,
      ).canEdit,
      isFalse,
    );
  });

  group('the editor of a routine', () {
    late AppDatabase db;

    setUp(() async {
      db = testDatabase();
      await ExerciseRepository(db).saveCustom(_mine);
      await ExerciseRepository(db).restoreAll([_library]);
      await RoutineRepository(db).save(
        const Routine(
          id: 'r',
          name: 'Arms',
          slots: [
            Slot(id: 's1', exerciseId: 'own.1', sets: [PlannedSet()]),
            Slot(id: 's2', exerciseId: 'lib.1', sets: [PlannedSet()]),
          ],
        ),
        at: testNow,
      );
    });
    tearDown(() => db.close());

    Future<void> openMenuOf(WidgetTester tester, String name) async {
      final menu = find.descendant(
        of: find.ancestor(of: find.text(name), matching: find.byType(Row)),
        matching: find.byTooltip('Exercise options'),
      );
      await tester.tap(menu.first);
      await tester.pumpAndSettle();
    }

    testWidgets('offers Edit exercise for the lifter\'s own only', (
      tester,
    ) async {
      await pumpApp(tester, db);
      await push(tester, routineEditorRoute('r'));

      await openMenuOf(tester, 'Bench press');
      expect(find.text('Replace exercise'), findsOneWidget);
      expect(find.text('Edit exercise'), findsNothing);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await openMenuOf(tester, 'My curl');
      expect(find.text('Edit exercise'), findsOneWidget);
    });

    testWidgets('a new name is the exercise\'s, shown at once', (tester) async {
      await pumpApp(tester, db);
      await push(tester, routineEditorRoute('r'));
      await openMenuOf(tester, 'My curl');
      await tester.tap(find.text('Edit exercise'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'My curl'),
        'Hammer curl',
      );
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();

      expect(find.text('Hammer curl'), findsOneWidget);
      expect(find.text('My curl'), findsNothing);
      final stored = await ExerciseRepository(db).all();
      expect(stored['own.1']!.name, 'Hammer curl');
      expect(stored['own.1']!.isCustom, isTrue);
    });
  });

  test('the workout\'s menu offers it for the lifter\'s own only', () {
    WorkoutView viewOf(Exercise exercise) => WorkoutView(
      workout: Workout(id: 'w', startedAt: testNow),
      sheets: const [],
      exercises: {exercise.id: exercise},
      notes: const {},
    );
    ExerciseSheet sheetOf(Exercise exercise) => buildWorkoutSheets(
      plan: null,
      workout: Workout(
        id: 'w',
        startedAt: testNow,
        exercises: [WorkoutExercise(exerciseId: exercise.id)],
      ),
      previous: const {},
    ).single;

    expect(
      exerciseActionsOf(viewOf(_mine), sheetOf(_mine)),
      contains(ExerciseAction.editExercise),
    );
    expect(
      exerciseActionsOf(viewOf(_library), sheetOf(_library)),
      isNot(contains(ExerciseAction.editExercise)),
    );
  });
}
