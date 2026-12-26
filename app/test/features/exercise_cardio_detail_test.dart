import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/features/exercises/exercise_cardio_progress_card.dart';
import 'package:soretoday/features/exercises/exercise_list_widgets.dart';
import 'package:soretoday/features/exercises/exercise_one_rep_max_card.dart';
import 'package:soretoday/features/exercises/exercise_progress_card.dart';

import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/workout_builders.dart';
import '../support/under_bars.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    // A run from a program: the exercise names no mode of its own, its
    // sets hold distances.
    await ExerciseRepository(db).saveAll(const [
      Exercise(id: 'run', name: 'Run', primaryMuscles: ['Cardio']),
    ]);
    await WorkoutRepository(db).saveAll([
      workoutOn(DateTime(2026, 11, 24), {
        'run': [cardioSet(1600, 5000)],
      }, id: 'run1'),
      workoutOn(DateTime(2026, 12, 1), {
        'run': [cardioSet(1500, 5000)],
      }, id: 'run2'),
    ]);
  });
  tearDown(() => db.close());

  testWidgets('a run shows cardio records and charts, not lifting ones', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openExercises(tester);
    await tester.tap(find.widgetWithText(ExerciseListRow, 'Run'));
    await tester.pumpAndSettle();

    await scrollClear(tester, find.text('BEST PACE'), 200);
    expect(find.text('5:00 /km'), findsOneWidget);
    expect(find.text('FARTHEST'), findsOneWidget);
    expect(find.text('HEAVIEST'), findsNothing);
    await scrollClear(tester, find.byType(ExerciseCardioProgressCard), 200);
    expect(find.byType(ExerciseProgressCard), findsNothing);
    expect(find.byType(ExerciseOneRepMaxCard), findsNothing);
    await closeApp(tester);
  });
}
