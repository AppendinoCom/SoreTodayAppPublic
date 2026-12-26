import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

/// A workout kept running in the background shows on every tab, with
/// the way back into it.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  final bar = find.byKey(const Key('workout_in_progress_bar'));

  testWidgets('no bar without a workout in progress', (tester) async {
    await seedTraining(db);
    await pumpFreeApp(tester, db);
    expect(bar, findsNothing);
  });

  testWidgets('the bar shows on every tab and resumes the workout', (
    tester,
  ) async {
    await seedTraining(db);
    await saveRoutine(db, upperRoutine);
    final workout = await WorkoutRepository(db)
        .start(plan: upperRoutine, name: 'Upper', at: trainingNow);
    await pumpFreeApp(tester, db);
    expect(bar, findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Upper')), findsOne);
    for (final label in ['Workouts', 'Progress', 'Profile']) {
      await tester.tap(
        find.descendant(
          of: find.byType(FloatingTabBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      expect(bar, findsOneWidget, reason: label);
    }
    await tester.tap(find.descendant(of: bar, matching: find.text('Resume')));
    await tester.pumpAndSettle();
    final screen = tester.widget<WorkoutScreen>(find.byType(WorkoutScreen));
    expect(screen.workoutId, workout.id);
  });
}
